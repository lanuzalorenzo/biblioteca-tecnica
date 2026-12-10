# Detección de redes y captura de tráfico

Escuchar una red Wi-Fi se parece a oír una conversación a través de una pared: sin entrar en la habitación ni conocer a nadie se deduce que hay gente, cuánta y en qué idioma habla. Basta con atender a lo que se emite al aire. El problema es que esa escucha siempre queda incompleta: lo que no se oyó también pudo ocurrir, así que interpretarla exige método.

## Qué viaja por el aire sin estar conectado

Con un cable, espiar el tráfico ajeno requiere acceso físico o un puerto preparado. En el aire no: un punto de acceso difunde en todas direcciones y cualquier receptor dentro de su alcance capta la señal. Recibirla no es entenderla; el cifrado puede proteger el contenido, pero no oculta que la comunicación existe.

Las tramas 802.11 se agrupan en tres familias. La de gestión se encarga de anunciar, buscar, autenticar, asociar y desasociar, y casi toda ella viaja sin cifrar incluso con WPA2. La de control regula el acceso al medio y aporta poca información por sí sola. La de datos transporta el tráfico real: en una red abierta se lee, y en WPA2 o WPA3 el contenido va cifrado, aunque la cabecera sigue delatando quién habla con quién, cuánto y con qué frecuencia.

La cabecera combina campos fijos con un cuerpo variable que puede llevar hasta tres o cuatro direcciones MAC —transmisor, receptor y BSSID— cuyo sentido depende del tipo de trama. En las de gestión, ese cuerpo contiene elementos de información, pares etiqueta-longitud-valor que describen la red: nombre, velocidades, canal y seguridad. Ahí se concentra casi todo lo relevante.

La cabecera radiotap no procede del punto de acceso: la antepone el controlador a cada trama capturada para registrar cómo llegó (frecuencia, potencia, velocidad). Cuando una captura muestra «canal 6» o «−40 dBm», habla del receptor, no de un campo de la trama original. La potencia cambia con la distancia, de modo que dos analistas situados en lugares distintos obtendrán valores diferentes.

## Descubrir: pasivo y activo

El beacon es el anuncio que un punto de acceso repite unas diez veces por segundo con la configuración habitual: «existo, este es mi nombre, emito aquí, admito estas velocidades y esta seguridad». Un cliente que busca redes emite un probe request, y el punto de acceso que lo escucha contesta con un probe response, similar al beacon pero dirigido. El cliente puede preguntar por un nombre concreto o por cualquiera; la primera opción revela qué redes recuerda el dispositivo, un problema de privacidad que los sistemas modernos intentan paliar.

Detectar redes significa componer, a partir de la gestión, una lista de puntos de acceso con su configuración. El escaneo pasivo se limita a escuchar un canal y anotar beacons sin emitir nada, por lo que resulta indetectable. Puesto que cada punto emite cada 100 ms, unos cientos de milisegundos por canal bastan para localizar los que operan en él. El escaneo activo, en cambio, lanza probe requests y aguarda respuestas: es más rápido y descubre redes que ocultan su nombre, pero la transmisión delata al que busca. Es lo que hace un móvil al abrir la lista de redes y lo que ejecuta `iw dev wlan0 scan` en un equipo propio.

Un punto de acceso ocupa un canal, pero el entorno ofrece muchos: en España, trece canales de 20 MHz en 2,4 GHz que se solapan salvo el plan habitual de 1, 5, 9 y 13, y más canales mejor separados en 5 GHz. Como la radio solo escucha uno, las herramientas de descubrimiento saltan de canal y dedican una fracción de segundo a cada uno; mientras saltan, pierden lo que sucede en los demás. Descubrir y capturar son tareas distintas: primero se explora con saltos y después se fija el canal de la red que interesa.

## Qué anuncia un beacon

| Dato | Qué es | Para qué sirve |
|---|---|---|
| SSID | Nombre de la red | Identificarla; no es único |
| BSSID | MAC de la radio del punto de acceso | Identificar el equipo y distinguir puntos con el mismo nombre |
| Canal y banda | Dónde emite | Ver ocupación y detectar canales inusuales |
| Velocidades y capacidades | Estándares que admite | Estimar antigüedad y tipo de equipo |
| Elemento RSN | Cifrado y autenticación | Clasificar la seguridad sin conectarse |
| Elemento WPA antiguo | Lo mismo para WPA original | Detectar redes con TKIP |
| WPS | Si anuncia configuración por PIN o botón | Localizar una función con debilidades |
| Bit de privacidad | Si usa algún cifrado | Distinguir red abierta de protegida |

El elemento RSN describe los mecanismos de WPA2 y WPA3. Leerlo permite averiguar, sin asociarse ni conocer la clave, si la red es WPA2-Personal, WPA2-Enterprise, WPA3-Personal o una transición que admite ambas generaciones. Sobre esa lectura se construye el inventario: se anota el nivel de protección de cada red y se decide si resulta aceptable.

