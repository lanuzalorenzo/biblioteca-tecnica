# WPA3 y autenticación empresarial

WPA3 no trajo un cifrado nuevo: modificó la manera de pactar las claves para que una captura deje de servir como herramienta de diccionario. La diferencia es la que hay entre esconder la llave bajo el felpudo y entregarla en mano a quien acredita su identidad. Aun así, muchos incidentes Wi-Fi no rompen criptografía: se aprovechan de que el cliente escoge libremente su red y de que un SSID no autentica a nadie.

## WPA3-Personal: SAE en lugar de PSK

La Wi-Fi Alliance lanzó WPA3 en 2018 con cuatro metas: eliminar el ataque de diccionario sin conexión en redes domésticas y pequeñas, aportar secreto hacia adelante, hacer obligatoria la protección de las tramas de gestión y cifrar también las redes abiertas. Los datos continúan protegidos con AES; el cambio está en cómo se acuerda la clave.

SAE (Simultaneous Authentication of Equals) reemplaza al intercambio PSK y aporta tres propiedades:

- **Cierra el ataque sin conexión.** Quien capture el intercambio completo no puede validar una contraseña candidata, porque la clave depende también de secretos aleatorios que nunca se transmiten. Cada intento obliga a dialogar con el punto de acceso, que puede limitar y registrar las tentativas.
- **Ofrece secreto hacia adelante.** Cada sesión estrena una PMK derivada de la contraseña y de nonces frescos. Descubrirla más tarde no abre el tráfico grabado antes, ni permite leer el de otro cliente.
- **Es simétrica.** Cualquiera de los dos extremos puede comenzar el intercambio; de ahí lo de «pares».

Además, WPA3 impone PMF en todas las redes y CCMP como cifrado mínimo, con GCMP-256 opcional. Con PMF ya no es posible expulsar a un cliente mediante desautenticaciones falsas.

## OWE y WPA3-Enterprise

Las redes abiertas de cafeterías, hoteles y aeropuertos viajaban sin cifrado. OWE (Wi-Fi Enhanced Open) aplica un intercambio Diffie-Hellman al asociarse, de modo que cada cliente obtiene su propia clave sin escribir contraseña. Protege de quien solo escucha, pero no autentica la red: un punto de acceso falso que también use OWE sigue engañando al cliente, así que no reemplaza a HTTPS ni a una VPN.

En la empresa, WPA3-Enterprise conserva 802.1X, exige PMF y añade un modo opcional de 192 bits alineado con la suite que el gobierno de Estados Unidos recomienda para información clasificada: GCMP-256, curvas P-384 y SHA-384. Es un modo para entornos muy restrictivos, no una exigencia general, y sus detalles conviene contrastarlos con la especificación vigente antes de citarlos en un informe.

## Los problemas conocidos de WPA3

Dragonblood, presentado en 2019 por Vanhoef y Ronen, demostró que la conversión de la contraseña en un punto de la curva filtraba información por canales laterales, y que era posible empujar a un cliente hacia un modo menos seguro o provocar denegaciones de servicio por el coste de SAE. Se corrigió con parches y con una derivación cuyo tiempo de cálculo no depende de la contraseña.

El modo de transición, que bajo un mismo SSID acepta WPA2-PSK y WPA3-SAE, conserva la compatibilidad y también la debilidad: un cliente WPA2 sigue expuesto al diccionario y un atacante puede intentar degradar a uno WPA3. Es una solución temporal razonable, nunca un estado final.

WPA3 tampoco compensa una contraseña débil frente a un ataque en línea paciente, ni un punto de acceso falso que el usuario acepte, ni protege más allá del punto de acceso: no sustituye a TLS, a una VPN ni a una política de endpoints sensata.

## 802.1X: cada usuario con su credencial

En una organización, la contraseña compartida es ante todo un problema de gestión: no se puede revocar a una persona sin cambiarla a todas, y cualquiera que la conozca puede capturar el handshake de los demás. La alternativa son WPA2 o WPA3-Enterprise, apoyadas en IEEE 802.1X.

