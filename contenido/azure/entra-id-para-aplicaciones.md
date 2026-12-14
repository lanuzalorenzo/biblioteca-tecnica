# Entra ID para aplicaciones

Que una petición llegue desde dentro de la red no demuestra quién la envía. Pasa como en la recepción de un edificio con tornos: el torno puede comprobar que la tarjeta está firmada por la empresa, que no ha caducado y que abre la puerta principal, pero no sabe si esa persona puede entrar en un despacho concreto. La aplicación tiene que comprobar la tarjeta y, además, decidir qué deja hacer con ella.

El directorio, los tipos de cuenta, los métodos de autenticación y las identidades administradas se explican en [Identidad en Azure](../identidad/identidad.md). Esta nota se ocupa de la parte que toca a una aplicación: cómo se registra, qué flujo usa según el cliente, qué valida antes de atender y cómo consigue permisos sin guardar secretos.

## Registro de aplicación y entidad de servicio

Un **registro de aplicación** es la ficha de la aplicación en el directorio. Contiene el identificador de cliente, el identificador del inquilino, las URI de redirección, los ámbitos que expone o solicita y los roles de aplicación. Cuando alguien instala o consiente esa aplicación en un inquilino, se crea una **entidad de servicio**: la instancia de la aplicación en ese directorio, a la que se asignan permisos y usuarios o grupos.

El identificador de cliente no es un secreto: aparece en las URLs de inicio de sesión y en el código del cliente. Lo que no puede filtrarse es una credencial que permita a la aplicación demostrar que es ella, como un secreto de cliente o una clave privada.

En las URI de redirección se aplica la misma disciplina que en una lista blanca:

- Se registran las direcciones exactas, con su esquema y su ruta. Entra ID no admite comodines en la URI de redirección: cualquier dominio o ruta que se registre se convierte en un destino válido al que se puede redirigir el código de autorización.
- En producción se usa HTTPS; `localhost` se reserva al desarrollo.
- Cada aplicación y entorno tiene su propio registro cuando cambian los permisos o los destinos. Compartir uno entre entornos hace que un error de desarrollo afecte a producción y mezcla secretos y consentimientos.
- Las aplicaciones de una sola página y los clientes nativos no llevan secreto de cliente: cualquiera puede extraerlo del binario. Su seguridad depende del flujo con PKCE y de la URI de redirección exacta.

## Flujos según el cliente

| Cliente | Flujo | Qué lo protege |
|---|---|---|
| Aplicación web con backend | Código de autorización con PKCE y cliente confidencial | El backend recibe el código y lo cambia por un token; el usuario no ve el token si la sesión se queda en el servidor |
| Aplicación de una sola página | Código de autorización con PKCE y cliente público | El código solo sirve una vez y exige el verificador de PKCE; no hay secreto que ocultar |
| Demonio, servicio o script | Credenciales de cliente, o federación de identidad de carga de trabajo | La identidad es la aplicación o el recurso, no una persona; la federación evita guardar un secreto |
| Aplicación móvil o de escritorio | Código de autorización con PKCE en el navegador del sistema | El sistema operativo abre la URL registrada; la aplicación nunca recibe la contraseña del usuario |

