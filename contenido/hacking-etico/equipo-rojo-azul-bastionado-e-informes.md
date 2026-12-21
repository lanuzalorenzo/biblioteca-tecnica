# Equipo rojo y azul, bastionado e informes

Atacar y defender no son dos asignaturas distintas, sino dos preguntas sobre el mismo conocimiento: el equipo rojo pregunta cómo entraría; el equipo azul, cómo lo detectaría y cómo lo dificultaría. Esta nota no añade ataques nuevos: da la vuelta a lo aprendido en el bloque inalámbrico, ordena las defensas por ataque y enseña a comunicar los hallazgos en un informe que alguien pueda usar para decidir.

## Equipo rojo y equipo azul

El equipo rojo busca y demuestra debilidades dentro de un alcance autorizado. El equipo azul diseña controles, detecta intentos y responde. Los nombres tienen origen militar: los ejércitos distinguen las fuerzas que atacan de las que defienden, y la ciberseguridad adaptó esa división para organizar ejercicios y equipos. El contexto de enfoques y equipos de colores está en [Caja negra, gris y blanca](caja-negra-gris-y-blanca.md).

La idea que ordena todo es que **prevenir y detectar son cosas distintas**. Una medida de prevención impide el ataque; una de detección lo hace visible cuando ocurre. Ninguna sustituye a la otra.

Un ejemplo típico lo muestra. Sobre la red de una sucursal, el equipo rojo captura desde el aparcamiento y lanza 40 desautenticaciones en 10 minutos desde un dispositivo; después se lleva la captura y recupera la contraseña fuera de línea en otro equipo, sin tocar la red. El rojo ve todo lo que hace, porque controla sus herramientas; el azul solo ve el registro del punto de acceso y las tramas que llegan a la red, no el análisis posterior hecho en otro sitio. La comparación enseña a separar lo que deja rastro en la infraestructura de lo que no lo deja.

## Detección por ataque

| Ataque inalámbrico | Qué puede detectar el equipo azul | Límite real |
|---|---|---|
| WEP | Inventario periódico de beacons: un SSID con WEP sigue anunciándose | Solo señala una configuración obsoleta; no impide el ataque |
| Diccionario contra WPA2-PSK | Muy limitada: el ataque es offline y no genera tráfico en la red | Solo se detecta si se fuerza desautenticación para capturar el handshake; un WIDS ve desautenticaciones forzadas |
| WPS | Volumen anómalo de intentos de registro o bloqueos del servicio | Requiere registrar esos eventos en el punto de acceso; también se detecta una secuencia de MAC aleatorias consecutivas intentando el PIN |
| Red abierta o mal segmentada | El firewall o el switch registran saltos entre segmentos; VLAN sin rutas | La monitorización complementa la prevención; no corrige una segmentación mal hecha |
| UPnP activado en el router | No es un ataque por sí solo: registra aperturas de puertos solicitadas por dispositivos | Un dispositivo legítimo o un troyano ya instalado puede abrir puertos; por eso se desactiva salvo necesidad justificada |

En general, la monitorización es la red de seguridad para cuando la prevención falla o llega tarde. Un WIDS (sistema de detección de intrusiones inalámbrico) puede avisar de puntos de acceso no autorizados, desautenticaciones masivas o intentos contra WPS, pero no convierte un mal diseño en seguro: si la red solo usa WEP, el WIDS no lo arregla.

## Bastionado inalámbrico

Bastionar no es corregir una lista de fallos conocidos: es diseñar una configuración mínima desde cero y justificar cada excepción. Se organiza en cinco capas; cada una recoge varias de las comprobaciones prácticas de una red nueva o renovada:

1. **Cifrado y autenticación.** WPA3-SAE o, si hay que compatibilidad, WPA2-CCMP/AES; nunca TKIP ni WEP. PMF activado donde se pueda. Las redes abiertas se reservan a invitados con portal, aislamiento y, si es posible, OWE.
2. **Contraseña y funciones auxiliares.** Contraseña larga e impredecible —al menos 16 caracteres; preferiblemente 20 o una frase de seis palabras aleatorias—, sin patrones, y rotación solo si hay indicio o confirmación de exposición. WPS desactivado; UPnP del router desactivado salvo necesidad justificada; credenciales de administración cambiadas respecto a las de fábrica y únicas por dispositivo.
3. **Gestión del equipo.** Firmware actualizado y administración en una red separada de la corporativa y de la de invitados. El mismo criterio de mínimo privilegio se aplica a la red cableada: los puertos del switch que no se usan se apagan (`shutdown`) para que nadie se conecte a un enchufe libre.
4. **Segmentación.** Invitados, corporativa e IoT en segmentos distintos, sin rutas entre ellos salvo las reglas de tráfico mínimas estrictamente necesarias. Un invitado nunca debe poder alcanzar la red interna.
5. **Visibilidad, monitorización e inventario.** Lista de puntos de acceso legítimos con BSSID, SSID, canal y seguridad para distinguir altas no declaradas; detección inalámbrica (WIDS) y revisión periódica del aire frente a esa lista.

Cada excepción —un dispositivo antiguo que solo admite WPA2, un equipo que necesita UPnP— se documenta con su motivo y su fecha de revisión. El orden de las capas no es una escala de importancia: un fallo en segmentación puede hacer crítica una contraseña que en otra red sería suficiente. Las técnicas concretas contra cada eslabón están en [Acceso a redes inalámbricas vulnerables](acceso-a-redes-inalambricas-vulnerables.md).

