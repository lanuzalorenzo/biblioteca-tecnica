# Contraseñas y ataques automatizados

Una caja fuerte no se protege igual escondiendo la llave debajo del felpudo que con una cerradura que tarda una hora en abrirse y avisa de cada intento. Con las contraseñas ocurre lo mismo: importa cómo se guardan y cuánto cuesta probar una tras otra. Casi nunca se pierden porque alguien las adivine dentro de la aplicación, sino porque estaban mal guardadas, porque el formulario de acceso admitía intentos sin fin o porque el enlace de recuperación se podía calcular. Esta nota trata las dos caras del problema: cómo almacenar claves para que una filtración no entregue todas las cuentas y cómo frenar a los programas que prueban claves o abusan de los formularios.

La parte ofensiva, con sus herramientas de cracking, pertenece al bloque de hacking ético; aquí se diseña y se verifica la defensa.

## Requisitos de ASVS 5.0.0

Los requisitos se citan con edición y nivel; la numeración de ASVS 4.0.3 no coincide.

| Requisito | Nivel | Qué exige |
|---|---|---|
| v5.0.0-11.4.1 | L1 | Solo funciones hash aprobadas; MD5 no se usa con ningún fin criptográfico |
| v5.0.0-11.4.2 | L2 | Guardar las claves con una función de derivación costosa y parámetros actuales |
| v5.0.0-6.2.1 | L1 | Longitud mínima de 8; 15 es muy recomendable |
| v5.0.0-6.2.2 / 6.2.3 | L1 | Se puede cambiar la clave; cambiar exige la actual y la nueva |
| v5.0.0-6.2.4 | L1 | Rechazar las claves nuevas frente a, al menos, las 3000 más comunes |
| v5.0.0-6.2.5 | L1 | Sin reglas de composición obligatorias |
| v5.0.0-6.2.6 / 6.2.7 | L1 | Campo de tipo contraseña y posibilidad de pegar o usar gestores |
| v5.0.0-6.2.8 | L1 | Verificar la clave tal como llega, sin truncarla ni normalizarla |
| v5.0.0-6.2.9 | L2 | Admitir claves de al menos 64 caracteres |
| v5.0.0-6.2.10 / 6.2.11 | L1 / L2 | Sin caducidad periódica forzada; lista documentada de palabras del contexto |
| v5.0.0-6.2.12 | L2 | Comprobar la clave frente a conjuntos de claves filtradas |
| v5.0.0-6.1.1 / 6.3.1 | L1 | Documentar los controles contra fuerza bruta y relleno de credenciales, e implantarlos |
| v5.0.0-6.3.8 | L3 | La respuesta no permite deducir qué usuarios existen |
| v5.0.0-6.4.1 / 6.5.5 | L1 / L2 | Secretos y enlaces aleatorios, de un solo uso y con caducidad; código fuera de banda, 10 minutos como máximo |
| v5.0.0-2.4.1 / 2.4.2 | L2 / L3 | Controles anti-automatización y tiempos humanos realistas en flujos de negocio |

Todo ello encaja en OWASP Top 10:2025 A07 Authentication Failures. El capítulo 6.1.2 también exige documentar la lista de palabras del contexto que usa 6.2.11. La matriz general de verificación está en [Niveles de verificación de OWASP ASVS](niveles-de-verificacion-asvs.md).

## De dónde se pierde una contraseña

Antes de elegir una medida conviene separar cuatro caminos, porque cada uno pide una defensa distinta:

| Camino | Qué ocurre | Qué lo frena |
|---|---|---|
| Filtración de la base de datos | Alguien obtiene la tabla de usuarios y la analiza sin conexión, con tiempo y sin límites | La forma en que están guardadas; es lo único que protege ese escenario |
| Fuerza bruta contra una cuenta | Un programa prueba muchas claves contra un mismo usuario | Límites por cuenta y origen, con ventana temporal |
| Relleno de credenciales | Se prueban pares usuario-clave filtrados en otros servicios | Límites por origen, rechazo de claves filtradas y multifactor |
| Pulverización de claves | Una o pocas claves comunes se prueban contra muchas cuentas para no bloquear ninguna | Límites por origen, límites por conjunto de cuentas y rechazo de claves comunes |

La fuerza bruta concentra los intentos en una cuenta; la pulverización los reparte entre muchas. Un límite que solo cuenta fallos por cuenta frena la primera y deja pasar la segunda. El relleno de credenciales ni siquiera adivina: usa claves correctas en otro sitio, así que cada intento parece legítimo. Por eso el estándar habla de un conjunto documentado de controles, no de instalar uno solo.

