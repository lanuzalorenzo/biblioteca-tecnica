# Autenticación, sesiones y control de acceso

Una aplicación puede filtrar cada entrada con esmero y, aun así, servir el pedido de un cliente a otro. El problema ya no está en el dato, sino en la decisión de quién lo manda y qué le corresponde. Como en la recepción de un edificio: verificar que la tarjeta existe es solo el principio; falta saber qué puertas abre, cuánto dura ese permiso y si sigue vigente al cambiar el turno.

## Tres decisiones que se confunden

Hay tres pasos que el habla cotidiana mezcla y conviene separar:

| Paso | Qué responde | Ejemplo |
|---|---|---|
| Identificación | ¿Quién dices ser? | El nombre de usuario |
| Autenticación | ¿Puedes demostrarlo? | La clave, un código o una llave física |
| Autorización | ¿Qué puedes hacer con eso? | Ver tus pedidos, no los de otro taller |

De esa confusión nacen casi todos los errores del capítulo. Si la aplicación da por hecho que eres Ana porque lo afirma una cookie o un campo oculto, no ha autenticado a nadie. Si sabe que eres Ana pero no mira si Ana puede abrir ese pedido, tampoco ha autorizado nada.

El Top 10:2025 coloca el control de acceso roto en A01 y los fallos de autenticación en A07. No sorprende: son defectos que la aplicación comete mientras sigue funcionando para quien tiene permiso.

## Autenticación: demostrar quién eres

Los factores se reparten en tres familias: algo que sabes (clave), algo que llevas (móvil o llave de seguridad) y algo que eres (huella). Mezclar familias distintas produce autenticación multifactor. Dos preguntas secretas no cumplen: repiten el mismo factor, y ASVS 5.0.0 las veta como método de recuperación (`v5.0.0-6.4.2`, L1).

NIST SP 800-63B subraya que la longitud importa más que la complejidad impuesta, que no hay que forzar cambios de clave cada pocos meses sin razón y que las passkeys o llaves FIDO2 soportan mejor la suplantación que un código que se puede teclear en una web falsa. Las reglas sobre la propia clave son otro asunto; aquí interesa lo que rodea al inicio de sesión.

### No regales información en el error

Un formulario que distingue «el usuario no existe» de «clave incorrecta» regala una lista de cuentas válidas a quien prueba nombres. Es CWE-204, y ASVS lo recoge en `v5.0.0-6.3.8` (L3): la respuesta no debe dejar adivinar qué usuarios existen.

La solución tiene dos mitades y la segunda suele olvidarse. Una es un mensaje idéntico para todos los fallos. La otra es el tiempo: si el resumen se calcula solo cuando el usuario existe, la diferencia de milisegundos delata la cuenta tanto como el texto. Hay que ejecutar siempre el mismo trabajo, con un resumen ficticio cuando no hay usuario. Lo mismo vale al recuperar la clave: «hemos enviado un enlace si el correo existe».

### Cuentas por defecto y fuerza bruta

`v5.0.0-6.3.2` (L1) prohíbe dejar cuentas por defecto como `admin/admin`, la cuenta de pruebas que nadie desactivó o la clave de fábrica de un componente. En un panel interno con acceso a todos los clientes, una cuenta olvidada es el atajo más barato.

También hay que resistir la prueba masiva de claves. `v5.0.0-6.1.1` (L1) exige documentar y aplicar límites de velocidad y defensas contra la automatización. Las técnicas —bloqueo progresivo, límites por cuenta y por origen, CAPTCHA, detección de relleno de credenciales— se eligen según el riesgo y se prueban.

## Sesiones: recordar a quien ya se identificó

HTTP no recuerda nada: cada petición parece la primera. Después de autenticarse, el servidor guarda un registro del tipo «esta conversación es de Ana» y entrega al navegador un identificador, casi siempre en una cookie. Desde ese momento el identificador hace de identidad: quien lo presenta es tratado como Ana sin volver a pedir la clave.

Esa frase explica casi todos los requisitos:

- Un identificador adivinable permite a cualquiera ser Ana.
- Si no se renueva al entrar, quien lo conocía antes pasa a ser Ana.
- Si sobrevive al cierre de sesión, quien lo copió sigue siendo Ana.
- Si no caduca, una sesión olvidada en un equipo compartido permanece abierta semanas.

