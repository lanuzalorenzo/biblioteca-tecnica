# Validación de entradas e inyección

Una web es como una oficina con la ventanilla abierta: no entra solo el formulario previsto, también cabeceras, cookies, ficheros y textos que nadie escribió para el sistema. La inyección surge cuando la oficina lee la nota de un desconocido como si fuera una orden interna. El objetivo de este apunte es que el dato siga siendo dato en cada mostrador.

## Toda entrada es un dato no confiable

La frontera de confianza está más cerca de lo que se supone. La cruzan los campos del formulario, pero también los parámetros de la URL, las cabeceras —`User-Agent` y `Referer` incluidas, falsificables por cualquier cliente—, las cookies, los cuerpos JSON, los nombres y el contenido de los ficheros y las respuestas de otros servicios. Incluso cruza lo ya guardado: la nota que un cliente dejó el mes pasado sigue siendo dato no confiable cuando el panel la muestra hoy.

Todo lo que el navegador hace antes de enviar —recortar la longitud, aplicar un patrón, desactivar un botón— corre en una máquina que domina el usuario, capaz de saltárselo o de enviar la petición sin abrir la página. La validación en el cliente es, por tanto, una ayuda de usabilidad y jamás un control de seguridad. ASVS 5.0.0 lo exige en `v5.0.0-2.2.2`: la validación se impone en una capa de servicio de confianza.

El daño no viene del dato, sino del intérprete que lo recibe. Todo intérprete separa en el texto las órdenes de los datos; la inyección aparece cuando se concatenan datos no confiables y el intérprete toma una parte del dato por orden. El nombre cambia con el intérprete; la causa no.

## Tres defensas que se complementan

| Defensa | Qué hace | Dónde se aplica |
|---|---|---|
| Validar la entrada | Acepta solo valores con la forma esperada y rechaza el resto | En el servidor, al recibir el dato |
| Separar dato y orden | Pasa el valor por un canal que el intérprete no analiza como orden | Al construir la consulta, la orden o la ruta |
| Codificar la salida | Convierte el dato en texto inocuo para su destino | Al generar HTML, atributos, URL o JavaScript |

Ninguna es suficiente por separado. Validar reduce la superficie, pero hay datos legítimos con caracteres delicados: el apellido D'Alòs lleva apóstrofo y una lista negra lo rechazaría. Separar elimina la causa en cada intérprete, aunque solo donde se aplica. Codificar protege el último tramo, cuando el dato ya está dentro y vuelve a salir.

## Validar: lista blanca, forma canónica y servidor

Una lista negra falla por ambos lados: rechaza datos válidos y deja pasar lo imprevisto. Los caracteres prohibidos para una matrícula no incluyen los símbolos de `../../etc` ni de `1234 OR 1=1`, y ninguna de esas cadenas es una matrícula. La lista blanca cambia el planteamiento: el valor debe demostrar que es lo que se espera.

Un ejemplo con matrícula española —cuatro dígitos y tres consonantes, sin vocales, Ñ ni Q— y una cantidad de recambios de 1 a 20 deja ver los detalles que estropean validaciones reales:

- `re.fullmatch`, no `re.match`: `match` solo comprueba el inicio, y un patrón terminado en `$` admite un salto de línea final; `fullmatch` exige que coincida la cadena entera.
- `[0-9]`, no `\d`: en Python `\d` acepta dígitos de otros alfabetos, e `int()` tolera espacios, guiones bajos y dígitos árabes.
- Hay dos capas: la sintaxis, que es la forma, y la semántica, que es el límite lógico (1 a 20).

El orden también importa: primero se normaliza y luego se valida. `unicodedata.normalize("NFKC", texto).strip().upper()` pasa variantes de ancho completo a ASCII y unifica mayúsculas; si se comprueba una forma y se usa otra, una cadena puede superar el filtro con un aspecto y actuar con otro. `v5.0.0-1.1.1` (L2) pide decodificar a la forma canónica una sola vez, antes de procesar, no después de validar.

`v5.0.0-2.2.1` (L1) pide validación positiva mediante valores, patrones y rangos, o comparación con una estructura esperada. En L1 puede limitarse a los datos que influyen en decisiones de negocio o seguridad; desde L2 alcanza a toda la entrada.

