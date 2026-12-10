# Fuentes abiertas y listas de riesgos

Consultar el parte de siniestros de una aseguradora no permite saber qué golpe recibirá mi coche, pero sí qué curvas conviene tomar con cuidado. Con los catálogos de fallos pasa algo parecido: no adivinan mi incidente, aunque orientan sobre dónde mirar primero. Este apunte trata del vocabulario, de las fuentes abiertas y del paso de una lista general a un plan de corrección.

## De la amenaza al riesgo

Los cinco términos se usan como sinónimos, pero no lo son. Una consulta SQL mal construida permite seguir la cadena completa: hay quien quiere los datos de otros clientes (amenaza), entra por el buscador (vector), el código mezcla el texto recibido con la orden (debilidad, CWE-89), el defecto llega a la versión publicada (vulnerabilidad, con CVE si estuviera catalogado) y el daño esperado depende de la información guardada y de la facilidad para repetirlo (riesgo).

De ahí salen dos ideas. Una debilidad es una clase y una vulnerabilidad un ejemplar: CWE-89 cubre miles de casos. Y CVSS mide el ejemplar, no el riesgo: una biblioteca vulnerable que nunca se ejecuta puede importar menos que un fallo moderado en el acceso.

Las listas existen porque sería imposible que cada equipo descubriera todos los errores por su cuenta. Recogen lo aprendido en incidentes y pruebas, y ofrecen un lenguaje común: «A05, inyección, CWE-89» lo entienden desarrollo, operación y auditoría. Además permiten priorizar cuando los recursos no alcanzan, una decisión que se puede defender y explicar.

## Qué fuente abrir ante cada duda

Ninguna fuente basta sola; se combinan. La tabla resume qué pregunta atiende cada una.

| Fuente | Pregunta que responde | Uso |
|---|---|---|
| OWASP Top 10 web (2025) | ¿Cuáles son los riesgos web más habituales? | Vocabulario común y priorización; no es lista de comprobación |
| OWASP Mobile Top 10 (2024) | ¿Y en aplicaciones móviles? | Riesgos propios del dispositivo |
| OWASP ASVS 5.0.0 | ¿Qué requisito concreto exijo y con qué profundidad? | Requisitos verificables por nivel |
| OWASP WSTG | ¿Cómo pruebo esto en una web? | Guía de pruebas |
| OWASP MASVS y MASTG | ¿Qué debe cumplir una app móvil y cómo se comprueba? | Grupos de control y sus pruebas |
| OWASP Cheat Sheets | ¿Cómo se programa bien esta defensa? | Fuente de la corrección concreta |
| CWE y CWE Top 25 | ¿Cómo se llama este tipo de error? | Nombre estable de la causa raíz |
| CVE y NVD | ¿Está publicado este fallo en este producto? | Base del análisis de dependencias |
| CVSS | ¿Qué gravedad técnica tiene? | Ordena avisos; no sustituye al contexto |
| OWASP SAMM | ¿Qué madurez tiene el proceso del equipo? | Modelo de mejora organizativa |
| NIST SSDF (SP 800-218) | ¿Qué prácticas exige un ciclo de desarrollo seguro? | Marco de proceso |
| CIS Benchmarks | ¿Cómo configuro seguro este servidor? | Bastionado de la plataforma |

El encadenamiento sigue el ciclo de vida: el Top 10 conciencia, el ASVS exige, la WSTG o la MASTG prueban, las Cheat Sheets corrigen, CWE nombra, CVE y NVD informan, CVSS puntúa y SAMM y SSDF organizan.

Tres cautelas. El Top 10 no es un estándar verificable: «cumplir el Top 10» no existe y para medir se recurre al ASVS. Toda cita debe llevar edición, porque la numeración cambia: el manual de 2021 no coincide en números ni nombres con el de 2025. Y ninguna lista sustituye el criterio sobre la aplicación concreta, con sus datos, usuarios y exposición.

## OWASP Top 10 web, edición 2025

Cada categoría contiene varias debilidades CWE, no un fallo aislado. La lista se arma con datos de pruebas, registros y encuestas, y cambia entre ediciones; por eso el código se cita siempre con su edición.

