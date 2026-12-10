# Modos de la tarjeta inalámbrica

Un adaptador Ethernet recibe únicamente lo que atraviesa su cable. Uno Wi-Fi, en cambio, puede comportarse como cliente, ofrecer una red, unirse a otras estaciones sin infraestructura o limitarse a escuchar sin pertenecer a nada. Esta última posibilidad, el modo monitor, es la que convierte una radio en el instrumento de medida de cualquier auditoría inalámbrica: permanece fuera de la red y aun así lo oye todo.

## Tres capas que deben entenderse

Para que un modo exista hacen falta tres piezas alineadas. La primera es el hardware: antena, amplificador y chipset. La segunda, el firmware que el adaptador carga al arrancar. La tercera, el controlador del sistema operativo, que traduce las peticiones del usuario en órdenes para el chip. Si una de las tres no lo admite, el modo no está disponible; de nada sirve un chipset capaz si su controlador no lo expone, y al contrario.

Buena parte de las diferencias se explica por la arquitectura. En los adaptadores SoftMAC, la parte de la MAC que se ocupa de asociación, fragmentación y filtrado corre en el procesador con una biblioteca del sistema: son flexibles y suelen ofrecer todos los modos. En los FullMAC, el firmware del chip asume la MAC completa y el sistema recibe las tramas ya elaboradas; al fabricante le simplifica el diseño y, con frecuencia, renuncia al monitor. Esa es la razón de que tantas tarjetas integradas en portátiles no valgan para auditar.

En Linux la pila se divide en tres niveles: cfg80211 como capa común de configuración, nl80211 como interfaz hacia el espacio de usuario y mac80211 como biblioteca para los adaptadores SoftMAC. Encima se sitúan las herramientas: `iw` consulta y configura, `wpa_supplicant` gestiona la conexión como cliente, `hostapd` levanta un punto de acceso y NetworkManager automatiza el escritorio. `iwconfig` pertenece a la interfaz antigua y está en desuso; los scripts de Aircrack-ng que cambian de modo ejecutan por debajo lo mismo que `iw`.

Cada radio física recibe el nombre de un PHY (phy0, phy1…) y puede albergar varias interfaces virtuales (wlan0, wlan0mon, ap0…) en modos distintos, siempre que el controlador lo consienta. `iw list` enumera las capacidades y, entre ellas, los modos disponibles:

```text
Supported interface modes:
     * IBSS
     * managed
     * AP
     * monitor
     * mesh point
valid interface combinations:
     * #{ managed } <= 2, #{ AP } <= 1, total <= 3, #channels <= 1
```

IBSS es el nombre técnico del ad-hoc; managed, el cliente; AP, el punto de acceso, y monitor, la escucha. Un modo que no figure en la lista no existe para ese adaptador. El bloque de combinaciones, por su parte, aclara cuántas interfaces simultáneas caben y en cuántos canales.

## Infraestructura: cliente y punto de acceso

Es la organización más común: un punto de acceso sirve de eje y las estaciones hablan a través de él. La tarjeta puede actuar como cliente (managed): escucha, se asocia, negocia la seguridad y recibe solo las tramas dirigidas a su dirección o a la difusión, porque el hardware descarta el resto. También puede ser el propio punto de acceso: emite beacons, admite asociaciones, autentica y reenvía el tráfico. Con `hostapd`, un adaptador compatible se convierte en uno.

Su valor de seguridad está en la centralización. Por el punto de acceso pasan la autenticación, el cifrado, el aislamiento entre clientes y el registro de actividad; por eso mismo se convierte en el objetivo que un atacante intenta suplantar. En un laboratorio se emplea sin engaño: se monta el punto de acceso que después se auditará.

## Ad-hoc (IBSS)

Aquí no hay eje: las estaciones se hablan directamente. La primera escoge un BSSID al azar y los beacons se turnan entre todas. Fue útil para intercambiar ficheros entre portátiles o para conectar equipos sin infraestructura; hoy lo reemplazan Wi-Fi Direct y las redes en malla.