Una red «oculta» simplemente omite el nombre en sus beacons: se ve el BSSID, el canal y la seguridad, pero el SSID llega vacío. No es una medida de protección. En cuanto un cliente legítimo se conecta, el nombre aparece en claro en sus probe requests y en la asociación. Ocultarlo complica el uso y empeora la privacidad, porque los dispositivos de cada persona pregonan el nombre allí por donde pasan. Lo sensato es una configuración robusta, no el disimulo.

## Capturar en modo monitor

Una tarjeta en managed solo retiene lo dirigido a ella y presenta las tramas como algo parecido a Ethernet, sin cabeceras 802.11. El monitor altera ambas cosas: entrega todo lo que oye en el canal, con la cabecera 802.11 completa y radiotap. No se asocia ni transmite en condiciones normales, y mientras permanece en monitor no sirve para navegar.

Capturar en monitor se asemeja a conectar un analizador a un puerto espejo, con dos salvedades: solo se oye un canal cada vez y la captura es imperfecta. Se pierden tramas por distancia, interferencia o porque la radio estaba ocupada; un handshake ocurrido mientras se miraba otro canal no se recupera; y con mucho tráfico la tarjeta puede no dar abasto. Quien interpreta debe recordar que lo ausente pudo haber existido.

Las herramientas se dividen en dos grupos. Las que capturan y guardan sin interpretar —`tcpdump` en consola y Wireshark con interfaz gráfica— escriben pcap o pcapng. Las que descubren y resumen —`airodump-ng`, de Aircrack-ng— muestran una tabla de puntos de acceso y clientes con canales, cifrados y potencias, saltan de canal si se les pide y pueden guardar lo que oyen. Se complementan: una ofrece el detalle trama a trama y la otra la visión de conjunto.

El pcap es la pieza de trabajo: se captura una vez y se analiza cuantas veces haga falta, se archiva como evidencia y se abre con filtros distintos. La evidencia de una auditoría es siempre una captura del laboratorio propio o de la red autorizada, nunca de una red ajena.

Hay dos momentos de filtrado que no conviene mezclar. El filtro de captura actúa mientras se graba y decide qué se conserva: lo descartado no vuelve, y emplea la sintaxis de tcpdump (BPF), por ejemplo `type mgt subtype beacon`. El filtro de visualización actúa después y solo cambia lo que se muestra, con la sintaxis de Wireshark. Lo prudente es capturar con pocos filtros y filtrar al revisar.

| Qué se quiere ver | Filtro de visualización |
|---|---|
| Solo beacons | `wlan.fc.type_subtype == 0x08` |
| Probe requests | `wlan.fc.type_subtype == 0x04` |
| Tramas de una red concreta | `wlan.bssid == aa:bb:cc:dd:ee:ff` |
| Mensajes del handshake | `eapol` |
| Desautenticaciones | `wlan.fc.type_subtype == 0x0c` |
| Una red por nombre | `wlan.ssid == "EJEMPLO-LAB"` |

## Qué se ve según la red

En una red abierta el analista lo ve casi todo: direcciones, dominios consultados y el contenido de lo que no aplique su propio cifrado. Por eso una red abierta debe tratarse como hostil y todo lo que circule por ella ha de ir cifrado de extremo a extremo.

Con WPA2-Personal o WPA3-Personal los datos van cifrados y el analista observa la estructura: equipos, volumen y momentos de conexión. Hay un matiz en WPA2-Personal: quien conozca la contraseña y haya capturado el handshake de un cliente concreto puede descifrar su tráfico, porque las claves de sesión se derivan de datos que viajan en claro; con WPA3-Personal eso deja de ser posible. En una red empresarial con 802.1X se ve la estructura y los intercambios de autenticación tienen protecciones propias. En ningún caso se lee el contenido sin la clave; lo que sí puede hacerse es guardar el material para intentarlo después.

## Del ruido al inventario

Capturar es lo sencillo; el esfuerzo está en transformar miles de tramas en conclusiones. El método avanza en tres pasadas, de lo general a lo particular: inventario de redes, inventario de clientes y estudio de los eventos relevantes.

El inventario de redes es una tabla con una fila por punto de acceso: BSSID, SSID, canal, seguridad deducida del RSN o del bit de privacidad y potencia. Se arma con beacons y probe responses y se contrasta con lo que debería existir. Si una organización declara una red corporativa en dos puntos y una de invitados, cualquier otra cosa plantea preguntas: ¿un equipo con el nombre corporativo y otro BSSID?, ¿una red abierta que no figura?, ¿una red con TKIP?

El inventario de clientes se forma con las tramas de cada cliente: su MAC y, cuando aparece, el BSSID al que está unido. Permite dibujar qué equipos hablan con qué punto de acceso y cuánto. Un cliente sin punto de acceso que emite probe requests está buscando redes. Cuidado: muchos sistemas aleatorizan la MAC al buscar e incluso en cada red, así que una misma persona puede aparecer con direcciones distintas; no se identifica a nadie por su MAC sin tenerlo en cuenta.

## El handshake y los eventos que importan

