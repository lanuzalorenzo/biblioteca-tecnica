# Publicación con SBOM y firma

Enviar un paquete sin cadena de custodia es confiar en quien lo trae. Si el destinatario no sabe quién lo cerró, ni qué lleva dentro, ni si alguien lo abrió por el camino, solo le queda confiar. Con software pasa lo mismo: entre el commit y el servicio en producción hay compilación, dependencias, registro y despliegue, y cada salto es una ocasión de cambiar el artefacto.

El ciclo de la imagen y del registro está en [Etiquetas, registros y multiarquitectura](../contenedores/etiquetas-registros-y-multiarquitectura.md), y la construcción de imágenes en [Construir imágenes](../contenedores/construir-imagenes.md). Esta nota se ocupa de las tres piezas que permiten comprobar el paquete al final del trayecto: el digest, el inventario de componentes (SBOM) y la firma o atestación, junto con la decisión de qué se verifica antes de desplegar.

## Tres piezas que no son lo mismo

| Pieza | Qué responde | Qué no prueba |
|---|---|---|
| Digest | ¿Qué bytes exactos son? | Que esos bytes sean seguros |
| SBOM | ¿Qué componentes contiene? | Que no haya vulnerabilidades ni licencias incompatibles |
| Firma y atestación | ¿Quién firmó ese digest y qué declara? | Que el firmante no se haya equivocado o comprometido |

El **digest** es la huella criptográfica del artefacto y no cambia; la etiqueta es solo un puntero que puede moverse. Por eso se promueve y se despliega por digest, y la etiqueta queda como comodidad para las personas. La diferencia entre una etiqueta móvil, el ID local y el digest está en [Etiquetas, registros y multiarquitectura](../contenedores/etiquetas-registros-y-multiarquitectura.md).

El **SBOM** (*Software Bill of Materials*, lista de materiales del software) es el inventario de componentes del artefacto: bibliotecas, paquetes del sistema, versiones, licencias y relaciones de dependencia. Los formatos habituales son CycloneDX y SPDX. Conviene generarlo desde el artefacto final —las capas y paquetes que realmente contiene la imagen— y no solo desde el fichero de dependencias del código, porque la imagen base y las capas del sistema también forman parte del artefacto. En una construcción multi-etapa las herramientas de compilación se quedan en la etapa de compilación y no llegan a la imagen final, como se explica en [Despliegue y calidad](../aspnet-core-mvc/despliegue-y-calidad.md); el SBOM describe lo que sí queda en ella. El escaneo de vulnerabilidades cruza esa lista con avisos conocidos.

La **firma** liga una identidad a un digest. Una **atestación** es una firma sobre una declaración, como «este SBOM corresponde a este digest» o «esta imagen se construyó desde este commit en este flujo». La procedencia (*provenance*) es el caso concreto de declarar cómo se construyó el artefacto. Una firma válida demuestra integridad y origen; no demuestra que el código no tenga fallos.

## Secuencia de publicación

1. **Construir una vez desde un commit identificado.** El commit queda fijado en el registro de la ejecución. Las acciones y herramientas de compilación se fijan a una versión o commit concreto, no a una referencia móvil. Las dependencias salen de un fichero bloqueado y se revisan en el cambio.
2. **Escanear el artefacto.** El análisis de dependencias, secretos, configuración de infraestructura y vulnerabilidades de la imagen se ejecuta en el mismo pipeline. La política de bloqueo se decide antes: un hallazgo crítico con corrección disponible no debería llegar a producción solo porque el pipeline termine en verde.
3. **Generar el SBOM del artefacto final.** Se guarda como documento aparte y se asocia al mismo digest. Si se adjunta al registro como artefacto OCI referenciado o se enlaza desde una atestación, el inventario viaja con la imagen en lugar de quedarse en una carpeta temporal del runner.
4. **Firmar el digest y atestar el SBOM y la procedencia.** Se firma el digest ya calculado, no una etiqueta. La imagen, su SBOM, la firma y la declaración de procedencia forman un conjunto comprobable.
5. **Publicar en el registro con permisos mínimos.** El trabajo que sube la imagen solo necesita escritura en el registro; el que firma no tiene por qué poder reescribir el código. En un registro que admita inmutabilidad de etiquetas o retención, se activa para que una etiqueta publicada no se reutilice con otro contenido.
6. **Promover el mismo digest entre entornos.** La imagen que pasó las pruebas de integración es la que se firma y la que se despliega en producción. No se reconstruye para cada entorno, porque una reconstrucción es otro artefacto y necesita otro digest, otro SBOM y otra firma.

