# Artefactos forenses en Windows

Quien entra en una casa deja huellas sin proponérselo: una puerta entornada, una taza en el fregadero, barro en el felpudo. Windows hace lo mismo. El sistema anota por su cuenta qué programas se ejecutaron, qué archivos y carpetas se abrieron, qué dispositivos se conectaron y a qué redes llegó el equipo, y muchos de esos rastros sobreviven al cierre de sesión y al reinicio. Esta nota reúne los principales artefactos, explica qué pregunta responde cada uno y advierte de sus límites.

## Qué es un artefacto forense

Un **artefacto** es el rastro, archivo o registro que el sistema o una aplicación dejan de forma involuntaria al usarse. Es la materia prima del análisis, no la conclusión: un artefacto no demuestra por sí solo que alguien hizo algo, sino que el sistema registró un hecho.

La conclusión sale de cruzar varios artefactos compatibles entre sí y descartar explicaciones alternativas. Un `Prefetch` de un programa puede convivir con un borrado del ejecutable; el `Amcache` puede fechar su primera aparición; el registro de eventos puede situar el inicio de sesión que lo lanzó. Cada pieza aísla una pregunta distinta.

Conviene fijar antes el vocabulario:

- **Timestamp:** marca de tiempo asociada a un evento. Puede estar en UTC o en hora local y no siempre coincide con la hora real del sistema.
- **Hive:** archivo del registro de Windows (`SYSTEM`, `SOFTWARE`, `SAM`, `SECURITY`, `NTUSER.DAT`).
- **EVTX:** formato de los registros de eventos de Windows.
- **USN Journal:** diario de cambios del sistema de archivos NTFS, que anota cada modificación de un fichero.

Los artefactos se agrupan en cuatro familias, que se corresponden con las cuatro preguntas básicas del análisis: qué se ejecutó, qué dejó el sistema, qué hizo el usuario y con quién habló el equipo.

## Ejecución de programas

| Artefacto | Dónde vive | Qué responde | Límite |
|---|---|---|---|
| **Prefetch** (`.pf`) | `%SystemRoot%\Prefetch` | Nombre del ejecutable, ruta, bibliotecas y DLL asociadas, recuento de ejecuciones y primeras y últimas 8 ejecuciones; presente desde Windows XP hasta 11 | Se puede desactivar; se conserva un número limitado de entradas y no un histórico completo |
| **SysMain / SuperFetch** (`Ag*.db`) | `%SystemRoot%\Prefetch` | Predicción de uso de aplicaciones y patrones de arranque; de Vista a 11 | Puede no existir si el servicio está parado; en SSD suele estar desactivado porque no aporta la mejora de un disco mecánico |
| **Amcache** (`Amcache.hve`) | `%SystemRoot%\AppCompat\Programs` | Primera vez que se vio un ejecutable, ruta, metadatos y hash SHA-1; de Windows 7 a 11 | Base de datos derivada; puede estar incompleta en sistemas muy antiguos |
| **Shimcache / AppCompatCache** | Colmena `SYSTEM` (`ControlSet...\Control\Session Manager\AppCompatCache`) | Ejecutables registrados por el gestor de compatibilidad: ruta completa, marcas de tiempo y, según versión, hash SHA-1; hasta Windows 11 | No siempre demuestra ejecución por sí solo; el formato cambia entre versiones |
| **UserAssist** | `NTUSER.DAT\...\Explorer\UserAssist` | Programas y accesos lanzados desde el escritorio o el explorador, con contador y última ejecución; nombres en ROT13 | No cubre todo lo que se ejecuta desde consola o servicios; la disponibilidad cambia entre versiones |
| **SRUM** (`SRUDB.dat`) | `%SystemRoot%\System32\sru` | Consumo de CPU, red y batería por aplicación y usuario; útil para detectar exfiltración por consumo de red anómalo | Requiere interpretar una base ESE y relacionarla con otros registros |

La ausencia de `Prefetch` no demuestra que un programa no se ejecutara: el servicio pudo estar desactivado, la entrada pudo borrarse o el binario pudo correr desde un medio extraíble.

## Sistema, registro y memoria

- **Registro de Windows.** Los hives `SYSTEM`, `SOFTWARE`, `SAM` y `SECURITY` están en `%SystemRoot%\System32\config`; el del usuario, `NTUSER.DAT`, en su perfil. Guardan configuración de hardware y software, servicios, usuarios locales y claves de conexión. Son la base de casi todos los demás artefactos.
- **Registros de eventos (EVTX).** Viven en `%SystemRoot%\System32\winevt\Logs`. Son XML estructurado y cubren seguridad, sistema y aplicaciones. El registro `Security` incluye inicios de sesión correctos (4624), fallidos (4625) y creación de procesos (4688) cuando la auditoría lo tiene activado; el registro `System` recoge la instalación de servicios (7045). Sin política de auditoría, el evento no existe.
- **Logs del sistema.** `CBS.log` documenta la instalación de componentes y actualizaciones, y `setupapi.dev.log` las instalaciones de controladores y actualizaciones. Sirven para fechar cambios de software.
- **Hiberfil, pagefile y swapfile.** `hiberfil.sys` es el volcado comprimido que Windows escribe al hibernar: puede contener procesos, conexiones y claves del estado latente. `pagefile.sys` y `swapfile.sys` guardan páginas de memoria. Son fuentes pasivas: aportan contexto, pero no sustituyen a un volcado controlado.
- **Volume Shadow Copies (VSS).** Instantáneas automáticas de bloques que existen si la característica está activada. Permiten recuperar una versión anterior a un incidente o comparar el estado de un fichero antes de una modificación o borrado. Se listan con `vssadmin list shadows`.
- **`$MFT` y `$UsnJrnl`.** La tabla maestra de NTFS registra cada fichero y carpeta y sus atributos, con marcas de tiempo **MACE** (modificación, acceso, cambio de metadatos y creación). El diario USN anota altas, borrados y modificaciones; `$MFT` y `$UsnJrnl` son fuentes distintas y complementarias. Cambiar el contenido actualiza la marca de modificación; cambiar metadatos como permisos o nombre actualiza la de cambio. Juntos permiten reconstruir qué se creó, renombró o eliminó y cuándo, incluso si el archivo ya no está.