| Código | Categoría | CWE representativos | Causa raíz y corrección |
|---|---|---|---|
| A01 | Control de acceso defectuoso | CWE-200, CWE-352, CWE-918 | La autorización no forma parte de la consulta; se corrige denegando por defecto y comprobando la propiedad del registro |
| A02 | Configuración de seguridad incorrecta | CWE-16, CWE-611 | La configuración segura no es la de fábrica; se corrige con bastionado repetible y verificación automática |
| A03 | Fallos en la cadena de suministro | CWE-1104, CWE-1395 | Se confía en código ajeno sin inventariarlo; se corrige con inventario de componentes, vigilancia y origen de confianza |
| A04 | Fallos criptográficos | CWE-327, CWE-319, CWE-916 | Algoritmos débiles, claves en el código o aleatoriedad no criptográfica; se corrige con TLS moderno y resúmenes con sal y coste |
| A05 | Inyección | CWE-79, CWE-89, CWE-78 | Datos y órdenes en la misma cadena; se corrige separándolos con consultas parametrizadas |
| A06 | Diseño inseguro | CWE-269, CWE-434, CWE-501 | El control que falta nunca se diseñó; se corrige modelando amenazas y con patrones contrastados |
| A07 | Fallos de autenticación | CWE-287, CWE-384, CWE-798 | Credenciales débiles, sin segundo factor y sesiones mal gestionadas; se corrige con límite de intentos, mensajes neutros y sesión nueva |
| A08 | Fallos de integridad del software o los datos | CWE-502, CWE-829 | Se supone que lo que llega es auténtico; se corrige verificando firmas, revisando cambios y no deserializando datos del cliente |
| A09 | Fallos de registro y alertas | CWE-117, CWE-532, CWE-778 | No se registran eventos de seguridad o se registran datos sensibles; se corrige definiendo qué se registra y qué se alerta |
| A10 | Gestión incorrecta de condiciones excepcionales | CWE-209, CWE-476, CWE-636 | El software falla abierto o expone detalles internos; se corrige capturando el error, denegando y anotando |

Frente a 2021 se mueven puestos y algún nombre: configuración incorrecta asciende a A02, criptografía baja a A04, inyección a A05 y diseño inseguro a A06; control de acceso sigue primero y absorbe SSRF, de modo que la antigua A10 desaparece y entra en su lugar la gestión incorrecta de condiciones excepcionales; componentes vulnerables pasa a llamarse cadena de suministro y sube de A06 a A03. Quien use material anterior debe verificar la edición antes de citar.

## Tres casos: del hallazgo a la prueba

El ciclo de trabajo tiene cuatro estaciones: hallazgo, causa raíz con su CWE, corrección y verificación. Los tres casos usan una aplicación ficticia de citas de taller con base de datos en memoria; son fragmentos, no el sistema completo.

**Registro ajeno (CWE-639, A01).** Un usuario autenticado pide la cita 1, que es de otra persona, y la recibe. La función busca por identificador sin preguntar a quién pertenece. La corrección añade el propietario a la consulta, de forma que una cita ajena y una inexistente produzcan la misma respuesta. Se comprueba con tres pruebas —el dueño la ve, el otro no y una cita inexistente se comporta igual—, y con el código viejo falla la segunda. La prueba es necesaria porque el error pasa inadvertido con un único usuario.

**Inyección SQL (CWE-89, A05).** El buscador por matrícula coloca el texto recibido dentro de la orden. Una entrada manipulada devuelve citas de tres clientes y una comilla provoca un error de sintaxis: el mismo defecto produce un fallo de seguridad y otro funcional. La corrección parametriza la consulta para que el dato no se lea como orden. La prueba cubre el uso normal y las dos entradas problemáticas. Validar el formato de la matrícula suma una capa, pero no reemplaza la parametrización, que ataca la causa.

**Fallar abierto (CWE-636, A10).** Si el servicio de permisos no contesta, la aplicación deja entrar a cualquiera para no caerse. La corrección deniega por defecto y registra el suceso, lo que conecta esta categoría con A09. La prueba simula la caída y exige «denegado».

En los tres casos el fallo nace de una decisión de diseño, la corrección ocupa pocas líneas y la protección duradera es la prueba: un hallazgo no se cierra hasta que existe una prueba que falla con el código malo, pasa con el bueno y se ejecuta sola en cada cambio.

