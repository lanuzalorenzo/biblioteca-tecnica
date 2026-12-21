# Acceso a redes inalámbricas vulnerables

Una puerta puede ceder por muchas razones: la llave está mal copiada, el bombín es de juguete o alguien la dejó abierta sin querer. En una red inalámbrica pasa lo mismo: el ataque cambia por completo según qué eslabón falle. Capturar tráfico enseña a mirar; acceder a una red vulnerable enseña a demostrar, y aquí se pasa de describir lo que se ve a obtener acceso real dentro del laboratorio. Todo se practica solo sobre radios simuladas o equipos propios de laboratorio; acceder a una red ajena sin autorización escrita es delito aunque esté abierta.

## Tres situaciones que no se atacan igual

- **Red abierta** (sin cifrado): no hay secreto que romper. El acceso es asociarse. El riesgo no está en la autenticación, sino en que el tráfico viaja sin cifrar y en lo que haya conectado detrás.
- **Cifrado roto por diseño** (WEP): no falla la contraseña escogida, falla el mecanismo. Se recupera la clave estática capturando tráfico suficiente.
- **Cifrado sólido con secreto débil o vía alternativa** (WPA2-Personal con contraseña corta o con WPS activado): el algoritmo no se rompe; cae la contraseña o una función auxiliar que evita usarla.

Un auditor identifica primero cuál es el eslabón débil antes de lanzar herramientas. El elemento RSN del beacon dice qué cifrado y autenticación anuncia la red; el handshake EAPOL de cuatro mensajes, que en [Detección de redes y captura de tráfico](deteccion-de-redes-y-captura.md) solo se observaba, aquí pasa a ser objeto de ataque.

## WEP: repetición de IV y reutilización del keystream

WEP fue el primer cifrado de 802.11 (1997). En 2001 ya existían ataques prácticos y hoy es un cifrado roto que no debería quedar en ninguna red. Su fallo es estructural: RC4 cifra cada trama combinando una clave estática con un vector de inicialización (IV) de solo 24 bits, que cambia en cada trama y viaja sin cifrar delante de ella.

Con 24 bits hay algo más de 16 millones de valores. En una red con tráfico moderado el espacio se agota y el IV se repite en horas o minutos. Cuando dos tramas distintas se cifran con el mismo IV y la misma clave, RC4 genera el mismo keystream para ambas; combinando esas parejas y aplicando técnicas estadísticas —los ataques de Fluhrer-Mantin-Shamir (2001), Korek y Tews-Weinmann-Pyshkin (PTW)— se recupera la clave estática completa a partir de suficientes IV distintos, sin probar contraseñas una a una.

La captura pasiva puede acelerarse con **inyección de paquetes**: se fabrican y reintroducen tramas para forzar al punto de acceso a responder con tráfico nuevo, lo que provoca más IV y, sobre todo, IV que se repiten. Esa vía exige una tarjeta capaz de inyectar y aun así solo sirve para acelerar una clave que sigue siendo recuperable escuchando; las suites históricas de auditoría Wi-Fi como Wifislax reunían inyección, captura WEP y ataque de diccionario contra WPA2 en un mismo entorno. La inyección no cambia el diagnóstico: WEP está roto por diseño.

**Defensa:** no hay parche que arregle WEP. Se elimina y se sustituye por WPA2-CCMP/AES o WPA3.

## WPA2-Personal: ataque fuera de línea contra el handshake

WPA2 no envía la contraseña por el aire. En el handshake EAPOL de cuatro mensajes, cliente y punto de acceso se demuestran posesión de la misma PMK derivando la PTK; durante el intercambio se produce material que permite, quien captura los cuatro mensajes, comprobar fuera de línea si una contraseña candidata es la correcta. También existe la captura del PMKID, un identificador que puede permitir el mismo ataque con una sola trama en algunos puntos de acceso. El detalle de los protocolos está en [Protocolos de seguridad Wi-Fi](protocolos-de-seguridad-wifi.md).

El ataque es **offline**: no deja rastro en la red mientras se ejecuta y no tiene límite de intentos del lado del punto de acceso. Se ensayan candidatas con diccionario, reglas de mutación, fuerza bruta o tablas; la derivación de clave usa PBKDF2 con 4096 iteraciones y el SSID como sal, lo que hace cada intento más lento que un hash común, pero no impide que una contraseña corta o predecible caiga.

Las **reglas de mutación** multiplican un diccionario sin ampliarlo a mano: probar la mayúscula inicial, cambiar letras por números o símbolos parecidos, añadir el año, un signo de exclamación o un punto final. Por eso una contraseña que parece compleja para una persona («Ejemplo2019!») cae en minutos. Las **tablas precalculadas** guardan el resultado de derivar muchas contraseñas con un SSID concreto, de modo que después el ataque es una búsqueda rápida. El SSID como sal hace que esas tablas solo sirvan para nombres muy comunes, como los de fábrica; cambiar el SSID no es una medida de seguridad real, solo invalida tablas hechas para el nombre por defecto. La defensa de verdad es una contraseña larga e impredecible, no un nombre de red poco común.

