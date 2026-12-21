# Herramientas forenses en Windows

Un cirujano no opera con cualquier cuchillo ni en cualquier habitación: usa instrumental concreto, en un quirófano preparado, y cada pieza tiene una función. La estación de trabajo forense funciona igual. El analista dispone de un equipo aislado y de una herramienta por tarea —adquirir, leer el registro, revisar memoria, documentar—, y cada una debe justificarse antes de usarla. Esta nota ordena las herramientas por fase y recuerda sus límites.

## El entorno antes que la herramienta

La estación de trabajo forense (por ejemplo, una máquina Windows 11 dedicada) debe estar aislada de la red, con las herramientas instaladas de antemano y sin acceso a internet durante el análisis. El original no se conecta ni se abre: se adquiere su imagen, se verifica el hash y se trabaja sobre la copia en solo lectura. Cualquier herramienta que modificara la copia invalidaría el análisis.

Antes de abrir nada conviene fijar el orden de volatilidad —memoria, conexiones, discos— y anotar cada paso con hora, herramienta y resultado. Las herramientas se agrupan por fase para que esa elección sea explícita:

- **Imagen:** copia bit a bit de un dispositivo o volumen; se trabaja siempre sobre ella y nunca sobre el original.
- **Suite:** conjunto de utilidades empaquetadas para varias fases del análisis.
- **Cadena de custodia:** registro que enlaza la evidencia original, su hash y cada operación realizada sobre la copia.

## Límites de uso

Toda herramienta se aplica sobre una copia de un sistema cuya titularidad y autorización consten por escrito. El hash se comprueba al adquirir y al terminar; si cambia, la copia deja de ser válida como evidencia. Una licencia de prueba caduca y no se prolonga cambiando la fecha del sistema. Si una utilidad no soporta un formato o una versión, se anota la limitación en lugar de completar el hueco con una suposición.

## Adquisición, montaje y análisis de disco

| Herramienta | Licencia | Qué aporta |
|---|---|---|
| **FTK Imager** (Exterro) | Gratuita | Adquisición de imágenes de disco, pendrives y detección de particiones; montaje en solo lectura de imágenes (`.img`, `.E01`, `.AFF`), navegación por el árbol de archivos y comprobación de hashes (MD5/SHA-1/SHA-256). Interfaz gráfica. |
| **Autopsy** | Código abierto | Plataforma de análisis de disco con indexación de palabras clave, línea temporal, extracción de artefactos, visor de archivos eliminados y soporte de múltiples formatos de imagen. Interfaz gráfica de escritorio. |

**FTK Imager** se usa al principio: convierte la evidencia original en una imagen verificable y permite añadir una imagen como evidencia lógica o física, montar sus particiones y exportar ficheros. **Autopsy** entra después, cuando ya hay una copia y se busca qué contenían los archivos, los correos o los metadatos.

Un flujo típico con una imagen NTFS: se añade la imagen a FTK Imager, se distingue entre disco físico, lógico e imagen, se monta la partición de arranque y la partición NTFS, se navega hasta `Windows\System32\config` y se exportan `SYSTEM`, `SAM` y `SECURITY` (ignorando los `.LOG`) para abrirlos con WRR. Con Autopsy se crea un caso, se da un directorio de trabajo, se añade la imagen como host y se seleccionan **solo los módulos de ingesta necesarios** (actividad reciente, tipo de archivo): activar todos ralentiza el análisis sin aportar lo que se busca. La versión de prueba de OSForensics caduca a los 20–30 días; para un caso puntual puede usarse, pero no es una herramienta permanente sin licencia.

## Análisis del registro de Windows

| Herramienta | Licencia | Qué aporta |
|---|---|---|
| **MiTeC Windows Registry Recovery (WRR)** | Gratuita | Lectura y análisis de hives (`SYSTEM`, `SAM`, `SOFTWARE`, `SECURITY`, `NTUSER.DAT`) con información del equipo, aplicaciones instaladas y búsqueda por categorías. |
| **Eric Zimmerman Tools (EZ Tools)** | Código abierto | Ejecutables independientes: `Registry Explorer`, `LECmd`, `PECmd`, `JLEcmd`, `ShellBagsExplorer`, `AmcacheParser`, `MFTECmd` y otros. |

**WRR** lee hives sueltos: muestra información del equipo, aplicaciones instaladas y categorías del registro. Es la vía práctica para obtener el nombre del equipo desde `SYSTEM` cuando la imagen no se arranca: FTK Imager monta la partición y exporta la colmena; WRR la abre y muestra la sección de instalación de Windows.

**EZ Tools** es un conjunto de ejecutables independientes, no una suite monolítica. Se elige solo la utilidad que hace falta, se cita su versión y se ejecuta sin instalación: `PECmd` interpreta `Prefetch`, `LECmd` los accesos directos, `MFTECmd` el `$MFT` y el diario USN, y `JLEcmd` las Jump Lists. El significado de cada artefacto está en [Artefactos forenses en Windows](artefactos-forenses-windows.md).

## Actividad del usuario