### Qué debe cumplir el identificador

Debe ser impredecible: `v5.0.0-7.2.3` (L1) pide un generador criptográficamente seguro y 128 bits de entropía como mínimo. En Python, `secrets.token_urlsafe(32)`; `random` sirve para simulaciones y es CWE-330. Un token largo no cuesta nada.

Debe ser opaco: sin nombre de usuario, rol ni nada interpretable. Si la cookie contiene `rol=encargado`, basta cambiarla. Lo relevante —quién es, qué rol tiene, a qué taller pertenece— se guarda en el servidor junto al identificador (`v5.0.0-7.2.1`, L1).

### Ciclo de vida

| Momento | Qué debe ocurrir | Requisito |
|---|---|---|
| Autenticación | Emitir un identificador nuevo y descartar el anterior | 7.2.4 (L1) |
| Inactividad | Caducar tras un tiempo sin peticiones | 7.3.1 (L2) |
| Duración absoluta | Caducar aunque haya actividad | 7.3.2 (L2) |
| Cierre de sesión | Destruir la sesión en el servidor, no solo borrar la cookie | 7.4.1 (L1) |
| Baja de la cuenta | Terminar todas sus sesiones | 7.4.2 (L1) |

El estándar no fija cifras: salen del análisis de riesgo y se documentan (`v5.0.0-7.1.1`). Para la aplicación de talleres, 30 minutos de inactividad y 8 horas absolutas resulta razonable; un panel interno con acceso transversal justifica plazos menores. Si solo se implementa la caducidad por inactividad, una pestaña que se refresca sola queda viva indefinidamente; es CWE-613.

### La cookie y sus atributos

| Atributo | Qué hace | Qué evita | ASVS |
|---|---|---|---|
| `Secure` | Solo se envía por HTTPS | Viaje en claro (CWE-614) | 3.3.1 (L1) |
| `HttpOnly` | JavaScript no puede leerla | Robo por XSS (CWE-1004) | 3.3.4 (L2) |
| `SameSite=Lax` o `Strict` | No se envía en peticiones de otros sitios | Parte del CSRF | 3.3.2 (L2) |
| Prefijo `__Host-` | Obliga a `Secure`, `Path=/` y sin `Domain` | Que un subdominio la sobrescriba | 3.3.3 (L2) |

Una cookie correcta queda así: `__Host-sid=<identificador>; Secure; HttpOnly; SameSite=Lax; Path=/`. HSTS (`v5.0.0-3.4.1`) cierra el cuadro al forzar HTTPS en el navegador.

`HttpOnly` no elimina el robo de sesión: bloquea un camino. Con XSS, el atacante no leerá la cookie, pero podrá lanzar peticiones desde el navegador de la víctima, que la enviará por él. Por eso las medidas se suman.

## Robo, fijación y CSRF

Atacar una sesión es suplantar a la persona sin saber su clave. Hay tres familias y cada una tiene su cierre.

**Robo del identificador.** Puede viajar en claro por una red sin cifrar, ser leído por un script inyectado, aparecer en la URL (`/pedidos?sid=1002`) y desde ahí filtrarse a registros, historial, cabeceras `Referer` y capturas. `v5.0.0-14.2.1` (L1) prohíbe los tokens de sesión en la URL (CWE-598). La estrategia habitual reduce el valor del robo: caducidad breve, destrucción real en el servidor y re-autenticación para lo sensible.

**Fijación de sesión.** El ataque va al revés. La aplicación reparte un identificador a cualquier visitante; el atacante logra que la víctima use uno que él conoce y, cuando ella entra, hereda la sesión autenticada. La causa es reutilizar el identificador anterior (CWE-384); se corrige destruyéndolo y emitiendo otro al autenticar (`v5.0.0-7.2.4`). No se ve usando la aplicación con normalidad; se detecta comprobando si el identificador previo sigue sirviendo después.