El mismo programa que prueba claves puede llenar el formulario de alta o pedir cientos de correos de recuperación. No roba una clave, pero abusa de una función que cuesta dinero o recursos; se trata con la misma lógica de límites y controles.

## Almacenar contraseñas

Nunca se guarda la contraseña en claro ni cifrada de forma reversible: si se roba la base y la clave de cifrado, se entregan todas. Ese fallo es CWE-257. Se guarda un valor derivado que permite comprobar sin recuperar.

### Por qué un hash rápido no sirve

MD5, SHA-1 o SHA-256 están pensados para ir rápido. Contra una tabla filtrada, la velocidad juega en contra: un núcleo corriente calcula del orden de dos millones de hashes MD5 por segundo, mientras que una derivación con scrypt y los parámetros recomendados tarda unos 0,3 s y consume 128 MiB. La diferencia es de cientos de miles de veces, y una tarjeta gráfica multiplica la ventaja de los hashes rápidos, mientras que las funciones que exigen memoria reducen esa ventaja.

Hay un segundo defecto: sin sal, la misma clave produce siempre el mismo valor. Dos usuarios con la misma clave aparecen con filas idénticas, y las tablas precalculadas de claves comunes permiten averiguarla sin calcular nada. La sal es un valor aleatorio único por clave, generado con un generador criptográfico (16 bytes o más) y guardado junto al hash; no es secreta, sirve para que cada fila sea un problema distinto. La comparación debe ser en tiempo constante (`hmac.compare_digest`), no con `==`, para no filtrar información por el tiempo de respuesta. Los fallos asociados son CWE-328, CWE-759 y CWE-916.

### Funciones de derivación de claves

Son deliberadamente lentas y su coste se ajusta con parámetros:

| Función | Uso y parámetros de partida |
|---|---|
| Argon2id | Primera opción; resiste ataques con GPU y de canal lateral. Mínimo de la guía: 19 MiB de memoria, 2 iteraciones y paralelismo 1 |
| scrypt | Alternativa cuando Argon2id no está disponible; también exige memoria. Configuración de partida: N = 2^17, r = 8, p = 1 |
| bcrypt | Aceptable en sistemas heredados; no exige memoria apreciable y limita la clave a 72 bytes. Factor de trabajo 10 o más |
| PBKDF2 | Elección cuando se exige FIPS o normativa NIST; no consume memoria y compensa con iteraciones: 600 000 con HMAC-SHA-256 |

Los valores concretos se revisan con el tiempo y se comprueban en la hoja de OWASP vigente. La idea estable es parametrizar para que una comprobación cueste una fracción de segundo en el servidor, asumir ese coste en cada inicio de sesión y saber que el atacante lo paga en cada intento.

### Parámetros, sal, pimienta y migración

Cada valor guardado debe incluir algoritmo, parámetros, sal y hash en una sola cadena, como el formato PHC (`$scrypt$ln=17,r=8,p=1$...`). Así se puede subir el coste sin invalidar las claves antiguas porque la verificación lee los parámetros del propio valor. La pimienta es un secreto común fuera de la base (gestor de secretos o HSM) que se aplica al hash; es opcional, no sustituye a la sal ni a la función lenta y complica la rotación.

Migrar sin pedir nada a quien no vuelve a entrar tiene tres vías: renovar el hash en el siguiente inicio de sesión (cuando la aplicación tiene la clave en claro y puede derivar el valor nuevo), envolver el hash antiguo dentro de uno nuevo para proteger desde ya todas las cuentas, o caducar y forzar el restablecimiento de las cuentas inactivas tras un plazo. La migración al iniciar sesión solo debe ejecutarse después de verificar la clave; si no, cualquiera que falle podría cambiar el valor guardado de otra persona.

## Política de contraseñas

La política clásica —ocho caracteres, mayúscula, número, símbolo y cambio cada noventa días— produce claves predecibles: la gente coloca la mayúscula al principio, el número al final y el símbolo al final, y los cambios son incrementales. ASVS 5.0.0 y NIST SP 800-63B priorizan la longitud y la imprevisibilidad:

