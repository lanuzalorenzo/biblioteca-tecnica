<img src="../assets/iconos/azure.svg" width="64" alt="Azure de aplicación">

# Azure de aplicación

Poner una aplicación en Azure no es elegir dónde se enciende una máquina. Es como abrir un local: primero se decide el local y lo que se queda del edificio, después quién entra y con qué llave, y por último cómo llega el género hasta la estantería sin que nadie lo cambie por el camino. Las tres decisiones se toman juntas porque se condicionan entre sí.

Los módulos de Azure de la biblioteca explican la plataforma por piezas. Este módulo se queda con el tramo que une un repositorio con una aplicación en marcha: dónde se ejecuta, cómo se identifica ante quien la llama y cómo se publica un artefacto cuyo origen y contenido se puedan comprobar. La teoría general no se repite aquí; cada nota enlaza a la página que la desarrolla.

## Contenido

| Nota | Qué trata |
|---|---|
| [Cómputo para aplicaciones](computo-de-aplicaciones.md) | Elegir entre App Service, Container Apps, Functions, AKS y máquinas virtuales desde lo que exige la aplicación |
| [Entra ID para aplicaciones](entra-id-para-aplicaciones.md) | Registro de aplicación, flujos OAuth 2.0 y OIDC, validación de tokens, permisos e identidades sin secreto |
| [Publicación con SBOM y firma](publicacion-con-sbom-y-firma.md) | Digest, inventario de componentes, firma y atestación para promover el mismo artefacto hasta producción |

## Relación con el resto de la biblioteca

La base de la plataforma está en [Fundamentos de Azure](../fundamentos/fundamentos.md), [Red en Azure](../red/red.md), [Cómputo en Azure](../computo/computo.md), [Identidad en Azure](../identidad/identidad.md), [Datos en Azure](../datos/datos.md), [Monitorización](../monitorizacion/monitorizacion.md), [Seguridad y gobierno en Azure](../seguridad-y-gobierno/seguridad-y-gobierno.md) y [Gestión de APIs en Azure](../gestion-de-apis/gestion-de-apis.md).

El empaquetado y el registro de imágenes se explican en [Contenedores](../contenedores/README.md), y la publicación desde una aplicación .NET en [Despliegue y calidad](../aspnet-core-mvc/despliegue-y-calidad.md). La autenticación web y el control de acceso a datos, con sus requisitos de verificación, están en [Autenticación, sesiones y control de acceso](../puesta-en-produccion-segura/autenticacion-sesiones-y-control-de-acceso.md).

## Cómo se leen

Las tres notas siguen el camino de una petición y de su código. Primero se decide el sitio donde corre la aplicación y qué tiene que cumplir para no pelearse con la plataforma. Después se resuelve la identidad: cómo obtiene un token quien llama, cómo valida la API ese token y cómo se identifica la aplicación ante los recursos de Azure. Al final se cierra el circuito de entrega para que lo que llega a producción sea exactamente el binario o la imagen que pasó las comprobaciones.

Cada nota se sostiene por separado. Quien ya conozca los servicios de Azure puede empezar por la tercera; quien venga de desarrollar la aplicación encontrará en la primera las decisiones que cambian al desplegarla.