**CSRF.** El navegador añade las cookies de un sitio aunque la petición venga de otra página. Un formulario malicioso puede aprobar un pedido en nombre de la víctima sin ver su cookie ni su clave (CWE-352). La defensa se compone de capas: `SameSite=Lax` (3.3.2, L2), métodos distintos de GET para modificar datos (3.5.3, L1) y un token anti-CSRF impredecible, atado a la sesión y validado en el servidor en cada petición que cambia algo (3.5.1, L1). El token debe comprobarse, no bastar con que exista: un campo `csrf_token` que el servidor ignora es decoración.

## Autorización: qué puede hacer cada quien

Saber quién eres no responde la pregunta que decide la seguridad: ¿puedes hacer esto, sobre este dato, ahora? Ninguna herramienta descubre ese control por sí sola, porque las reglas viven en el negocio. De ahí que el primer requisito del capítulo sea documentarlas (`v5.0.0-8.1.1`, L1): qué funciones hay, qué roles las usan y qué reglas rigen cada dato.

### Función y dato

ASVS separa dos controles que se confunden con facilidad:

- **Nivel de función** (`v5.0.0-8.2.1`, L1): ¿este rol puede ejecutar esta operación? ¿Un mecánico puede crear cuentas?
- **Nivel de dato** (`v5.0.0-8.2.2`, L1): ¿este usuario puede ver este registro? ¿Bruno, encargado, puede abrir el pedido 3, que pertenece a otro taller?

El error típico es quedarse en el primero. Se conoce como IDOR (Insecure Direct Object Reference) o, en API, BOLA (Broken Object Level Authorization): la aplicación localiza el registro por un identificador que llega del cliente (`/pedidos/3`) y lo entrega sin mirar de quién es. Bastó cambiar el 1 por el 3; la traza parece normal. Es CWE-639. Existe un tercer nivel, el de campo (`v5.0.0-8.2.3`, L2), que protege atributos: que el mecánico vea el pedido pero no el margen, o que al editar un perfil no pueda enviar `rol` y cambiarlo (asignación masiva, CWE-915).

### El servidor decide, siempre

El servidor decide con datos que él mismo conoce, jamás con datos que aporta el cliente (`v5.0.0-8.3.1`, L1). Esconder el botón «Aprobar» mejora la interfaz, pero no protege: cualquiera puede fabricar la petición a mano. El rol se toma de la sesión, no de un `rol=encargado` que venga en la petición.

### Un RBAC que no se rompa

El modelo dominante es el control basado en roles (RBAC): se crean roles, se asignan permisos a los roles y roles a las personas. Su punto débil son las reglas que dependen del dato («el encargado solo aprueba pedidos de su taller»); se resuelven cruzando el rol con una condición sobre el recurso.

Tres decisiones distinguen un RBAC sólido de uno frágil:

1. **Denegar por defecto.** Se enumera lo permitido y se rechaza el resto. Si alguien añade una función sin protegerla, nadie podrá usarla —un fallo visible— en vez de todos —un fallo invisible y explotable.
2. **Centralizar la comprobación.** Una sola función o capa por la que pase toda operación, no un `if rol == ...` copiado por cien rutas.
3. **Filtrar en la consulta.** `WHERE id = ? AND taller_id = ?` antes que recuperar el registro y decidir después: así el dato ajeno nunca llega a la memoria de la aplicación.

### 403 o 404

Si alguien pide un pedido de otro taller, un 403 confirma que existe y facilita enumerar identificadores. Para recursos de otro propietario es preferible responder como si no existieran (404); para un rol sin permiso de función, 403. No son lo mismo. El intento se registra (`v5.0.0-16.3.2`, L2): recorrer identificadores ajenos es una señal que alguien debería atender.

### Varios clientes en la misma aplicación

En una aplicación multi-inquilino, cada acceso a datos incorpora el identificador del inquilino tomado de la sesión, nunca el de la petición (`v5.0.0-8.4.1`, L2). Si la aplicación crece, conviene que ese filtro lo ponga una capa de acceso a datos y que resulte imposible olvidarlo.

El panel de administración interno merece un trato aparte: separar los roles de personal de los de cliente, exigir MFA, aplicar los tiempos de sesión más cortos y no publicarlo en la misma dirección. Es una decisión de red y despliegue.

## Estándares: no inventes el protocolo

