# Cómputo para aplicaciones

Elegir dónde corre una aplicación es como decidir entre alquilar un local completo o instalarse en un edificio con servicios compartidos. En el local se hace lo que se quiera, pero la calefacción, la limpieza y las cerraduras corren por cuenta de quien lo ocupa. En el edificio compartido se paga por lo que se usa y algunas cosas vienen resueltas, a cambio de respetar las normas de la comunidad.

Los servicios y sus diferencias generales están en [Cómputo en Azure](../computo/computo.md). Esta nota se queda con la decisión desde la aplicación: qué forma tiene la carga, qué la plataforma resuelve y qué sigue siendo responsabilidad del equipo.

## Elegir por forma de la carga

| Opción | Unidad que se despliega | Cuándo encaja |
|---|---|---|
| App Service | Código o contenedor web | Aplicaciones web y API HTTP con tráfico constante |
| Container Apps | Imagen de contenedor | Varios servicios pequeños, colas o cargas intermitentes con escalado a cero |
| Azure Functions | Una función con disparador | Tareas cortas que reaccionan a mensajes, ficheros o temporizadores |
| AKS | Manifiestos y contenedores | Hace falta el ecosistema de Kubernetes: operadores, CRD o malla |
| Máquinas virtuales | Sistema operativo completo | Software propietario, agentes concretos o requisitos de sistema |

La forma de la carga manda más que la preferencia del equipo. Una API HTTP sencilla cabe en App Service o en Container Apps sin operar un clúster. Una arquitectura que no necesita operadores ni API de Kubernetes no se simplifica metiendo AKS: se complica. En App Service se paga el plan, en Container Apps y Functions el escalado a cero abarata las cargas intermitentes, y en AKS se pagan los nodos; el plano de control solo se cobra si se elige el nivel estándar o de pago, porque el nivel Free no lo cobra. La capacidad de cada plan y los límites de cada servicio están en [Cómputo en Azure](../computo/computo.md).

## Lo que la aplicación tiene que cumplir

La plataforma solo puede escalar, reiniciar y sustituir instancias si la aplicación está preparada para perderlas. Estas condiciones son más importantes que la elección del servicio:

- **Sin estado en memoria.** La sesión, la caché local y los trabajos en curso no pueden vivir solo en el proceso. Si una petición puede caer en otra instancia, el estado compartido va a un almacén común. La sesión web tiene su propio tratamiento en [Autenticación, sesiones y control de acceso](../puesta-en-produccion-segura/autenticacion-sesiones-y-control-de-acceso.md).
- **Configuración por entorno.** La aplicación lee cadenas de conexión, URLs y opciones del entorno o de un almacén de configuración. Lo que cambia entre entornos no va dentro de la imagen ni del binario.
- **Puerto y proxy.** La aplicación escucha en el puerto que indique la plataforma o el entorno, no en uno fijo asumido. Detrás de un proxy que termina TLS hay que confiar en las cabeceras reenviadas solo desde el proxy, para generar bien las URLs y las redirecciones.
- **Salud y apagado ordenado.** Un endpoint de salud permite saber si la instancia puede recibir tráfico. Al recibir la señal de parada, la aplicación termina las peticiones en curso dentro de un plazo razonable en lugar de cortarlas.
- **Arranque repetible.** Las migraciones de base de datos se ejecutan como un paso controlado del despliegue, no como carrera entre instancias que arrancan a la vez. El mismo arranque no debe duplicar datos ni trabajos.
- **Registros fuera del disco local.** Los registros van a la salida estándar o a un colector como el descrito en [Monitorización](../monitorizacion/monitorizacion.md). Un fichero escrito en el disco de una instancia desaparece al recrearla y no se comparte con las demás.

El disco local de una instancia es efímero en las plataformas gestionadas. Sirve para temporales y caché reconstruible; no para datos que haya que conservar.

## Entrada, salida y secretos

La red se diseña en dos direcciones que se confunden a menudo, como se explica en [Red en Azure](../red/red.md). La **entrada** decide quién alcanza la aplicación: publicación externa, ingress interno, restricciones de acceso o punto de conexión privado. La **salida** decide por dónde llega la aplicación a los recursos privados: integración con red virtual o subred de salida. Abrir la entrada no da acceso a la base de datos, y cerrar la salida no protege la API de internet.

