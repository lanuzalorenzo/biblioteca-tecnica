# Niveles de verificación de OWASP ASVS

Enseñar un sello de la ITV sin el informe no dice nada: nadie sabe qué se comprobó ni con qué rigor. Algo parecido ocurre al afirmar que una aplicación «está revisada». OWASP ASVS pone orden en el terreno web: enumera los resultados exigibles y los reparte en tres niveles, de modo que «verificado en L2» signifique lo mismo para cualquier equipo.

## Qué es y qué no es

ASVS no enseña a atacar ni funciona como lista de comprobación de un pentest. Es un catálogo de resultados de seguridad que se pueden exigir y demostrar. Tampoco certifica: OWASP no acredita aplicaciones ni verificadores. No es una guía de pruebas —eso es el WSTG— y no reemplaza al Top 10, que sigue explicando mejor qué falla con más frecuencia.

La iniciativa nació en 2008 y su versión de referencia es la 5.0.0, del 30 de mayo de 2025. Para el móvil existe el MASVS. La 5.0 introdujo cuatro novedades que invalidan buena parte del material anterior:

- Cada requisito nombra el fallo que se quiere evitar, no una técnica concreta.
- Algunos capítulos empiezan con una sección dedicada a la documentación (6.1, 7.1, 8.1).
- Los niveles se redefinieron para que más equipos pudieran adoptarlos.
- Ronda los 350 requisitos en 17 capítulos y ya no asocia un CWE a cada uno: esa relación la establece quien aplica el estándar.

## Del Top 10 al estándar

El Top 10 contesta qué familias de fallos abundan; el ASVS, qué debe cumplir una aplicación y cómo demostrarlo. La tabla siguiente propone un puente de trabajo, no una equivalencia oficial, para saber en qué capítulos mirar:

| Top 10:2025 | Capítulos del ASVS 5.0.0 |
|---|---|
| A01 Control de acceso defectuoso | V8 Autorización |
| A02 Configuración de seguridad incorrecta | V13 Configuración |
| A03 Fallos en la cadena de suministro | V15 Codificación segura y arquitectura |
| A04 Fallos criptográficos | V11 Criptografía, V12 Comunicación segura, V14 Protección de datos |
| A05 Inyección | V1 Codificación y saneamiento, V2 Validación y lógica de negocio |
| A06 Diseño inseguro | V2, V15 y las secciones de documentación |
| A07 Fallos de autenticación | V6 Autenticación, V7 Sesiones, V9 Tokens, V10 OAuth |
| A08 Fallos de integridad de datos | V1 (deserialización), V15 |
| A09 Fallos de registro y alertas | V16 Registro y gestión de errores |
| A10 Condiciones excepcionales | V16 (gestión de errores) |

Una categoría del Top 10 no se agota en un requisito: se reparte por varios capítulos y el nivel decide cuántos se exigen.

## Estructura: capítulos, secciones y requisitos

El estándar se ordena en capítulos (V1 a V17), secciones dentro de ellos y requisitos dentro de cada sección. El identificador se lee como `<capítulo>.<sección>.<requisito>`.

| Capítulo | Nombre oficial | Ámbito |
|---|---|---|
| V1 | Encoding and Sanitization | Inyección, codificación de salida, deserialización |
| V2 | Validation and Business Logic | Validación de entradas, lógica de negocio, automatismos |
| V3 | Web Frontend Security | Cookies, cabeceras, CSP |
| V4 | API and Web Service | Seguridad de API y servicios |
| V5 | File Handling | Subida y tratamiento de ficheros |
| V6 | Authentication | Contraseñas, factores, fuerza bruta |
| V7 | Session Management | Creación, duración y cierre de sesión |
| V8 | Authorization | Acceso por función y por dato |
| V9 | Self-contained Tokens | Tokens con su propia información, como JWT |
| V10 | OAuth and OIDC | Delegación de acceso e identidad |
| V11 | Cryptography | Algoritmos, claves, almacenamiento de contraseñas |
| V12 | Secure Communication | TLS y comunicaciones entre componentes |
| V13 | Configuration | Configuración segura, secretos, depuración |
| V14 | Data Protection | Datos sensibles, dónde viajan y cuánto se guardan |
| V15 | Secure Coding and Architecture | Componentes, arquitectura, exposición mínima |
| V16 | Security Logging and Error Handling | Registro, errores, fallo seguro |
| V17 | WebRTC | Comunicación en tiempo real |