## OWASP Mobile Top 10, edición 2024

En el móvil, el código, los datos locales y las comunicaciones residen en un dispositivo que controla el usuario, capaz de descompilar el binario, leer sus ficheros, interceptar el tráfico y ejecutarlo en un entorno alterado. OWASP mantiene por eso una lista propia, con la edición de 2024 como referencia, que sustituye a la de 2016: el material anterior a 2023 usa otra numeración.

| Código | Categoría | De qué trata | Corrección habitual |
|---|---|---|---|
| M1 | Uso indebido de credenciales | Credenciales en el código, guardadas o transmitidas sin protección | Almacén seguro del sistema y TLS; nada de claves en el binario |
| M2 | Cadena de suministro insuficiente | SDK y bibliotecas de terceros, compilación y firma | Inventariar dependencias y verificar origen y firma |
| M3 | Autenticación y autorización inseguras | Identificación del usuario y control de lo que puede hacer | Autorizar en el servidor con sesión corta y revocable |
| M4 | Validación de entrada y salida insuficiente | Datos externos o locales sin validar y salidas sin tratar | Validar en el servidor y tratar la salida |
| M5 | Comunicación insegura | Tráfico sin cifrar o validación de certificados deficiente | TLS con validación de certificados, sin excepciones |
| M6 | Controles de privacidad inadecuados | Datos personales recogidos, usados o expuestos sin necesidad | Recoger solo lo necesario y declararlo |
| M7 | Protecciones del binario insuficientes | Binario fácil de analizar, modificar o redistribuir | Ofuscar y comprobar la manipulación; la ofuscación no es cifrado |
| M8 | Configuración de seguridad incorrecta | Componentes exportados, depuración activa, permisos excesivos | Revisar exportaciones, depuración y permisos pedidos |
| M9 | Almacenamiento inseguro de datos | Datos sensibles guardados en el dispositivo sin protección | Almacenamiento cifrado del sistema, sin secretos en claro |
| M10 | Criptografía insuficiente | Algoritmos, claves o modos de uso inadecuados | Usar los algoritmos y la gestión de claves de la plataforma |

Muchas categorías coinciden en el fondo con las web y se corrigen igual; lo que cambia es el lugar del fallo. Otras son específicas del móvil: almacenamiento local, protección del binario y privacidad en el dispositivo. La API del servidor se ataca como cualquier web, y lo que comprueba el cliente se puede saltar. Los papeles se repiten: el Top 10 informa, el MASVS exige y la MASTG enseña a probar.

## Del catálogo al riesgo propio

Un catálogo indica qué suele fallar, no qué arreglar primero. El método avanza en dos tiempos. Primero se describe la aplicación con ocho preguntas: qué datos trata, quién puede alcanzarla, qué roles maneja, cómo identifica y conserva la sesión, si es web, móvil o ambas, qué acepta del exterior, de qué depende y qué pasaría si falla o se filtra. Cada respuesta enciende unas categorías y apaga otras: roles y datos por usuario llevan a A01 y A06; una base relacional con formularios, a A05; un acceso desde internet, a A07 y A09; muchas dependencias, a A03 y A08; configuración manual, a A02; servicios internos que pueden caer, a A10; una app que guarda datos, a M1, M7 y M9.

Segundo, se estima y se ordena. El riesgo se expresa como probabilidad por impacto. La metodología de OWASP descompone la probabilidad en factores del atacante y de la vulnerabilidad, y el impacto en técnico y de negocio, puntúa cada factor y cruza los resultados. Para una primera valoración basta una adaptación de tres niveles por eje y cuatro de gravedad; es una tabla de trabajo, no la oficial.

| Probabilidad \ Impacto | Bajo | Medio | Alto |
|---|---|---|---|
| Alta | Media | Alta | Crítica |
| Media | Baja | Media | Alta |
| Baja | Baja | Baja | Media |

Cuando el negocio se conoce, el impacto de negocio pesa más que el técnico: importa lo que cuesta un incidente, no lo vistoso del fallo. CVSS sigue sirviendo para ordenar avisos, se cita con su versión y se calcula sin conocer la aplicación.