## El informe de auditoría

El informe debe separar desde el principio el resumen para dirección del cuerpo técnico. El cuerpo tiene cinco secciones; la portada queda fuera de ellas y los anexos de evidencia son opcionales:

1. **Resumen ejecutivo** — extensión breve, en torno a media página y como máximo una página, sin tecnicismos: qué se encontró, cuántos hallazgos por severidad, qué riesgo tiene para el negocio y qué hay que hacer primero.
2. **Alcance y autorización** — redes, periodos y autorización recibida; qué queda fuera.
3. **Metodología** — herramientas con las que se trabajó y cómo se obtuvieron las evidencias.
4. **Hallazgos** — ordenados por severidad, cada uno con evidencia, impacto, probabilidad y recomendación concreta.
5. **Recomendaciones y conclusión** — medidas priorizadas y accionables, con responsable o plazo si se conoce, y una frase que sintetice el nivel de madurez y la revisión recomendada.

Si se añaden anexos (capturas, inventarios, cuaderno), no sustituyen a ninguna de las cinco secciones y se referencian desde los hallazgos. El resumen ejecutivo se escribe al final, cuando los hallazgos ya están cerrados y se sabe cuáles importan. Mezclar el nivel técnico del cuerpo en el resumen es uno de los errores más frecuentes: quien dirige no tiene por qué saber qué es un PMKID.

## Cómo se valora la severidad

La valoración cualitativa se hace a mano para obligar a justificar cada casilla. Cinco pasos:

1. **Escenario concreto y demostrado** — describir quién ataca, desde dónde y qué consigue. Sin escenario demostrado no hay hallazgo que valorar.
2. **Impacto** — alto, medio o bajo según lo que afecte a confidencialidad, integridad o disponibilidad; manda el nivel más alto de los tres. Criterios observables:
   - **Alto:** acceso a la red corporativa o a sistemas internos, credenciales o tráfico sensible, interrupción de un servicio crítico o filtrado de credenciales.
   - **Medio:** segmento aislado o datos no sensibles, pocos usuarios afectados, recuperación fácil.
   - **Bajo:** ningún recurso de la organización afectado, efecto limitado a quien se conecta, información ya pública o un punto de acceso aislado abierto.
3. **Probabilidad** — se razona con tres factores: habilidad y herramientas necesarias (herramientas públicas y tutoriales frente a un experto con herramientas a medida), tiempo y recursos (minutos u horas frente a semanas o recursos de la organización) y acceso o posición del atacante (desde fuera sin credenciales frente a presencia física o privilegios elevados). Los tres factores se ponderan en conjunto; no conviene reducirlos a una regla mecánica única.
4. **Matriz impacto × probabilidad** — impacto bajo nunca pasa de severidad baja; impacto alto nunca baja de media; severidad crítica solo con impacto alto y probabilidad alta.
5. **Ordenar y justificar** — ordenar hallazgos por severidad y escribir el razonamiento de cada nivel.

Ejemplos con una red ficticia:

| Hallazgo | Impacto | Probabilidad | Severidad |
|---|---|---|---|
| Punto de acceso no autorizado | Alto | Alta | Crítica |
| Contraseña débil en una red de sucursal | Alto | Alta | Crítica |
| Red de invitados abierta sin segmentar | Alto | Alta | Crítica |
| Red de invitados abierta correctamente segmentada | Bajo | Alta | Baja |
| Contraseña robusta en la red corporativa | — | — | Sin hallazgo; buena práctica a mantener |

El caso de la red de invitados muestra por qué no se valora un hallazgo aislado del contexto: la misma red abierta es crítica si comparte segmento con la interna y baja si está aislada. El de la contraseña robusta recuerda que un informe que solo enumera fallos da una imagen falsa de la seguridad; los controles que funcionan se citan como buena práctica.

Las recomendaciones se priorizan según el riesgo y se acompañan, cuando es posible, de un esfuerzo o coste estimado, para que la organización decida con información. También se tiene en cuenta el **apetito de riesgo** de la organización: cuánto riesgo está dispuesta a aceptar un negocio determinado, que puede ser distinto en una clínica que en una red de pruebas. CVSS complementa o sustituye este método cuando el cliente lo exige, con una puntuación de 0 a 10 basada en métricas parecidas; su funcionamiento está en [Severidad con CVSS](severidad-con-cvss.md). El razonamiento de los pasos 2 y 3 es el mismo que alimenta esas métricas; cambia el formato del resultado.

## Traducir un hallazgo para dirección

Un hallazgo técnico como «handshake WPA2 capturado y contraseña recuperada por diccionario» se comunica en cuatro frases: qué se encontró, cómo se demuestra, qué consecuencia tiene para el negocio y qué hay que cambiar. Sin siglas, sin nombres de herramientas y sin detalle de explotación en la capa ejecutiva.

## Límites

Las técnicas descritas solo valen en laboratorio aislado propio o con autorización escrita. El informe se redacta sobre evidencias propias; no se inventan hallazgos ni se valoran redes ajenas.

## Fuentes

- FIRST. *CVSS v3.1 / v4.0* como complemento estandarizado de valoración.
- NIST. *SP 800-115, Technical Guide to Information Security Testing and Assessment*.