Entre las tramas de datos, los mensajes EAPOL merecen un filtro propio: son los cuatro pasos del handshake de WPA2. Cuando un cliente se asocia a una red WPA2-Personal viajan en claro, y quien los captura obtiene el material que, junto con la contraseña, permite derivar las claves. En el laboratorio sirven para comprobar que la asociación fue correcta y para ver qué contienen —los nonces de ambas partes, no la contraseña—. Aquí solo se observan y se cuentan.

Las desautenticaciones y desasociaciones son normales (un móvil que sale de cobertura, un punto de acceso que reinicia), pero también el mecanismo que un atacante puede falsificar para expulsar a un cliente, porque en el estándar original no van autenticadas. Una avalancha en poco tiempo es una señal que investigar. La contramedida es PMF, obligatoria en WPA3 y opcional en WPA2; un RSN que la anuncia como obligatoria indica una red que se defiende.

El hallazgo que justifica el inventario es el punto de acceso no autorizado y su variante peligrosa, el gemelo malvado, que emite el mismo SSID que una red legítima para atraer clientes. Se detectan comparando lo oído con lo esperado: un nombre conocido con BSSID, canal o seguridad que no figuran en el inventario oficial. El SSID no es una identidad; el BSSID identifica al equipo, y aun así puede falsificarse, por lo que la detección real combina varios indicios.

| Observación | Qué puede significar | Qué hace el analista |
|---|---|---|
| SSID corporativo con BSSID desconocido | Punto de acceso no autorizado o gemelo malvado | Anotar BSSID, canal y potencia; comparar y avisar |
| Red abierta no inventariada | Equipo doméstico en la LAN o invitados mal separados | Localizar y consultar con el responsable |
| TKIP o WPA antiguo | Equipo obsoleto o mal configurado | Recomendar actualizar |
| Muchas desautenticaciones en segundos | Fallo de cobertura o intento de expulsión | Estudiar origen, canal y destinatarios |
| Cliente con MAC cambiante y sondeos continuos | MAC aleatorizada, comportamiento normal | No identificar a personas por la MAC |
| Canal inusual, como el 3 o el 8 en 2,4 GHz | Mala configuración o equipo ajeno | Revisar la configuración |

## Límites legales y defensa

Escuchar el aire parece inofensivo porque no se toca nada, y esa apariencia explica que sea el terreno donde más fácil resulta cruzar la línea. Interceptar comunicaciones ajenas sin consentimiento puede vulnerar el secreto de las comunicaciones y la normativa penal, y emplear después datos personales obtenidos así añade la normativa de protección de datos. En la práctica, solo se captura el tráfico de redes propias o de aquellas para las que exista un permiso escrito con alcance definido. Que una red esté abierta o tenga una contraseña fácil no constituye autorización.

Hay una cuestión de higiene que se aplica incluso con permiso: las capturas contienen datos de personas. Se capturan solo los canales y el tiempo imprescindibles, se guardan en un lugar controlado, se borran al terminar y los informes no reproducen datos personales innecesarios. Un laboratorio con radios simuladas evita el problema desde el principio.

La lectura defensiva es la misma tarea aplicada a la red propia. Un equipo que inventaría su espectro con periodicidad descubre equipos no autorizados, configuraciones deficientes y cambios inesperados. Los WIDS y WIPS lo automatizan: sensores distribuidos comparan lo escuchado con el inventario y avisan de un SSID corporativo con BSSID ajeno, de una ráfaga de desautenticaciones o de un punto de acceso en un canal inesperado. Complementan a la configuración: WPA3 o WPA2 con contraseña larga, PMF activo, TKIP y WPS desactivados y autenticación empresarial con validación del certificado del servidor.

De una práctica no sirve decir «he capturado tramas»; lo que vale es «sé qué hay, qué seguridad tiene y qué sobra».

## Errores frecuentes

- Creer que ocultar el SSID protege la red.
- Capturar saltando de canal y esperar una conversación completa.
- Confundir filtro de captura con filtro de visualización.
- Interpretar el canal o la potencia de radiotap como datos del punto de acceso.
- Identificar a una persona por su MAC sin considerar la aleatorización.
- Dar por seguro un SSID conocido sin comprobar su BSSID.

## Glosario

| Término | Definición |
|---|---|
| Beacon | Trama periódica con la que el punto de acceso anuncia la red. |
| BSSID | Identificador del conjunto básico; en la práctica, la MAC de la radio del punto de acceso. |
| RSN | Conjunto de capacidades de seguridad que anuncia la red. |
| EAPOL | Tramas que transportan el handshake de WPA. |
| Radiotap | Cabecera que añade el controlador con metadatos de recepción. |
| PMF | Protección de las tramas de gestión (802.11w). |
| WIDS / WIPS | Detección y prevención de intrusiones inalámbricas. |
| Gemelo malvado | Punto de acceso que imita a uno legítimo para atraer clientes. |

## Fuentes

- IEEE 802.11 y enmienda 802.11w, tramas de gestión protegidas.
- Documentación de Wireshark para filtros de visualización y de tcpdump para la sintaxis BPF.
- Documentación de Aircrack-ng para `airodump-ng`.