Intervienen tres papeles: el solicitante (el dispositivo), el autenticador (el punto de acceso, que ejerce de portero) y el servidor de autenticación, normalmente RADIUS. El punto de acceso desconoce las credenciales: se limita a retransmitir los mensajes EAP entre cliente y servidor. Cuando el servidor acepta al usuario, entrega al punto de acceso una clave maestra y se ejecuta el mismo handshake de cuatro mensajes. Cada usuario termina con una PMK propia y dar de baja a alguien se reduce a desactivar su cuenta.

La seguridad depende del método EAP. PEAP-MSCHAPv2, que introduce usuario y contraseña en un túnel TLS, es el más difundido por su integración con directorios como Active Directory. EAP-TTLS es parecido. EAP-TLS autentica a ambos extremos con certificados y es el más sólido, a cambio de una infraestructura de clave pública y un certificado en cada dispositivo.

El primer error que busca un auditor es que el cliente no valide el certificado del servidor. Si lo acepta sin comprobarlo, un punto de acceso falso con su propio RADIUS se queda con el desafío de PEAP-MSCHAPv2 de cada usuario y puede intentar romper esa credencial fuera de línea. «Enterprise» no equivale a seguro; equivale a configurable.

## Ataques que no tocan el cifrado

| Ataque | Qué explota | Defensa principal |
|---|---|---|
| Desautenticación masiva | Tramas de gestión sin autenticar | PMF (802.11w), obligatorio en WPA3 |
| Punto de acceso no autorizado | Un empleado o tercero conecta un equipo a la LAN | Inventario de puntos, 802.1X cableado, detección inalámbrica |
| Punto de acceso gemelo | El SSID no autentica; el cliente busca la señal más fuerte | WPA3 o 802.1X con validación de certificado; HTTPS con HSTS; VPN |
| Respuesta a búsquedas del cliente | El dispositivo pregunta por redes conocidas | Sistemas operativos actuales; desactivar la conexión automática |
| Portal cautivo falso | El usuario teclea credenciales en una página que parece legítima | Formación, gestores de contraseñas, no reutilizar credenciales |
| Interferencia deliberada | El canal es un recurso compartido | Medición del espectro, cambio de banda o canal; es delito en muchos países |

Un punto de acceso no autorizado y uno gemelo se confunden con frecuencia. El primero es legítimo de origen pero escapa al control, suele instalarse por comodidad y abre una puerta trasera. El segundo imita a uno legítimo para atraer clientes y colocarse entre ellos y la red, es decir, un ataque de intermediario.

Las búsquedas activas de un móvil revelan los nombres de las redes que conoce y permiten deducir por dónde ha pasado su dueño. Por eso los sistemas actuales aleatorizan la MAC al escanear y, a menudo, también al conectarse. Es una medida de privacidad, no de seguridad, y complica el filtrado por MAC y el seguimiento.

Con mucha frecuencia el eslabón débil es humano: la contraseña pegada en el router, escrita en la pizarra de la sala de reuniones o conservada años después de que se marche quien la conocía. Ninguna versión de WPA lo soluciona.

## Comparativa y criterio de elección

| Rasgo | WEP | WPA (TKIP) | WPA2 | WPA3 |
|---|---|---|---|---|
| Año aproximado | 1997–1999 | 2003 | 2004 | 2018 |
| Cifrado | RC4 con IV de 24 bits | RC4 con clave por paquete | AES-CCMP de 128 bits | AES-CCMP; GCMP-256 opcional |
| Integridad | CRC-32 sin clave | Michael, 64 bits | CBC-MAC de CCMP | CBC-MAC de CCMP |
| Clave de sesión | Estática y compartida | PTK por sesión | PTK por sesión | PMK nueva por sesión con SAE |
| Diccionario fuera de línea | No hace falta: se recupera la clave | Sí, con PSK | Sí, con handshake o PMKID | No: un intento por interacción |
| Tramas de gestión | No | No | Opcional (802.11w) | Obligatorio (PMF) |
| Secreto hacia adelante | No | No | No con PSK | Sí |
| Estado | Retirado; hallazgo crítico | Obsoleto | Aceptable con AES y clave fuerte | Recomendado |