En App Service, las restricciones de acceso filtran el origen de las peticiones y las ranuras pueden tener sus propias reglas. Container Apps distingue ingress externo o interno y permite limitar el origen. En ambos casos, el certificado lo gestiona la plataforma; si hay un servicio delante, como Front Door o Application Gateway, la aplicación recibe tráfico de ese intermediario y debe aceptar su identificador o cabecera de reenvío solo desde él.

Los secretos siguen la misma regla en todos los servicios: **la aplicación no guarda credenciales**. Para leer un secreto de Key Vault, descargar una imagen de un registro o acceder a una base de datos, el recurso usa una identidad administrada con el rol mínimo. La autenticación de la aplicación que llama y la identidad del recurso que habla con otro servicio de Azure son dos planos distintos; el segundo se detalla en [Entra ID para aplicaciones](entra-id-para-aplicaciones.md).

## Publicar sin rehacer el artefacto

Las ranuras de App Service y las revisiones de Container Apps permiten preparar una versión nueva y dirigir tráfico hacia ella sin crear otro servicio. El intercambio de ranuras calienta la ranura de destino antes de cambiar el tráfico, pero no hace magia con cambios incompatibles de esquema ni con procesos que solo pueden ejecutarse una vez. El ajuste de ranura (*deployment slot setting*) fija lo que no se intercambia y se queda en cada ranura, como la cadena de conexión de producción; el resto de la configuración viaja con la versión nueva. El comportamiento de ranuras y revisiones está en [Cómputo en Azure](../computo/computo.md).

En contenedores, el despliegue se hace por **digest** y no por una etiqueta móvil como `latest`. El digest identifica exactamente la imagen que se comprobó; una etiqueta es solo un puntero que puede cambiar. El mismo artefacto que pasó las pruebas en un entorno se promueve tal cual al siguiente, sin reconstruir con otra fecha ni otro sistema operativo de compilación. El procedimiento completo está en [Publicación con SBOM y firma](publicacion-con-sbom-y-firma.md).

La infraestructura se declara en Bicep u otra herramienta de infraestructura como código, no se construye a mano en el portal. Los nombres salen de una convención y los grupos de recursos se separan por ciclo de vida, como se recuerda en [Fundamentos de Azure](../fundamentos/fundamentos.md). Un cambio urgente en el portal que el siguiente despliegue deshace indica que el repositorio manda; si sobrevive en silencio, el entorno ya no es reproducible.

## Capacidad, disponibilidad y coste

Para la aplicación, el mínimo de escalado sostiene la capacidad base y evita arranques en frío, y el máximo evita que un fallo o un pico se lleven por delante la factura. Las reglas se prueban con carga parecida a la real: el número de peticiones por segundo no siempre predice el consumo de CPU o de base de datos. El funcionamiento del escalado está en [Cómputo en Azure](../computo/computo.md).

Repartir instancias entre zonas de disponibilidad protege de la caída de un centro de datos, pero exige que la base de datos y el almacén compartido aguanten el mismo reparto. Un servicio de cómputo redundante conectado a un almacén de una sola zona traslada el punto único de fallo en lugar de eliminarlo. Las zonas y los conjuntos de disponibilidad se explican en [Cómputo en Azure](../computo/computo.md).

Un presupuesto avisa; no corta el consumo. Para que el coste se impute bien, las etiquetas se imponen por política sobre el grupo de recursos en lugar de confiar en que se escriban a mano. El detalle de jerarquía, políticas y etiquetas está en [Fundamentos de Azure](../fundamentos/fundamentos.md) y [Seguridad y gobierno en Azure](../seguridad-y-gobierno/seguridad-y-gobierno.md).

## Qué revisar

- ¿La aplicación arranca y sirve con la configuración inyectada por el entorno, sin ficheros locales?
- ¿Puede perder una instancia en mitad de una petición sin perder estado ni trabajo?
- ¿Escucha en el puerto que le da la plataforma y lee las cabeceras reenviadas solo desde su proxy?
- ¿Tiene comprobación de salud y un apagado ordenado con plazo?
- ¿Las migraciones y tareas de un solo uso corren fuera del arranque de cada réplica?
- ¿La entrada y la salida están diseñadas por separado y la red privada tiene DNS resuelto?
- ¿El despliegue usa una identidad administrada, un digest inmutable y una plantilla versionada?
- ¿El mínimo y el máximo de escalado y las zonas de disponibilidad encajan con la base de datos y el presupuesto?