El pipeline de una API .NET encaja en esta secuencia sin cambiar el modelo de publicación: la imagen se construye en etapas, se analiza y se firma antes de desplegar. La parte propia de ASP.NET Core está en [Despliegue y calidad](../aspnet-core-mvc/despliegue-y-calidad.md).

## Quién firma y con qué identidad

La firma solo vale si la identidad del firmante está restringida y se puede comprobar. Hay dos formas habituales:

- **Con clave gestionada.** La clave privada vive en un módulo de seguridad o en un almacén de claves como Key Vault y nunca sale de allí. La firma se hace pidiendo al servicio que firme el digest. La clave se rota y se revoca, y el verificador debe conocer la clave pública o el certificado vigente.
- **Sin clave (*keyless*), con OIDC.** El flujo de CI obtiene un token OIDC de corta duración, lo cambia por un certificado efímero y firma el artefacto. La operación queda registrada en un registro de transparencia público. El verificador no confía en «una firma cualquiera»: comprueba el emisor OIDC y la identidad del flujo, por ejemplo el repositorio y la rama o el entorno que ejecutó la publicación.

En los dos casos, la identidad que firma se separa de la que desarrolla. Un flujo disparado por cualquier rama no debería poder firmar con la identidad de producción; las condiciones de la federación OIDC y la protección de la rama principal son lo que impide que un cambio no revisado obtenga una firma de release. Los permisos del flujo de CI se conceden por trabajo y solo los necesita: leer el código, escribir en el registro y, si se usa OIDC, pedir el token de identidad.

## Verificar antes de desplegar

Verificar no es comprobar que el archivo de firma existe. Hay que comprobar que la firma corresponde al digest que se va a ejecutar, que la identidad del firmante es la esperada y que el emisor es el correcto. Un comando de verificación tiene esta forma; los valores exactos dependen de la herramienta y del emisor configurado:

```bash
cosign verify \
  --certificate-identity "https://github.com/<organizacion>/<repositorio>/.github/workflows/<flujo>.yml@refs/heads/main" \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
  <registro>/<imagen>@sha256:<digest>
```

Para una atestación de SBOM o de procedencia se verifica de forma parecida, indicando el tipo de declaración y la misma identidad esperada. La verificación debe formar parte de la puerta de despliegue —en CI, en el controlador de admisión del clúster o en la política del registro— y bloquear cuando falta firma o identidad, no limitarse a registrar un aviso. El estado de las comprobaciones se puede consultar después junto al resto de la telemetría de la entrega, como se describe en [Monitorización](../monitorizacion/monitorizacion.md).

## Límites de la comprobación

El paquete firmado no es un paquete auditado. Un atacante que consigue ejecutar código en el flujo de publicación puede construir una imagen maliciosa y firmarla con la identidad correcta; la firma prueba que salió de ese flujo, no que el flujo sea inatacable. De ahí que las protecciones de rama, los permisos mínimos y la revisión de cambios sigan siendo necesarias.

Un SBOM bien generado tampoco resuelve la gestión de vulnerabilidades. Inventaría lo que hay; las vulnerabilidades cambian cuando se publica un aviso nuevo, aunque el artefacto no haya cambiado. Hay que volver a cruzar el SBOM con las fuentes de avisos y decidir cuándo se actualiza la imagen base o la dependencia. El marco de riesgos y la respuesta a componentes vulnerables están en [Fuentes abiertas y listas de riesgos](../puesta-en-produccion-segura/fuentes-abiertas-y-listas-de-riesgos.md).

Por último, el SBOM puede revelar componentes internos, versiones y licencias. En artefactos públicos o compartidos conviene decidir qué se publica y qué se entrega solo al consumidor autorizado, sin que esa decisión deje al verificador sin el inventario que necesita. La política de seguridad y gobierno del registro y de los recursos de Azure se apoya en los controles de [Seguridad y gobierno en Azure](../seguridad-y-gobierno/seguridad-y-gobierno.md).

## Qué revisar

- ¿Se construye una sola vez y se promueve el mismo digest entre entornos?
- ¿Las etiquetas son solo punteros y el despliegue fija el digest?
- ¿El SBOM se genera del artefacto final y se conserva asociado a ese digest?
- ¿La firma cubre el digest correcto y la identidad del firmante está restringida por repositorio, rama o entorno?
- ¿El verificador comprueba identidad y emisor, no solo la existencia de una firma?
- ¿El despliegue bloquea artefactos sin firma o con SBOM ausente cuando la política lo exige?
- ¿La política de vulnerabilidades vuelve a evaluar el inventario cuando cambian los avisos?
- ¿El flujo de publicación tiene permisos mínimos y la rama principal está protegida?