El patrón se repite: WEP cae por diseño, WPA por compatibilidad, WPA2 por la contraseña y por fallos de implementación, y WPA3 por errores de implementación y transición mucho menos graves. Cada generación mueve el punto débil sin eliminarlo, y el auditor debe localizar dónde ha quedado.

El orden de decisión para una organización es el siguiente: con infraestructura, redes Enterprise con 802.1X y, si es posible, EAP-TLS; sin ella, WPA3-Personal cuando los dispositivos lo admitan, o WPA2-Personal solo con AES, PMF y una contraseña larga y aleatoria. Los invitados van en un segmento separado, sin acceso a la red interna y con aislamiento entre clientes; los equipos heredados o IoT, en su propia red, con la mejor seguridad que soporten y sin acceso a lo importante. Nunca WEP ni TKIP en producción. Y en todos los casos, TLS en las aplicaciones: el cifrado Wi-Fi protege el tramo de radio y nada más.

## Un caso: una red heredada

Una empresa ficticia de logística tiene doce personas en oficina y ocho operarios en una nave. Hereda una red corporativa en WPA2-Personal con contraseña previsible usada por todo el personal, transportistas y dos antiguos empleados; una red de almacén en WEP para escáneres antiguos; WPS activo; y los invitados dentro de la red corporativa.

| Hallazgo | Por qué importa | Recomendación | Prioridad |
|---|---|---|---|
| Red de almacén con WEP | Equivale a no cifrar; la clave se recupera en minutos | Sustituir los escáneres; mientras tanto, VLAN aislada y cortafuegos | Crítica |
| Contraseña previsible y compartida con ajenos | Cae ante un diccionario y no se puede revocar | Frase aleatoria de seis palabras; después WPA3 o 802.1X | Alta |
| WPS activo | El PIN permite recuperar la clave en horas | Desactivar el PIN en todos los puntos de acceso | Alta |
| Invitados en la red corporativa | Un invitado puede leer tráfico y entra en la LAN | Red de invitados separada y aislada | Alta |
| Sin PMF ni inventario de puntos | Desautenticaciones y equipos no autorizados pasan inadvertidos | Habilitar PMF; inventariar y revisar | Media |

No siempre lo más viejo es lo más urgente: la red WEP es la más débil, pero pierde valor si se aísla en un segmento sin nada importante; la contraseña compartida resulta más peligrosa en la práctica porque vive en la red que da acceso a todo. Un informe profesional prioriza por riesgo real, plantea medidas provisionales cuando la solución definitiva resulta cara y deja indicada la comprobación posterior.

## Errores frecuentes

- Creer que WPA3 es invulnerable: mejora el diseño y tiene sus propios fallos.
- Pensar que «Enterprise» basta sin validar el certificado del servidor.
- Mantener el modo de transición como estado final.
- Confundir un punto de acceso no autorizado con un punto de acceso gemelo.
- Suponer que el cifrado Wi-Fi protege hasta el destino.

## Glosario

| Término | Definición |
|---|---|
| SAE | Intercambio de autenticación simultánea de iguales, basado en Dragonfly. |
| PAKE | Acuerdo de clave autenticado por contraseña. |
| Secreto hacia adelante | Descubrir la contraseña después no permite descifrar lo grabado antes. |
| OWE | Cifrado oportunista para redes abiertas. |
| 802.1X | Control de acceso a la red con solicitante, autenticador y servidor. |
| RADIUS | Servidor de autenticación habitual en redes empresariales. |
| PMF | Protección de las tramas de gestión, obligatoria en WPA3. |
| Gemelo malvado | Punto de acceso que imita a uno legítimo para interceptar. |

## Fuentes

- IEEE 802.1X; RFC 7664 (Dragonfly); RFC 8110 (OWE).
- Vanhoef y Ronen, «Dragonblood» (2019).
- Wi-Fi Alliance, especificación de WPA3.
- Para el detalle del handshake y la cadena de protocolos, [Protocolos de seguridad Wi-Fi](protocolos-de-seguridad-wifi.md) y [Comunicación inalámbrica](comunicacion-inalambrica.md).