Herramientas habituales en el laboratorio: `hcxdumptool` para capturar handshake o PMKID y `hashcat` (modos 16800 para PMKID y 22000 para handshake) o `aircrack-ng` con diccionario. La fuerza bruta pura solo es viable en contraseñas muy cortas.

**Defensa:** contraseña larga e impredecible —al menos 16 caracteres y, preferiblemente, 20 o una frase de seis palabras aleatorias—, sin patrones adivinables, y migración a WPA3. La longitud y la imprevisibilidad son la barrera real: contra WPA2-PSK no hay más. La rotación de la clave está justificada si hubo exposición.

## WPS: la puerta trasera que anula la contraseña

WPS fue pensado para conectar dispositivos sin teclear la clave Wi-Fi; entrega la contraseña real de la red si se supera su comprobación. Su PIN de 8 cifras se verifica en dos mitades —las primeras 4 cifras y las últimas 3, con un dígito de control—, así que no exige 10⁸ intentos sino aproximadamente 10⁴ + 10³. Herramientas como `reaver` o `bully` explotan esa división. Además, algunas implementaciones generan el PIN con poca aleatoriedad y el ataque **Pixie Dust** lo obtiene sin fuerza bruta en un solo intercambio.

**Defensa:** desactivar WPS en el punto de acceso; si algún dispositivo lo necesita, actualizar el firmware y revisar la implementación. Un PIN débil no importa si el servicio no está encendido.

## WPA3 y lo que sí cambia

WPA3-Personal sustituye el PSK por SAE (*Simultaneous Authentication of Equals*), basado en el intercambio Dragonfly (RFC 7664). El ataque de diccionario offline deja de ser directo: cada intento exige interactuar en línea con el punto de acceso, que puede limitar o registrar intentos. No obstante, implementaciones con fallos (familia de vulnerabilidades Dragonblood) pueden permitir ataques de canal lateral o denegación de servicio si no están corregidas. La alternativa WPA2 empresarial (802.1X) también evita una clave compartida, pero no es magia: la seguridad depende de la configuración del servidor y de los certificados. El detalle está en [WPA3 y autenticación empresarial](wpa3-y-autenticacion-empresarial.md).

## Demostrar el acceso

Obtener la contraseña o asociarse no cierra la demostración. En el laboratorio, el acceso se documenta así:

1. Asociarse a la red con la clave obtenida (`wpa_supplicant` o el gestor de red).
2. Obtener dirección IP (`dhclient`) y comprobar conectividad con `ping`.
3. Inventariar lo que se ve desde dentro solo en la medida en que lo pida el alcance; revisar la red interna o los equipos ajenos queda fuera salvo autorización expresa.

Cada paso se captura y se anota en el cuaderno. El objetivo es probar el riesgo y redactar un hallazgo con recomendación, no «entrar por entrar».

## Defensa resumida por ataque

| Ataque | Prevención principal |
|---|---|
| WEP | Eliminar WEP; migrar a WPA2-CCMP/AES o WPA3 |
| Diccionario contra WPA2-PSK | Contraseña larga e impredecible; preferir WPA3; rotar si hubo exposición |
| WPS (fuerza bruta o Pixie Dust) | Desactivar WPS y actualizar firmware |
| Red abierta o mal segmentada | Separar invitados en VLAN aislada sin ruta a la red interna; portal cautivo si procede |

## Del acceso al hallazgo

El resultado no es la contraseña en pantalla, sino un hallazgo que se pueda revisar y corregir. El informe del hallazgo debe dejar claras cinco cosas: qué red se auditó —SSID, BSSID, canal y cifrado—, cómo se capturó la evidencia y con qué herramienta, qué demuestra el acceso real frente a la simple captura del handshake, por qué el ataque falló o no contra una contraseña robusta de control y qué recomendación concreta reduce el riesgo. Las capturas se numeran y se relacionan con cada paso del cuaderno; el diccionario usado se conserva como referencia, pero no se convierte en una lista de contraseñas reales. La forma de redactar el hallazgo y el informe se amplía en [Documentar un hallazgo](documentar-un-hallazgo.md) y en [Equipo rojo y azul, bastionado e informes](equipo-rojo-azul-bastionado-e-informes.md).

### Errores frecuentes

- Confundir capturar un handshake con haber accedido a la red: la asociación, la IP y el ping son la prueba del acceso.
- Decir que «WPA2 está roto» cuando lo que falla es una contraseña débil o una función auxiliar como WPS; el protocolo y la configuración son objetos distintos de diagnóstico.
- Probar diccionarios o herramientas contra redes que no se han montado en el laboratorio o para las que no hay autorización escrita.
- Interpretar `KEY FOUND!` sin comprobar que la clave encontrada pertenece a la red objetivo y sin documentar la vía usada.
- Omitir el contraste con la red de control o la limpieza de radios y capturas al terminar.

## Límites

Solo laboratorio aislado propio o autorización escrita. Las redes y los equipos que se citan en los ejemplos son ficticios; las técnicas descritas no autorizan a acceder a infraestructura ajena.

## Fuentes

- IEEE 802.11i; RFC 7664 (Dragonfly); documentación de `hcxdumptool`, `hashcat`, `aircrack-ng`, `reaver` y `bully`.
- WPA3 Specification (Wi-Fi Alliance) y avisos sobre Dragonblood.