## Actividad del usuario

| Artefacto | Dónde vive | Qué responde |
|---|---|---|
| **Accesos directos (`.lnk`)** | `%APPDATA%\Microsoft\Windows\Recent` | Archivos abiertos recientemente, ruta original, volumen, MAC del equipo de origen si era de red y fechas de acceso |
| **Jump Lists** | `%APPDATA%\Microsoft\Windows\Recent\AutomaticDestinations` y `CustomDestinations` | Archivos recientes por aplicación y por tipo de tarea |
| **ShellBags** | `NTUSER.DAT` y `UsrClass.dat` | Carpetas visitadas en el Explorador (incluidos recursos USB y Samba), su tamaño y posición de ventana; demuestra que una carpeta se exploró |
| **Papelera de reciclaje** | `C:\$Recycle.Bin\<SID>` | Archivos borrados: `$I` guarda la ruta original, la fecha de borrado y el tamaño; `$R` el contenido |
| **Caché de miniaturas** | `%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache_*.db`; en versiones antiguas `thumbs.db` | Imágenes en miniatura de archivos que ya no existen en su ubicación original. Conviene verificar en la guía de la versión exacta qué fichero corresponde a cada sistema |
| **Centro de notificaciones** | `%LOCALAPPDATA%\Microsoft\Windows\Notifications\wpndatabase.db` | Avisos, alertas, previsualizaciones de correo y chat e interacciones de las aplicaciones |

## Conectividad, red y nube

- **WebCache** (`WebCacheV01.dat`): historial, caché, cookies, descargas y búsquedas de navegadores basados en Chromium y de algunas aplicaciones del sistema, con marcas de tiempo. En versiones antiguas de Edge las páginas visitadas en modo InPrivate podían quedar en la base normal con una marca de modo privado. Las entradas pueden estar cifradas y su lectura exige la clave del perfil.
- **OneDrive:** registros de sincronización local, archivos sincronizados y cuentas asociadas. La fecha del sistema no siempre coincide con la del servidor. En cuentas Business la alteración de cabeceras o metadatos puede cambiar el hash del fichero en la nube respecto a la copia local; no usar el hash remoto como prueba directa del contenido local.
- **Cortana y asistentes:** bases de datos locales con consultas, recordatorios, búsquedas y coordenadas geográficas. Su presencia y formato cambian según la versión y la configuración.
- **Aplicaciones modernas:** cada paquete de la Microsoft Store mantiene sus propios datos en `%LOCALAPPDATA%\Packages`, con bases SQLite, XML o JSON. Ahí quedan mensajes, ajustes y registros de uso; también pueden guardar previsualizaciones o notificaciones.

## Cómo se leen juntos

El valor forense está en la correlación. Un ejemplo de cadena: `Prefetch` confirma que se ejecutó una herramienta; `Amcache` fecha su primera aparición; `UserAssist` sitúa su lanzamiento desde el escritorio; el evento 4688 añade el proceso y su línea de comandos; el diario USN muestra un borrado posterior; el `$MFT` conserva la entrada; y `VSS` permite comparar el estado anterior. Ninguno de esos pasos, por separado, sostiene la conclusión.

Tres cautelas antes de escribir nada:

1. **Zona horaria.** Normaliza todas las marcas a UTC y documenta la conversión. Un desfase de una hora cambia la secuencia de los hechos.
2. **Hora del sistema.** Un reloj manipulado o desincronizado altera todos los artefactos. Contrasta con fuentes externas cuando sea posible.
3. **Ausencia de rastro.** No equivale a inocencia ni a inexistencia: el artefacto pudo borrarse, desactivarse o no haberse generado nunca.

## Documentar la lectura

Cada consulta a un artefacto se anota con los mismos datos que cualquier otra prueba: herramienta y versión, ruta de la copia sobre la que se trabajó, filtro o vista aplicada, fecha y resultado. Conviene guardar la salida bruta antes de resumirla y separar en el cuaderno lo que se observó de lo que se interpreta. Cuando dos utilidades discrepan sobre el mismo artefacto, se documenta la discrepancia y se vuelve a la fuente original.

El análisis se hace siempre sobre una copia verificada y con la cadena de custodia documentada, como se explica en [Metodología, adquisición y cadena de custodia](metodologia-adquisicion-y-custodia.md). Las herramientas que leen estos artefactos están en [Herramientas forenses en Windows](herramientas-forenses-windows.md).

## Fuentes

- Microsoft Learn: documentación de Prefetch, registro de eventos de seguridad y diario de cambios USN de NTFS.
- NIST. *SP 800-86, Guide to Integrating Forensic Techniques into Incident Response*.
- RFC 3227: directrices para la recogida y el almacenamiento de evidencias.