- Mínimo de 8 caracteres, 15 muy recomendados; admitir al menos 64 y poner un máximo razonable (por ejemplo 128) para evitar que se envíen entradas gigantescas a una función costosa.
- Sin reglas de composición obligatorias; se admiten espacios, acentos y frases largas. No se trunca ni se recorta la clave.
- Sin caducidad periódica forzada; sí se permite cambiar la clave cuando la persona quiera, exigiendo la actual.
- Rechazar lo fácil de adivinar: lista de al menos 3000 claves comunes, palabras del contexto documentadas (empresa, producto, nombre de usuario) y, en niveles superiores, claves filtradas. La consulta de claves filtradas suele hacerse con un servicio que recibe solo un fragmento del hash, así que no se puede reproducir en un laboratorio aislado.
- La interfaz no debe estorbar: campo de tipo contraseña, permitir pegar y usar gestores de contraseñas.
- El mensaje de rechazo explica el motivo sin revelar la lista.

Los fallos típicos de política son CWE-521; el cambio sin verificar la clave actual es CWE-620.

## Ataques automatizados al inicio de sesión

Un límite se define por tres decisiones: qué se cuenta (los fallos, no los intentos totales), bajo qué clave se cuenta (pareja cuenta-origen y, además, total por origen) y en qué ventana (una ventana deslizante de 15 minutos es fácil de razonar y no bloquea indefinidamente). Un límite solo por cuenta permite que un atacante bloquee a cualquiera a voluntad; uno solo por origen no frena una botnet con muchas direcciones. La combinación razonable es, por ejemplo, 5 fallos por cuenta y origen en 15 minutos y 20 fallos por origen en el mismo periodo, con valores calibrados con datos reales.

La comprobación del límite va antes de verificar la clave: si se hace después, el intento número treinta con la clave correcta entraría y el bloqueo no serviría. Además:

- Todos los fallos —usuario inexistente, cuenta desactivada o clave incorrecta— devuelven el mismo mensaje, también cuando se alcanza el límite (v5.0.0-6.3.8).
- Si el usuario no existe se calcula igualmente una derivación contra un valor ficticio, para que el tiempo de respuesta no delate qué cuentas existen.
- Los intentos rechazados por bloqueo no se registran en la ventana, de modo que el bloqueo termina a los 15 minutos del primer fallo contado y no se alarga indefinidamente.
- El origen real detrás de un proxy solo se puede tomar de cabeceras que añada el propio proxy; si las escribe el cliente, se puede falsear.
- Cuando el riesgo de denegación de servicio sobre cuentas legítimas pesa más, se sustituye el bloqueo duro por respuesta adaptativa: retrasos crecientes, un reto adicional, segundo factor o aviso al titular (v5.0.0-6.3.5).
- El relleno de credenciales se frena mejor rechazando claves ya filtradas al registrar o cambiar la clave y exigiendo multifactor; son complementos, no alternativas a los límites.

Los CWE asociados son CWE-307 (intentos ilimitados) y CWE-204 (respuesta diferenciada).

## Recuperación, altas y medidas anti-bot

El formulario de recuperación evalúa la misma pregunta —quién eres— con un mecanismo más débil. El flujo correcto usa un token aleatorio de 256 bits (`secrets.token_urlsafe(32)`), con caducidad de 10 minutos y un solo uso; responde siempre con el mismo aviso exista o no la cuenta; limita las solicitudes por dirección de correo y por origen (por ejemplo, 3 por correo y hora y 10 por origen y hora) contando también las cuentas inexistentes; aplica la política de claves a la nueva; no usa preguntas secretas (v5.0.0-6.4.2); no salta el multifactor si la cuenta lo tiene (v5.0.0-6.4.3); y avisa al titular tras el cambio. Un enlace predecible o eterno es CWE-640 y CWE-330; la falta de límite de envíos es CWE-799.

El alta de usuarios y otras funciones que consumen recursos (correo, SMS, filas) necesitan controles anti-automatización (v5.0.0-2.4.1) y tiempos humanos realistas (v5.0.0-2.4.2). Ninguna medida anti-bot es infalible; se combinan según lo que aportan y lo que cuestan:

| Medida | Qué aporta | Qué no detiene | Coste para la persona |
|---|---|---|---|
| Campo trampa (honeypot) | Frena bots simples que rellenan todos los campos | Bots que leen la hoja de estilos o conocen el sitio | Ninguno |
| Tiempo mínimo de formulario | Rechaza envíos instantáneos | Bots que esperan unos segundos | Ninguno |
| Límite por origen | Frena volumen desde pocas direcciones | Redes con muchas direcciones; puede bloquear oficinas con una IP pública | Posible bloqueo compartido |
| CAPTCHA | Frena bots de baja sofisticación; se valida en servidor | Servicios que resuelven retos con personas o IA | Fricción, accesibilidad y datos a un tercero |
| Prueba de trabajo | Encarece cada envío masivo; se autoaloja | Atacantes con mucha capacidad de cálculo | Una fracción de segundo |
| Verificación del correo | Frena altas con direcciones falsas | Direcciones desechables reales | Un paso más |