Su debilidad es estructural: al faltar un punto central, no existe dónde aplicar políticas y cada estación es a la vez cliente y servidor. La protección disponible es escasa: en su origen solo WEP, WPA2 con soporte irregular y ningún WPA3-SAE definido para IBSS. Un portátil corporativo con ad-hoc activo puede acabar unido al equipo de un desconocido y, si además tiene cable o 4G, convertirse en puente hacia la red interna. De ahí que las políticas lo prohíban y que las redes llamadas «Wi-Fi gratis» sean un señuelo habitual.

La malla (mesh point, 802.11s) evoluciona el concepto: los nodos se encaminan entre sí y se autentican con una variante de SAE. Existen además los modos P2P de Wi-Fi Direct, el modo WDS para enlazar puntos de acceso y otros usos especializados.

## Monitor

En monitor la tarjeta se retira de la conversación: no se asocia, no confirma ni transmite, y entrega al sistema todas las tramas que capta en el canal sintonizado, con la cabecera 802.11 completa. Delante de cada una aparece una cabecera radiotap con datos de recepción —canal, potencia, velocidad, errores— que las herramientas aprovechan para dibujar mapas y estimar distancias.

Conviene deshacer dos equívocos. Monitor no equivale a promiscuo: el promiscuo es una opción de una tarjeta ya asociada que recibe además tramas de su red destinadas a otros, pero sigue sin ver redes ajenas ni la mayor parte de la gestión y el control. Y monitor no permite navegar: sin asociación no hay dirección IP ni tráfico útil, así que un equipo con una sola radio no puede ser cliente y oyente a la vez, salvo que el controlador admita interfaces simultáneas.

Tampoco debe confundirse con la inyección, que consiste en transmitir tramas fabricadas. Escuchar y emitir son capacidades independientes y un adaptador puede tener una sin la otra. La inyección sirve a las pruebas activas; el monitor solo recibe.

| Modo | Qué hace | ¿Se asocia? | Uso típico | Riesgo principal |
|---|---|---|---|---|
| Managed | Se une a un punto de acceso | Sí | Trabajo diario | Conectarse a un punto de acceso falso |
| AP | Ofrece una red | Es la red | Router o punto de acceso de pruebas | Un punto de acceso no autorizado |
| Ad-hoc (IBSS) | Habla con iguales sin punto de acceso | Con iguales | Compartir ficheros; casi obsoleto | Puente involuntario a la red interna |
| Malla | Se encamina con otros nodos | Con iguales | Redes comunitarias y hogar | Nodos no controlados |
| Monitor | Escucha todo en un canal | No | Captura y análisis | Vulnerar el secreto de las comunicaciones sin autorización |

## Qué ve cada modo y qué límites hay

Un cliente solo recibe lo que va a su MAC, a la difusión y a la multidifusión de su red. Con promiscuo suma las tramas de su red ajenas, aunque las demás redes siguen ocultas. En monitor llega todo lo audible en el canal: datos, gestión (beacons, sondeos, autenticaciones, asociaciones, desautenticaciones) y control (ACK, RTS, CTS) de cualquier equipo y red.

La radio sintoniza un canal cada vez. Una red en el 6 resulta invisible para una tarjeta en el 11. Las herramientas sortean el problema con el salto de canal, que recorre todos en fracciones de segundo: se obtiene una visión discontinua de cada red y se pierden tramas. Para seguir una conversación entera hay que fijar el canal. Con equipos de doble banda hay que decidir dónde escuchar, y los adaptadores económicos suelen quedarse en 2,4 GHz.

El espectro está regulado. Cada país fija canales y potencias, y el sistema los aplica según el dominio regulatorio. En España, 2,4 GHz comprende los canales 1 a 13, y ciertos canales de 5 GHz obligan a detectar radares (DFS). La configuración se consulta con `iw reg get`. No se modifica para emitir con más potencia o fuera de lo permitido: además de posible infracción, puede interferir en servicios ajenos.

Capturar no es leer. En una red protegida el contenido de los datos viaja cifrado; a la vista quedan los metadatos: nombres de red, qué equipo se asocia a cuál, fabricante deducido del prefijo de la MAC, tiempos, tamaños y los nombres que recuerdan los dispositivos. Un análisis inalámbrico revela mucho sin descifrar nada.