Un requisito consta de identificador, una frase que empieza por «Verify that…» y el nivel mínimo. `v5.0.0-8.2.2`, de la sección 8.2 («General Authorization Design»), es L1 y obliga a restringir el acceso a datos concretos a quien tenga permiso explícito; con ello se mitigan IDOR y BOLA.

## Los tres niveles

Se acumulan: L2 supone haber cumplido L1, y L3 exige los dos anteriores.

| Nivel | Qué representa | Requisitos |
|---|---|---|
| L1 | Paso inicial, primera capa de defensa | Unos 70: ataques comunes sin precondiciones |
| L2 | Prácticas de seguridad habituales | Unos 183 más: ataques menos frecuentes y protecciones más elaboradas |
| L3 | Alta garantía, defensa en profundidad | Unos 92 más: controles difíciles de implantar |

El CSV oficial de la 5.0.0 suma 345 requisitos: 70 de L1, 183 de L2 y 92 de L3; llegar a L2 supone 253. La versión 5.0 hizo el L1 más asequible, amplió el L3 y dejó de definirlo para caja negra: ahora se comprueba con el código y la documentación a la vista.

Que un requisito sea L2 no siempre coincide con la intuición de «básico»: derivar contraseñas con coste (11.4.2) y apagar la depuración (13.4.2) figuran en L2, igual que buena parte de V16.

## De los riesgos al nivel

El ASVS no impone una fórmula. Quien asume la responsabilidad de la aplicación decide y lo justifica por escrito.

1. **Cinco factores**, cada uno en bajo, medio o alto: sensibilidad de los datos, exposición, impacto de un fallo, atractivo para un atacante y obligaciones externas.
2. **Prevalece la gravedad máxima** anotada en el registro de riesgos.
3. **Nivel general y por componente:** es válido fijar L2 para el conjunto y L3 para el módulo que custodia claves.
4. **La decisión queda documentada** con aplicación y versión, estándar, nivel, riesgos que la justifican, alcance, responsable y fecha de revisión.

| Riesgo máximo | Nivel orientativo |
|---|---|
| Solo baja, datos internos sin internet | L1 |
| Media sin datos personales | L1; L2 si es visible desde internet |
| Alta, con datos personales, roles o exposición | L2 |
| Crítica: claves de otros, dinero, impacto físico | L3 en los componentes afectados, sobre L2 en el resto |

La tabla orienta, no obliga: un factor extremo puede elevar el nivel y una obligación externa puede imponer un suelo. Los errores más comunes son elegir por tamaño de empresa o pedir L3 «por si acaso».

## De nivel a requisitos: la matriz

Para pasar del nivel a los requisitos se dan cuatro pasos: tomar la lista del nivel, retirar lo que no se aplique con una razón propia de la aplicación, decidir cómo se verifica cada requisito y armar la matriz.

La matriz dedica una fila a cada requisito aplicable e incluye identificador y versión, nivel, el requisito explicado con palabras propias, el riesgo cubierto, método, evidencia, estado (cumple, no cumple, pendiente) y responsable. Los descartados se listan aparte con su motivo. El registro de riesgos impone el orden: primero los L1 que atajan riesgos altos, luego el resto de L1 y al final los L2.

Descartar un requisito exige una característica de la aplicación («aquí no se suben ficheros»). La falta de tiempo no sirve como motivo: un requisito sin hacer está incumplido, no «no aplica».

## Cómo se verifica

La documentación se lee; los patrones de código se revisan y se cubren con pruebas; las reglas de acceso se prueban por rol y por dato; la configuración desplegada se comprueba de forma automática; las dependencias pasan por el análisis del pipeline; y los eventos de registro se provocan para encontrarlos.

| Tipo de requisito | Cómo se verifica |
|---|---|
| Documentación de seguridad | Lectura del documento (8.1.1, 6.1.1) |
| Patrón de código | Revisión y prueba con entradas problemáticas (1.2.4) |
| Regla de acceso | Prueba por rol y por dato; los analizadores no entienden el negocio (8.2.1, 8.2.2) |
| Comportamiento ante fallos | Prueba que simula el fallo del recurso externo (16.5.2, 16.5.3) |
| Configuración | Comprobación automática de lo desplegado (13.4.2, 12.1.1) |
| Componentes y dependencias | Análisis en el pipeline (15.2.1) |
| Registro de eventos | Se provoca el evento y se busca la entrada (16.3.1) |