**Passmark OSForensics** (comercial, con versión de evaluación de 20–30 días) es una suite gráfica que reúne análisis de actividad: indexación de archivos, recuperación de correos, historial web, `Prefetch`, `LNK`, `ShellBags`, dispositivos USB conectados, metadatos de archivos, firmas, recuperación de borrados y búsqueda de contraseñas en memoria. Resulta útil como vista integral cuando no se dispone de tiempo para montar varias utilidades sueltas; para análisis reproducibles se prefiere documentar la herramienta concreta y la consulta ejecutada. Reinstalar la prueba o cambiar la fecha del sistema no es una alternativa válida sin revisar las condiciones de uso.

## Análisis de memoria RAM

**Volatility Framework** (Open Source, GPL) analiza volcados de memoria y reconstruye procesos, conexiones, módulos cargados, comandos, memoria de procesos y variables de entorno. Existe en línea de comandos (Volatility 3, con símbolos ISF, y Volatility 2, con perfiles) y con interfaz gráfica (**Volatility Workbench**, que permite lanzar plugins como `pslist`, `pstree` o `consoles` y guardar las salidas). Su uso se desarrolla en [Volcado y análisis de memoria RAM](volcado-y-analisis-de-memoria-ram.md).

## Extracción de credenciales y cracking de hashes

| Herramienta | Licencia | Uso forense |
|---|---|---|
| **pwdump8** (blackMath) | Gratuita | Extrae de una imagen o de un sistema en vivo los hashes LM y NTLM de las cuentas locales, útil para auditar contraseñas de una copia autorizada. Se ejecuta como administrador indicando `SYSTEM` y `SAM` (y opcionalmente `SECURITY`); la salida muestra dos campos que pueden repetirse en varias cuentas. |
| **CrackStation** | Servicio web gratuito | Consulta hashes en tablas precalculadas y diccionarios; útil para contraseñas débiles, no para romper hashes fuertes. No subir hashes de un caso real sin autorización expresa. |
| **Hashcat** / **John the Ripper** | Código abierto / libre | Recuperan contraseñas a partir de hashes (`LM`, `NTLM`, `MD5`, `SHA`) mediante diccionario, reglas de mutación, tablas o fuerza bruta; Hashcat aprovecha GPU. |
| **`hashdump` de Volatility** | Incluida en Volatility | Alternativa en memoria: extrae hashes de cuentas locales del volcado sin montar el disco. |

Estas herramientas se aplican **solo** sobre copias de sistemas cuya titularidad y autorización consten por escrito. En un informe forense, la recuperación de una contraseña se documenta como hallazgo; nunca se usa para acceder a sistemas ajenos. Defender o el antivirus pueden marcar `pwdump8`: se descarga solo de la fuente del fabricante y se registra la advertencia.

**NTLM** es un protocolo de autenticación por desafío-respuesta: el servidor envía un reto y el cliente responde con un valor derivado del hash de la contraseña. Por eso el hash no es la contraseña en claro, pero puede reutilizarse en ataques de paso (pass-the-hash); la debilidad del esquema está en que no protege la reutilización del hash. Recuperar la contraseña en claro exige cracking o una fuente que la exponga.

## Extracción de texto y filtrado

Las utilidades GNU/Linux como `strings` extraen cadenas legibles ASCII o Unicode de volcados de memoria y binarios; `strings` también está disponible en Windows como utilidad de consola y en FTK Imager se puede abrir un `.dmp` como carpeta y ver el contenido en hexadecimal o texto. Combinadas con `grep` localizan URLs, IP, nombres de usuario o patrones de texto. Su salida es bruta: hay que filtrarla y contrastarla con otros artefactos antes de afirmar nada.

Cuando el texto buscado está en memoria de un proceso, `memdump` de Volatility extrae su volcado a `.dmp`; después se busca con `Ctrl+F` probando codificación Unicode, porque el texto no siempre es ASCII. La mensajería cifrada de extremo a extremo (WhatsApp, Telegram) limita lo que se obtiene de la memoria local; el análisis de dispositivos móviles exige autorización y método propios.

## Cómo elegir y documentar

1. **Fija el objetivo.** Si es preservar, usa adquisición y hashes; si es reconstruir actividad, empieza por `$MFT`, registro y eventos; si es memoria, captura antes del disco.
2. **Trabaja siempre sobre la copia** y verifica hashes al inicio y al final.
3. **Anota la consulta exacta** —herramienta, versión, comando o vista— junto con la captura o salida.
4. **Contrasta.** Una utilidad propietaria puede leer un artefacto de forma distinta que otra; si discrepan, documenta la discrepancia y prevalece la fuente original cuando sea posible.
5. **Registra lo que no se pudo leer.** Un formato dañado o una versión no soportada es una limitación del análisis, no un resultado negativo.

La estación forense es un entorno aislado y la evidencia se trabaja siempre sobre copia verificada. FTK Imager adquiere y monta; Autopsy analiza el disco; WRR y EZ Tools leen el registro y los artefactos de Windows; OSForensics integra la actividad del usuario; Volatility analiza memoria; pwdump8 y Hashcat/John auditan credenciales; `strings` y `grep` extraen texto de volcados. Toda herramienta se aplica con autorización y se documenta la consulta concreta y su versión.

## Fuentes

- Documentación oficial de Exterro FTK Imager, Autopsy, Volatility 3, MiTeC WRR, Eric Zimmerman Tools, Passmark OSForensics, Hashcat y John the Ripper.
- NIST. *SP 800-86, Guide to Integrating Forensic Techniques into Incident Response*.