Cada riesgo recibe luego una decisión argumentada: mitigar, evitar, transferir o aceptar de forma consciente y documentada. Aceptar no es ignorar: exige la firma de alguien con autoridad y una revisión posterior.

## Registro de riesgos de una aplicación de ejemplo

Al aplicar el método a la aplicación de citas aparecen nueve riesgos. La tabla recoge la valoración y la decisión; cada fila termina en la pregunta de qué prueba demostrará que el riesgo está cubierto.

| N.º | Riesgo | Probabilidad | Impacto | Gravedad | Decisión |
|---|---|---|---|---|---|
| R1 | Un cliente ve citas ajenas cambiando el identificador (A01 · CWE-639) | Alta | Medio | Alta | Mitigar y probar por usuario |
| R2 | Inyección SQL en el buscador (A05 · CWE-89) | Media | Alto | Alta | Mitigar y probar con entradas manipuladas |
| R3 | Contraseñas con un resumen rápido (A04 · CWE-916) | Media | Alto | Alta | Mitigar con sal y coste adaptable |
| R4 | Intentos de acceso ilimitados (A07 · CWE-307) | Alta | Medio | Alta | Mitigar con límite y aviso |
| R5 | Biblioteca con vulnerabilidad conocida (A03 · CWE-1395) | Media | Medio | Media | Mitigar actualizando y analizando dependencias |
| R6 | Depuración activa en producción (A02 · CWE-16) | Media | Medio | Media | Mitigar con configuración por entorno |
| R7 | Si falla el servicio de permisos, se concede el acceso (A10 · CWE-636) | Baja | Alto | Media | Mitigar fallando cerrado |
| R8 | La app móvil guarda el token sin proteger (M9 · CWE-312) | Media | Medio | Media | Mitigar con almacenamiento protegido |
| R9 | No se registran los accesos fallidos (A09 · CWE-778) | Media | Bajo | Baja | Aceptar hasta que exista registro de accesos fallidos; revisar entonces |

El orden de corrección va de R1 a R4, luego R5 a R8 y al final R9; dentro del mismo nivel se empieza por lo más expuesto y lo más barato. R7 sube a media por el impacto aunque sea improbable, y R9 se acepta de momento: arreglar R4 limita los intentos, pero no los registra ni avisa.

## Errores frecuentes

- Usar el Top 10 como lista de comprobación o como estándar: para exigir y medir está el ASVS.
- Citar sin edición: A03 no significa lo mismo en 2021 y en 2025.
- Tomar CWE por CVE, o CVSS por riesgo.
- Suponer que cada categoría equivale a un solo fallo: agrupa CWE con causas y correcciones distintas.
- Arreglar el síntoma —quitar comillas a mano, esconder un enlace— y no la causa.
- Delegar la seguridad en el cliente: lo que comprueba el navegador o la app se puede saltar llamando a la API.
- Cerrar un hallazgo sin una prueba que falle antes y pase después.
- Ordenar por el número de la lista: A01 no siempre es lo primero que hay que arreglar.

## Glosario

| Término | Definición |
|---|---|
| Amenaza | Quién o qué puede causar daño, aunque la aplicación no tenga ningún fallo. |
| Vector | Camino concreto por el que la amenaza alcanza la aplicación. |
| CWE | Clase de error de código, diseño o configuración con un número estable. |
| CVE | Caso concreto de una debilidad en un producto y una versión. |
| CVSS | Puntuación de gravedad técnica calculada sin conocer la aplicación. |
| ASVS | Catálogo de requisitos de verificación por niveles. |
| Registro de riesgos | Tabla propia de la aplicación con cada riesgo, su valoración y la decisión. |

## Fuentes

- OWASP, *Top 10:2025* y *Mobile Top 10:2024*, páginas oficiales de cada edición.
- OWASP, *ASVS 5.0.0*, *WSTG*, *MASVS*, *MASTG* y *Cheat Sheet Series*.
- OWASP, *Risk Rating Methodology*.
- MITRE, *CWE* y *CWE Top 25*; *CVE*.
- NIST, *National Vulnerability Database* y *SP 800-218* (SSDF).
- FIRST, *CVSS*; CIS, *Benchmarks*.