Lo que no cumple se rechaza con un error de cliente —400 o 422 en una API— y un mensaje que explique el formato sin revelar interioridades. Sanear, es decir, borrar lo que sobra y continuar, deja de ser lo escrito por el usuario y a veces genera una cadena nueva que sí resulta peligrosa. El saneamiento solo encaja con el HTML que se desea permitir, y entonces se delega en una biblioteca especializada (`v5.0.0-1.3.1`, L1), nunca en expresiones regulares caseras.

La validación corresponde al servidor, el único punto que controla el equipo. Los atributos HTML `pattern`, `maxlength` y `required` pueden repetirla para responder antes, pero la aplicación debe funcionar igual si nunca se ejecutan. También son entrada los límites de tamaño: admitir solo ficheros procesables sin degradar el servicio es `v5.0.0-5.2.1` (L1).

## Fuente, sumidero y frontera ausente

A05:2025 (Injection) reúne debilidades de aspecto diverso bajo una misma estructura. En 2021 ocupaba A03, así que conviene citar edición y número juntos.

- **Fuente:** el punto por donde entra el dato no confiable: un parámetro, un campo, una cabecera.
- **Sumidero:** la llamada que lo entrega a un intérprete, como `execute()`, `subprocess.run(..., shell=True)`, `open()` sobre una ruta o una asignación a `innerHTML`.
- **Frontera ausente:** lo que falta en medio para que el dato siga siendo dato.

Auditar una inyección es recorrer ese camino: localizar cada sumidero, averiguar de dónde procede lo que recibe y revisar qué hay en medio. Eso es lo que buscará el análisis estático que se añada al pipeline; hacerlo a mano ayuda a entender qué busca.

| Intérprete | Debilidad | Corrección de causa raíz | Requisito ASVS 5.0.0 |
|---|---|---|---|
| Motor SQL | CWE-89 | Consulta parametrizada; lista blanca para identificadores | `v5.0.0-1.2.4` (L1) |
| Intérprete de órdenes | CWE-78 | Lista de argumentos sin shell y lista blanca del nombre | `v5.0.0-1.2.5` (L1) |
| Sistema de ficheros | CWE-22 (A01:2025) | Resolver la ruta y comprobar que queda dentro de la carpeta | `v5.0.0-5.3.2` (L1) |
| Navegador | CWE-79 | Codificar según contexto; `textContent` | `v5.0.0-1.2.1` y `v5.0.0-3.2.2` (L1) |

El impacto depende del intérprete y sirve para priorizar: una inyección SQL puede leer o modificar datos no previstos y saltarse la autenticación; la de órdenes puede terminar en ejecución de código en el servidor; el XSS ejecuta código con los privilegios de otra persona dentro de la aplicación; el recorrido de rutas expone ficheros del servidor. Otros intérpretes —NoSQL, LDAP, XPath, plantillas— repiten el patrón y la misma corrección.

## Inyección SQL

En la aplicación ficticia de citas, el catálogo enseña los recambios con `publicado = 1` y la búsqueda por marca arma la consulta pegando el texto del usuario. Con `x' OR '1'='1`, el apóstrofo cierra el literal y lo que sigue se interpreta como sintaxis. Puesto que `AND` se evalúa antes que `OR`, la condición queda `(publicado = 1 AND marca = 'x') OR '1'='1'`, siempre cierta, y devuelve también los recambios sin publicar. Con esa demostración basta para medir el impacto; la explotación a fondo corresponde a [Hacking ético](../hacking-etico/README.md).

El mismo defecto tiene una cara diaria: si un cliente se apellida D'Alòs, el `INSERT` construido igual lanza un error de sintaxis. Un fallo funcional y una vulnerabilidad explotable son dos vistas del mismo defecto, y por eso la lista negra no arregla nada: suprime el síntoma a cambio de rechazar a una clienta legítima.

La corrección se aplica en el origen: la sentencia lleva marcadores (`?` en `sqlite3`) y los valores viajan aparte, en una tupla.

```python
# Versión corregida: el dato viaja separado y la columna sale de una lista blanca.
columnas = {"nombre": "nombre", "precio": "precio"}
sql = (
    "SELECT nombre, marca, precio FROM recambios "
    f"WHERE publicado = 1 AND marca = ? ORDER BY {columnas[columna]}"
)
return conn.execute(sql, (marca,)).fetchall()
```