El marco legal también cuenta. Escuchar tráfico ajeno puede constituir una intromisión en el secreto de las comunicaciones, y acceder sin permiso a un sistema ajeno es delito. Ni que la red esté abierta ni que la señal llegue a casa propia equivalen a autorización. El trabajo profesional exige permiso escrito, alcance concreto —redes, canales y ubicaciones— y reglas de conducta. En una auditoría real se añade una dificultad: la señal no respeta paredes, así que hay que evitar capturar o interferir en redes de terceros que compartan canal.

## Practicar sin hardware: máquina virtual y radios simuladas

Un hipervisor no entrega la tarjeta Wi-Fi del anfitrión: al invitado le presenta una Ethernet virtual, tanto si el anfitrión va por cable como si va por Wi-Fi. La conexión del anfitrión transporta el tráfico, pero el invitado no alcanza la radio, sus modos ni los beacons cercanos. Dentro de una distribución de seguridad, `iw dev` no mostrará interfaz inalámbrica aunque el anfitrión esté conectado por Wi-Fi.

Hay dos alternativas para practicar. La primera consiste en ceder a la máquina virtual un adaptador USB: el hipervisor se lo asigna y el anfitrión deja de usarlo. Funciona si el chipset y el controlador admiten monitor y, si se quiere, inyección. Es lo más parecido a la realidad, pero obliga a comprar el adaptador, comprobar la compatibilidad por chipset y, con USB 2.0 o 3.0, instalar el paquete de extensiones con su licencia.

La segunda es `mac80211_hwsim`, un módulo del núcleo Linux que crea radios Wi-Fi virtuales capaces de intercambiar tramas como si existiera aire. No requiere hardware y permite consultar capacidades, cambiar de modo, levantar un punto de acceso con `hostapd` y capturar beacons sin emitir nada real. Sus límites son claros: no reproduce propagación, interferencias ni el comportamiento de un chipset concreto. Es la vía más accesible y la que asegura que todo el mundo practique lo mismo.

En ambos casos, el aislamiento exige que la máquina de pruebas navegue sin internet durante los ejercicios: el adaptador NAT se conecta solo para instalar lo que falte y se desconecta después.

## Defensa

Que cualquiera pueda escuchar el espectro no es un defecto que se pueda parchear: es la naturaleza del medio. La defensa parte de suponer que hay oídos y de proteger lo que se transmite. En la práctica: cifrado moderno y autenticación robusta, ad-hoc y conexión automática a redes abiertas desactivados por política, inventario de puntos de acceso autorizados, detección con WIDS y WIPS, PMF donde el hardware lo permita, menos redes recordadas en los dispositivos y potencia de emisión ajustada para no salir más allá de lo necesario.

## Errores frecuentes

- Dar por hecho que cualquier tarjeta admite monitor.
- Tomar promiscuo por monitor.
- Pretender ver todas las redes a la vez sin salto de canal.
- Creer que ver tramas equivale a leer su contenido.
- Olvidar que la máquina virtual no ve la Wi-Fi del anfitrión.
- Dejar el cable NAT conectado tras instalar las herramientas.

## Glosario

| Término | Definición |
|---|---|
| Managed | Modo cliente: la tarjeta se asocia a un punto de acceso. |
| IBSS | Red ad-hoc sin punto de acceso. |
| Monitor | Modo de escucha que entrega todas las tramas del canal. |
| SoftMAC / FullMAC | Arquitecturas en las que la MAC se ejecuta en el sistema o en el chip. |
| PHY | Radio física del adaptador. |
| Radiotap | Cabecera con metadatos de recepción que añade el controlador. |
| DFS | Mecanismo que obliga a ceder el canal si se detecta un radar. |
| `mac80211_hwsim` | Módulo del núcleo Linux que crea radios Wi-Fi virtuales. |

## Fuentes

- Documentación del núcleo Linux: cfg80211, mac80211 y `mac80211_hwsim`.
- Documentación de `iw`, `hostapd` y `wpa_supplicant`.
- IEEE 802.11 y enmienda 802.11s para redes en malla.