Sin evidencia no se puede decir «pasa»: lo que no se comprobó queda pendiente y, a la hora de cerrar, pendiente equivale a fallar. «No aplica» se sostiene con una característica de la aplicación, nunca con la falta de tiempo.

## Del requisito a la prueba

Cuando el requisito se puede probar, la evidencia es una prueba de pytest que fracasa con el código defectuoso y triunfa con el corregido. El nombre incorpora requisito y versión: `test_v5_0_0_8_2_2_otro_usuario_no_ve_la_cita_ajena`. El informe de pytest se convierte así en una matriz que permite saltar del requisito a la prueba y volver.

Los requisitos que no se prueban con código se marcan como omitidos y se explica por qué, por ejemplo `@pytest.mark.skip(reason="8.1.1 se verifica leyendo la documentación")`. En el informe figuran como SKIPPED: no cuentan como cumplidos ni como fallos, y la matriz los deja pendientes. Que «seis pasen y tres se omitan» no demuestra que la aplicación esté sana.

Si estas pruebas corren en cada cambio, un requisito que se rompe reaparece como FAILED y el cambio no se acepta: eso es verificación continua.

## Caso: una aplicación de citas

La aplicación de citas de los riesgos anteriores, que guarda datos personales de clientes de varios talleres, se verifica en L2: acumula cuatro riesgos altos, datos personales y exposición a internet, pero ningún riesgo crítico ni claves de otros sistemas. Quedan fuera V9 (la sesión usa identificadores opacos), V10 (no hay OAuth) y V17 (no hay WebRTC); el riesgo del almacenamiento móvil corresponde al MASVS, no al ASVS.

| Requisito | Nivel | Qué exige | Riesgo | Estado |
|---|---|---|---|---|
| 8.1.1 | L1 | Documento con las reglas de quién ve qué | R1 | Pendiente |
| 8.2.2 | L1 | Cada cita solo para su propietario | R1 | Cumple con la prueba del caso anterior |
| 1.2.4 | L1 | Consultas parametrizadas | R2 | Cumple con la prueba del caso anterior |
| 11.4.2 | L2 | Contraseñas con derivación costosa | R3 | Pendiente |
| 16.5.3 | L2 | Falla de forma controlada ante una excepción | R7 | Pendiente |
| 15.3.1 | L1 | La API devuelve solo los campos necesarios | R1 | Pendiente |

## Errores frecuentes

- Citar «8.2.2» sin versión: el identificador completo es `v5.0.0-8.2.2`.
- Hablar de «cumplir el ASVS» o de certificación: lo que se verifica es una aplicación, una versión, un nivel y un alcance.
- Escoger el nivel por tamaño de empresa o por costumbre.
- Contar un SKIPPED como PASSED o marcar «cumple» sin evidencia.
- Probar solo el caso malo: una corrección que bloquea a todos supera esa prueba y deja inservible la aplicación.
- Hacer la matriz una sola vez: se mantiene al día con cada cambio y el nivel se revisa cuando cambian datos, exposición o funciones.

## Glosario

| Término | Definición |
|---|---|
| ASVS | Catálogo de requisitos de seguridad verificables para aplicaciones web y servicios. |
| Nivel de verificación | Tramo de exigencia L1, L2 o L3; es acumulativo. |
| Requisito | Frase numerada y comprobable que describe un resultado de seguridad. |
| Alcance | Capítulos y secciones que se descartan porque la aplicación no usa esa tecnología. |
| Evidencia | Configuración, prueba, captura o documento que sostiene el veredicto. |
| Veredicto | Resultado de verificar un requisito: pasa, falla o no aplica. |
| Matriz de verificación | Tabla con una fila por requisito aplicable, su riesgo, método, evidencia y estado. |

## Fuentes

- OWASP, *Application Security Verification Standard 5.0.0*, 30 de mayo de 2025.
- OWASP, *Web Security Testing Guide* para comprobar cada requisito.
- OWASP, *Top 10:2025* para los fallos más frecuentes.
- OWASP, *MASVS* para la parte móvil.