Un CAPTCHA debe comprobarse en el servidor; si solo se verifica en el navegador no protege nada. Las pruebas de trabajo autoalojadas exigen encontrar un número cuyo hash empiece por cierto número de bits a cero; el servidor lo verifica en una operación y el cliente paga el cálculo. El reto debe ir firmado, caducar, registrar las semillas usadas y exigir una espera mínima para que no se fabrique uno más fácil, se reutilice o se envíe al instante.

## Del hallazgo a la prueba

Cada hallazgo se cierra con una prueba que falla en la versión vulnerable, pasa en la corregida y se ejecuta en cada cambio. Las pruebas llevan el requisito en el nombre (`test_v5_0_0_6_3_1_...`) y cada una tiene su pareja: una hostil que intenta el abuso y una legítima que comprueba que el uso normal sigue funcionando. Sin la pareja, una aplicación que bloqueara a todo el mundo aprobaría.

| Hallazgo | Causa raíz | Corrección | Requisito | Prueba |
|---|---|---|---|---|
| Claves con MD5 sin sal | CWE-328, 759, 916 | scrypt con sal única y parámetros en el valor | 11.4.1, 11.4.2 | No es MD5 y dos claves iguales dan valores distintos |
| Hashes heredados sin migrar | CWE-916 | Renovar al iniciar sesión | 11.4.2 | Tras entrar, el valor pasa a scrypt |
| Política con composición y máximo de 16 | CWE-521 | Mínimo 15, máximo 128, sin composición, listas de comunes y contexto | 6.2.1, 6.2.4, 6.2.5, 6.2.9, 6.2.11 | Rechaza cortas, comunes y del contexto; acepta frases |
| Cambio sin pedir la actual | CWE-620 | Exigir la clave actual | 6.2.3 | El cambio con actual falsa se rechaza |
| Intentos ilimitados | CWE-307 | Ventanas por cuenta y origen, y por origen | 6.3.1 | Tras cinco fallos se bloquea incluso la clave correcta |
| Mensajes que delatan usuarios | CWE-204 | Mensajes uniformes y trabajo constante | 6.3.8 | Misma respuesta para cuentas reales e inventadas |
| Enlace de recuperación predecible y eterno | CWE-640, 330 | Token aleatorio, 10 minutos, un uso | 6.4.1, 6.5.5 | Caduca, no se reutiliza y no se repite |
| Altas y correos sin límite | CWE-799 | Límites, campo trampa, reto firmado, espera mínima | 2.4.1, 2.4.2 | Las altas y solicitudes por encima del límite se rechazan |

Una prueba omitida (`skipped`) no está superada: queda sin verificar. Los requisitos que dependen de leer documentación, consultar un conjunto externo de claves filtradas o contar con un segundo factor no se cubren con una prueba automática aislada. Tampoco se mide el tiempo real de respuesta ni el coste de producción si las pruebas usan parámetros reducidos y reloj simulado; eso se comprueba en el despliegue o con una prueba específica. La relación entre autenticación, sesiones y permisos está en [Autenticación, sesiones y control de acceso](autenticacion-sesiones-y-control-de-acceso.md); la validación de lo que llega al servidor, en [Validación de entradas e inyección](validacion-de-entradas-e-inyeccion.md).

## Ideas clave

La forma de guardar la contraseña decide el daño de una filtración y no depende de que el atacante pase por la aplicación. Se usa una función de derivación lenta (Argon2id, scrypt, bcrypt o PBKDF2 según el contexto), con sal única y parámetros dentro del valor guardado para poder subirlos y migrar sin romper nada. La política prima la longitud sobre la forma, rechaza lo común y no estorba a los gestores de contraseñas. Los ataques automatizados se frenan con un conjunto documentado de límites, respuestas uniformes y medidas anti-bot proporcionadas al riesgo, aplicadas igual al inicio de sesión, la recuperación y el alta.

## Fuentes

- OWASP. *ASVS 5.0.0* (mayo de 2025), capítulos 2, 6, 11 y 13; *Top 10:2025* (A07); *Password Storage Cheat Sheet*.
- MITRE. *CWE-204, CWE-257, CWE-307, CWE-328, CWE-330, CWE-521, CWE-620, CWE-640, CWE-759, CWE-799, CWE-916*.
- NIST. *SP 800-63B*, revisión 4 (julio de 2025).