Los marcadores sustituyen valores, nunca identificadores. Una columna o el sentido de la ordenación no se pasan como parámetro: se traducen con un diccionario propio, de modo que el usuario se mueva entre `nombre` y `precio` y lo insertado provenga del código. Cualquier otra vía es un error.

No valen como solución: escapar apóstrofos a mano, confiar en un ORM que luego admite consultas en bruto concatenadas, ni creer inmune un procedimiento almacenado que por dentro construye SQL dinámico. Los mensajes de error del motor tampoco deben llegar al usuario, porque revelan la estructura de la consulta.

La defensa en profundidad añade una barrera que no reemplaza a las anteriores: la cuenta de base de datos de la aplicación posee solo los permisos necesarios, de modo que una inyección escapada quede limitada por lo que esa cuenta puede hacer.

## Órdenes del sistema y rutas de ficheros

El shell es otro intérprete. Una función que cuenta líneas con `subprocess.run(f"wc -l {nombre}", shell=True)` entrega el nombre al intérprete de órdenes, donde el punto y coma separa, la barra vertical encadena y el dólar con paréntesis ejecuta. Un nombre como `citas.csv; touch ejecutado.txt` crea un fichero que nadie pidió: la prueba de que un dato se ejecutó como orden.

Se corrige en dos capas: pasar una lista de argumentos (`["wc", "-l", nombre]`), de forma que ningún carácter tenga significado especial, y validar el nombre con lista blanca —letras, dígitos, guion y guion bajo, con extensión `.csv`—. Es el equivalente de la consulta parametrizada para el sistema operativo.

Con las rutas, `open(os.path.join(carpeta, nombre))` y un nombre como `../otros/informe.txt` se sale de la carpeta prevista. Hay que resolver la ruta, comprobar que sigue dentro del directorio permitido y validar además el nombre (`v5.0.0-5.3.2`).

## Cross-site scripting

El navegador de quien usa la aplicación es el cuarto intérprete. Si una página incluye un texto escrito por otra persona, el navegador analiza el documento entero y ejecuta lo que parezca una etiqueta o un script. Según el camino del dato hay tres variantes: **reflejado**, que vuelve en la misma respuesta; **almacenado**, que se guarda y se sirve después a otras personas; y **basado en DOM**, en el que el JavaScript de la página lo lee y lo escribe de forma insegura sin pasar por el servidor.

El panel del taller inserta la nota del cliente dentro de una tarjeta HTML. Es XSS almacenado: lo escribe un cliente y lo lee el personal, con más privilegios. Se corrige codificando al escribir con `html.escape`, de modo que `<script>` llegue como `&lt;script&gt;` y se muestre como texto.

Tres precisiones evitan la mayoría de fallos:

- **El contexto manda.** Lo válido para el texto de un elemento no sirve para un atributo, un fragmento de JavaScript, una URL o una regla CSS. `v5.0.0-1.2.1` exige codificación según contexto, y `v5.0.0-1.2.2` y `v5.0.0-1.2.3` la llevan a URL —solo protocolos seguros; fuera `javascript:` y `data:`— y a JavaScript o JSON.
- **Se codifica al salir, no al guardar.** Un dato almacenado ya escapado llegará mal a un PDF o a una API y se escapará dos veces allí donde otra capa también codifique. `v5.0.0-1.1.2` pide codificar justo antes del intérprete de destino.
- **Mejor si lo hace la plataforma.** Los motores de plantillas como Jinja2 escapan por defecto; el peligro está en lo que desactiva esa protección: el filtro `|safe`, la clase `Markup` o cualquier marca de «texto ya seguro». Cada aparición es un punto obligado de revisión.

Si de verdad hay que aceptar HTML, no se escapa ni se filtra con expresiones regulares: se pasa por una biblioteca de saneamiento reconocida que conserve solo etiquetas y atributos permitidos (`v5.0.0-1.3.1`). Es el único caso en que el saneamiento reemplaza a la codificación.

En el cliente la diferencia es una palabra: `innerHTML` ordena al navegador interpretar el texto como HTML; `textContent` lo trata siempre como texto (`v5.0.0-3.2.2`). Un `<script>` insertado con `innerHTML` no se ejecuta porque el navegador lo ignora por diseño, pero eso no vuelve seguro el punto de entrada: existen otras formas de provocar ejecución, como una imagen con ruta inexistente y un manejador de error.