Los flujos implícito y de contraseña directa quedan fuera: el primero deja tokens en la URL y el segundo obliga a la aplicación a manipular la contraseña del usuario. En los flujos con redirección se usan `state` y `nonce` para atar la respuesta a la petición iniciada y evitar que una respuesta preparada por otro se cuele en la sesión. El marco OAuth 2.0 y OpenID Connect está en [Autenticación, sesiones y control de acceso](../puesta-en-produccion-segura/autenticacion-sesiones-y-control-de-acceso.md), y la validación de tokens en una API en [Validar el token](../gestion-de-apis/gestion-de-apis.md#validar-el-token) y [Tokens para API](../aspnet-core-mvc/autenticacion-con-cookies.md#tokens-para-api).

## Qué valida la API antes de atender

Una API no debe leer el contenido de un token y creerlo. El token es una cadena firmada por el emisor; hasta que se comprueba la firma y las condiciones, es solo texto que llega de internet. La comprobación se hace en cada petición, antes de ejecutar la lógica de negocio:

1. **Firma.** Se obtiene la clave pública del emisor desde su documento de claves, se elige la que corresponde al identificador de clave del token y se verifica la firma. Las claves se cachean y se refrescan cuando aparece un identificador nuevo; no se descargan en cada petición. Solo se acepta el algoritmo esperado y nunca `none`.
2. **Emisor.** Debe ser exactamente el inquilino configurado. Aceptar cualquier inquilino convierte una aplicación de empresa en una aplicación abierta a cualquier cuenta de Microsoft.
3. **Audiencia.** El token debe ir dirigido a esta API, por su identificador de cliente o su URI de aplicación. Un token válido para otra API no sirve aquí.
4. **Vigencia.** Se comprueban la fecha de emisión, la de expiración y el margen de desfase de reloj permitido. Un margen enorme amplía la ventana de un token robado.
5. **Permisos.** Se mira el ámbito delegado o el rol de aplicación que exige la operación. Estar autenticado no da acceso a todo; para los datos de otro usuario, la consulta filtra por el propietario, como se explica en [Autorización](../aspnet-core-mvc/autorizacion.md).

Para identificar a la persona se usan los identificadores estables del token, no el correo ni el nombre visible, que pueden cambiar. En aplicaciones con invitados o varios inquilinos hay que combinar el identificador del inquilino con el del objeto. Los errores de autenticación responden `401`; los de permiso sobre un recurso ya autenticado responden `403` o `404` cuando no conviene revelar que el objeto existe.

## Permisos y mínimo privilegio

Entra ID concede permisos a la aplicación, pero la autorización sobre los datos vive en la aplicación. Hay dos clases de permiso:

- **Delegados.** La aplicación actúa en nombre de un usuario que inició sesión. El token lleva sus ámbitos y, según el caso, sus roles. Es el caso de una web o de una API llamada desde ella.
- **De aplicación.** La aplicación actúa como ella misma, sin usuario. Se usan en procesos en segundo plano y suelen requerir consentimiento de administrador; se conceden solo los que la tarea necesita.

Los roles de aplicación permiten separar funciones dentro de la misma API, por ejemplo lectura y administración, y asignarlos a grupos en lugar de a personas. El acceso condicional decide en el inicio de sesión si se exige segundo factor o un dispositivo administrado; esa política protege la emisión del token, no exime a la API de comprobar el permiso concreto ni de aplicar el filtro por propietario.

## Sin secretos guardados

La aplicación que corre en Azure se identifica ante otros recursos de Azure con una **identidad administrada**, y cuando vive fuera —un flujo de CI o una carga en Kubernetes— usa **federación de identidad de carga de trabajo**. La elección entre identidad asignada por el sistema o por el usuario, y las diferencias entre identidad administrada, entidad de servicio y registro de aplicación están en [Identidad en Azure](../identidad/identidad.md#identidades-de-aplicación). Para la aplicación, la decisión es dar a esa identidad el rol mínimo sobre el recurso destino —lectura de secretos en Key Vault, descarga de imágenes de un registro, acceso a una base de datos— y restringir las condiciones de la federación por repositorio, rama, entorno o servicio. La condición importa tanto como el emisor: si se acepta cualquier rama del repositorio, cualquier cambio puede pedir el token de producción.

Si un escenario obliga a usar un secreto o un certificado, se guarda en Key Vault, se asigna una identidad distinta a la automatización y al runtime, se registra su uso y se planifica la rotación. Nunca va en `appsettings.json`, en el repositorio, en una variable de compilación ni dentro de la imagen. Los registros de inicio de sesión y de auditoría del directorio se vigilan desde [Monitorización](../monitorizacion/monitorizacion.md) y las políticas de acceso desde [Seguridad y gobierno en Azure](../seguridad-y-gobierno/seguridad-y-gobierno.md).

## Qué revisar

- ¿Cada aplicación y entorno tiene su registro, con URI de redirección exactas y HTTPS?
- ¿Los clientes públicos usan PKCE y ninguno guarda un secreto de cliente?
- ¿La API valida firma, emisor, audiencia, vigencia y alg en cada petición?
- ¿Los permisos de aplicación y los consentimientos de administrador son los mínimos?
- ¿La autorización comprueba el propietario del dato, no solo que haya sesión?
- ¿Los recursos de Azure usan identidad administrada con roles mínimos?
- ¿La federación OIDC está restringida por repositorio, rama o entorno?
- ¿Queda algún secreto en configuración, imagen o repositorio?