OAuth 2.0 (RFC 6749) es un marco de autorización delegada, no de autenticación: permite que una aplicación llegue a recursos del usuario con un permiso limitado y revocable, sin recibir su clave. OpenID Connect añade la capa de identidad que faltaba: un token que declara quién es el usuario y cómo se autenticó. Los fallos habituales son no validar `state`, aceptar direcciones de retorno demasiado abiertas, pedir alcances de más o guardar los tokens donde un script los lea.

SAML 2.0, anterior y basado en XML, es común en el acceso único corporativo. Su riesgo principal es no comprobar bien la firma de la aserción (`v5.0.0-6.8.2`, L2). La regla vale para todos: usar una biblioteca madura y configurarla bien; no escribir el protocolo a mano.

## Del hallazgo a la prueba

Cada requisito se contrasta con dos pruebas. La hostil intenta lo prohibido y verifica que falla; la legítima realiza la operación normal y comprueba que sigue funcionando. Sin la segunda, una corrección que rechaza a todo el mundo aprobaría con nota las pruebas hostiles.

El nombre de la prueba incluye el requisito: `test_v5_0_0_8_2_2_un_taller_no_ve_los_pedidos_de_otro`. El informe indica así qué requisito y qué versión se verifican. Una prueba omitida (`skipped`) no equivale a superada: significa que el requisito sigue pendiente.

| Hallazgo | Causa raíz | Requisito | Verificación |
|---|---|---|---|
| Dos mensajes de error distintos | CWE-204 | 6.3.8 (L3) | Mismo mensaje y mismo tiempo |
| Identificadores secuenciales | CWE-330 | 7.2.3 (L1) | Longitud y ausencia de patrón numérico |
| El identificador no cambia al entrar | CWE-384 | 7.2.4 (L1) | El anterior deja de valer |
| La sesión no caduca | CWE-613 | 7.3.1, 7.3.2 (L2) | Reloj inyectable |
| Cerrar sesión no la destruye | CWE-613 | 7.4.1, 7.4.2 (L1) | El identificador no vale después |
| Cookie sin atributos | CWE-614, CWE-1004 | 3.3.1 a 3.3.4 | Una prueba por atributo |
| Un taller ve pedidos de otro | CWE-639 | 8.2.2 (L1), 8.4.1 (L2) | Ajeno rechazado, propio visible |
| El rol viaja en la petición | CWE-807 | 8.3.1 (L1) | `rol=encargado` se ignora |
| Aprobar sin token CSRF | CWE-352 | 3.5.1 (L1) | Sin token y con token falso, rechazado |

## Errores frecuentes

- Mezclar identificación, autenticación y autorización.
- Delatar cuentas con el mensaje de error y también con el tiempo de respuesta.
- Fiar la comprobación al cliente o a un campo oculto.
- Reutilizar el identificador de sesión al autenticarse.
- Cerrar sesión borrando solo la cookie del navegador.
- Saltarse la comprobación por dato porque ya existe la de función.
- Aceptar un certificado de servidor sin validarlo en una red empresarial.

## Glosario

| Término | Definición |
|---|---|
| MFA | Autenticación con factores de familias distintas. |
| IDOR / BOLA | Acceso a un registro ajeno cambiando su identificador. |
| CSRF | Petición forzada desde otro sitio con la sesión de la víctima. |
| RBAC | Control de acceso basado en roles. |
| Cookie opaca | Identificador sin significado que remite a un estado guardado en el servidor. |
| HSTS | Cabecera que obliga al navegador a usar HTTPS. |
| OIDC | Capa de identidad sobre OAuth 2.0. |

## Fuentes

- OWASP, *ASVS 5.0.0* (mayo de 2025), capítulos 3, 6, 7, 8 y 16; *Top 10:2025* (A01 y A07).
- MITRE, CWE-204, CWE-330, CWE-352, CWE-384, CWE-613, CWE-614, CWE-639, CWE-807, CWE-915 y CWE-1004.
- NIST, *SP 800-63B*, revisión 4 (julio de 2025).
- IETF, *RFC 6749* (OAuth 2.0) y *OpenID Connect Core*; OASIS, *SAML 2.0*.