Como capas extra, `Content-Security-Policy` restringe desde dónde se carga y ejecuta código, y `HttpOnly` impide que el JavaScript de la página lea la cookie de sesión. Ninguna reemplaza la codificación de salida.

## Del requisito a la prueba

| Requisito ASVS 5.0.0 | Nivel | Qué exige | Cómo se verifica |
|---|---|---|---|
| 1.1.1 | L2 | Forma canónica una sola vez, antes de procesar | Prueba con espacios y minúsculas; revisión del orden normalizar, validar, usar |
| 1.2.1 | L1 | Codificar la salida HTML según contexto | Pruebas de pytest con nota hostil y nota normal |
| 1.2.4 | L1 | Consultas parametrizadas o protección equivalente | Tres pruebas: búsqueda normal, texto con forma de condición, apellido con apóstrofo |
| 1.2.5 | L1 | Proteger las llamadas al sistema operativo | Dos pruebas: fichero válido y nombre con orden extra |
| 2.2.1 | L1 | Validación positiva de valores, patrones y rangos | Pruebas de matrícula y cantidad |
| 3.2.2 | L1 | Mostrar como texto lo que es texto | Revisión del código y comprobación en navegador; en pytest queda omitida |
| 5.3.2 | L1 | Rutas con datos de confianza o nombres validados | Dos pruebas: informe válido y nombre con subida de directorio |

Casi todos son L1: son los controles más baratos y los que evitan más fallos. El método se elige antes de dar por cumplido un requisito: unos se prueban ejecutando código, otros leyendo el código —la ausencia de `eval()`, el orden de normalización—, otros leyendo documentación (`v5.0.0-2.1.1`) y otros observando el navegador. Un requisito acaba en cumple, no cumple o **no verificado**, y este último es el estado de una prueba omitida: omitir no es cumplir.

La prueba sigue `test_v5_0_0_<capítulo>_<sección>_<requisito>_<qué se comprueba>` y debe fallar con el código defectuoso y pasar con el corregido. También se prueba el caso legítimo: una corrección que bloquea a todos superaría la prueba del atacante y dejaría inservible la aplicación.

Cada hallazgo se anota en la misma ficha: qué se observó, la causa raíz con su CWE, el requisito incumplido, la corrección, la prueba que la demuestra y lo que impide que vuelva. Un hallazgo solo queda resuelto cuando se explica por qué ocurrió, se corrigió la causa, se demostró la corrección y se puso algo para que no reaparezca.

## Errores frecuentes

- Validar únicamente en el navegador: la imposición corresponde al servidor y la del cliente es una ayuda.
- Recurrir a listas negras: rechazan datos válidos y dejan pasar lo imprevisto.
- Validar sin normalizar antes: se comprueba una forma y se utiliza otra.
- Escapar a mano o «sanear» con expresiones regulares: se parametriza y, si se admite HTML, se usa una biblioteca de saneamiento.
- Concatenar identificadores «porque los parámetros no valen»: se traducen con una lista blanca propia.
- Dar por cumplido un requisito cuya prueba está omitida: sin evidencia queda no verificado.
- Probar solo el ataque: falta el caso legítimo que demuestra que la corrección no rompe el servicio.

## Glosario

| Término | Definición |
|---|---|
| Frontera de confianza | Línea que separa lo que controla el equipo de lo que puede haber fabricado quien envía la petición. |
| Intérprete | Componente que analiza un texto y distingue en él órdenes y datos. |
| Lista blanca | Se describe la forma de un valor legítimo y se rechaza todo lo que no la cumple. |
| Forma canónica | Representación única de un dato sobre la que se valida y se trabaja. |
| Consulta parametrizada | Sentencia con marcadores en la que los valores viajan por un canal aparte. |
| Codificación de salida | Conversión de un dato en texto inocuo para el contexto donde se escribe. |
| XSS | Ejecución de código ajeno en el navegador de la víctima. |

## Fuentes

- OWASP, *ASVS 5.0.0*, 30 de mayo de 2025.
- OWASP, *Top 10:2025*, categoría A05 Injection; *Top 10:2021*, A03.
- OWASP, *Cheat Sheets*: Input Validation, SQL Injection Prevention, OS Command Injection Defense y Cross Site Scripting Prevention.
- MITRE, CWE-22, CWE-78, CWE-79 y CWE-89.
- Python Software Foundation, documentación de `re`, `unicodedata`, `sqlite3`, `subprocess` y `html`.
