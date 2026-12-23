# La última frecuencia · Guía de continuidad V3

**Referencia interna para el prototipo desde el 23 de diciembre de 2026. Contiene el desenlace.** La [historia V3](docs/la-última-frecuencia-versión-3-0.md) pasa a ser la referencia narrativa para el desarrollo. La [lista de audios V3](docs/lista-de-audios---la-última-frecuencia-v3.md) propone el orden y la interpretación de las grabaciones. El [plan narrativo](docs/CHAPTER1_NARRATIVE_PLAN.md) identifica las decisiones de adaptación que hay que probar. La [implementación R2d](docs/CHAPTER1_IMPLEMENTATION.md) aún refleja el guion anterior.

## Reglas para el nuevo recorrido

1. El transmisor del padre envía desde el laboratorio hacia el futuro. La radio común del estudio recibe en 88,7 MHz. El avisador del taller deriva el llamado al celular. Las cintas 03 y 05 son registros locales.
2. Mara preparó los mensajes herida, antes de morir. Puede anticipar un recorrido probable. No observa a Brian ni puede contestarle, transmitir desde su futuro o provocar fenómenos a voluntad.
3. Elena intentó avisar a Brian del embarazo. Los padres de Brian interceptaron las cartas y falsificaron la respuesta. Mara descubrió el engaño y aun así culpó a Brian. Diferenciar lo que cree cada uno de lo que prueban los documentos.
4. El pedido de auxilio debe resultar creíble. Al principio, Brian ignora que tiene una hija. Reservar el nombre hasta la pelea grabada, la falsificación para las pruebas del laboratorio y la confirmación del vínculo para el desenlace. Cuidar también subtítulos, transcripciones, objetivos, menú y textos públicos.
5. El episodio resuelve la suerte de los padres y la identidad de la voz. La pregunta que queda es cómo convive Brian con lo que acaba de saber. Mantener el voseo argentino y la continuidad de la voz entre dispositivos.

Para nuevas escenas, revisar primero qué sabe Brian, qué pudo grabar cada persona y por qué medio llega la información. Registrar cualquier desviación del relato como propuesta en el plan narrativo antes de producirla. El [roadmap](docs/EPISODE_1_ROADMAP.md) establece el orden de trabajo.

---

<details>
<summary>Archivo histórico · Biblia 1.0 completa. Sus reglas, instrucciones y preguntas abiertas quedan reemplazadas para V3.</summary>

# LA ÚLTIMA FRECUENCIA
## Biblia narrativa y guía de continuidad

> **Documento de referencia principal para la historia, los personajes y las reglas del misterio.**
>
> Cualquier persona o agente que escriba diálogos, documentos, grabaciones, escenas, eventos o contenido narrativo para el juego debe consultar este archivo antes de hacerlo.

**Estado:** canon narrativo de trabajo  
**Versión:** 1.0  
**Proyecto:** La Última Frecuencia  
**Protagonista:** Brian  
**Género:** terror psicológico / misterio sobrenatural con ciencia ficción temporal  
**Perspectiva:** primera persona  

---

# 1. Propósito y autoridad del documento

Este archivo concentra la continuidad narrativa de *La Última Frecuencia*. Su objetivo es evitar contradicciones entre capítulos y servir como contexto permanente para desarrolladores, escritores y agentes de IA que trabajen en el repositorio.

Debe utilizarse como **fuente de verdad narrativa**. No es una lista de ideas intercambiables: contiene hechos establecidos, decisiones de diseño narrativo adoptadas y preguntas que todavía deben permanecer abiertas.

## 1.1. Cómo interpretar las decisiones

El documento distingue tres niveles:

- **Canon establecido:** hechos centrales que no deben modificarse sin una decisión explícita de dirección narrativa.
- **Canon de trabajo:** explicaciones y recursos narrativos adoptados como dirección principal. Pueden terminar de definirse, pero no deben contradecirse ni reemplazarse unilateralmente durante una implementación.
- **Pendiente de definición:** información que todavía no tiene respuesta. Los agentes deben preservar estas incógnitas, no completarlas inventando explicaciones.

Ante cualquier conflicto, respetar este orden:

1. Canon establecido.
2. Canon de trabajo.
3. Decisiones específicas documentadas para cada capítulo.
4. Implementación técnica existente, siempre que no contradiga la historia.

Una limitación técnica no autoriza a cambiar la trama. Si una implementación exige una decisión narrativa, documentar el conflicto y proponer alternativas antes de alterar el canon.

## 1.2. Regla de confidencialidad narrativa

Este documento contiene el desenlace completo. Es información para el equipo de desarrollo, no para el protagonista ni para el jugador al comienzo del juego.

No trasladar automáticamente el contenido de esta biblia a diálogos, documentos encontrados, subtítulos, nombres de recursos visibles o interfaces.

---

# 2. Identidad de la historia

## 2.1. Premisa

Brian recibe un mensaje de una mujer desconocida que le pide regresar a la casa de sus padres. El mensaje sugiere que algo ocurrió allí y que hay algo que él necesita encontrar.

Brian vuelve. La casa está deshabitada. Sus padres no están y no hay una explicación clara de lo sucedido. Los objetos permanecen en su sitio, como si la vida se hubiera interrumpido sin aviso.

La casa está a oscuras. Después de recuperar la corriente con un fusible, una radio escondida en el estudio se enciende y transmite una advertencia:

> **«No deberías haber vuelto»**.

El receptor está sintonizado en una frecuencia que no corresponde a ninguna emisora conocida. A medida que Brian explora la casa, encuentra indicios de que sus padres investigaban esa señal y de que las transmisiones parecen responder, recordar y hablar desde momentos que no coinciden con el presente.

El misterio parece tratar sobre los padres de Brian, la casa y un experimento que salió mal.

Esa explicación es incompleta.

La mujer que envió el mensaje es, en realidad, la hija de Brian. Brian nunca supo que tenía una hija y nunca llegó a conocerla. Ella murió antes de que pudieran encontrarse. El mensaje que lo llevó de regreso fue emitido por ella mientras todavía vivía y llegó a Brian a través de la anomalía temporal de la frecuencia.

La historia es, en el fondo, el intento imposible de una hija de establecer contacto con un padre que jamás supo de su existencia.

## 2.2. Logline

Al regresar a la casa deshabitada de sus padres tras recibir un mensaje de una desconocida, Brian descubre una frecuencia de radio capaz de conectar distintos momentos en el tiempo. Mientras reconstruye una investigación familiar inconclusa, escucha voces que parecen conocerlo y descubre que el verdadero motivo de su regreso es mucho más íntimo de lo que podía imaginar: la persona que lo llamó era su hija fallecida, a quien nunca tuvo la oportunidad de conocer.

## 2.3. El corazón emocional

*La Última Frecuencia* no es solamente una historia sobre una radio anómala o una casa embrujada. Es una historia sobre el vínculo entre dos personas que debieron conocerse y no pudieron hacerlo.

La frecuencia es el mecanismo del misterio; la relación entre Brian y su hija es su núcleo emocional.

La revelación final debe producir simultáneamente:

- sorpresa, porque cambia la interpretación de los acontecimientos anteriores;
- reconocimiento, porque las pistas estaban presentes desde el principio;
- pérdida, porque el contacto llega demasiado tarde para que exista una vida compartida;
- cierta intimidad, porque la hija no busca necesariamente salvar el mundo: quiere llegar hasta su padre.

El desenlace no debe reducirse a una explicación técnica de la anomalía. La explicación del canal importa porque hace posible la historia emocional.

---

# 3. Canon central: hechos que no deben cambiar

1. El protagonista se llama **Brian**.
2. Brian regresa a la casa de sus padres después de recibir un mensaje de una fuente desconocida.
3. El mensaje original es emitido por una mujer que Brian no reconoce.
4. La mujer sugiere que algo ocurrió en la casa de los padres de Brian y que él debe regresar para encontrar algo.
5. Al regresar, Brian encuentra la casa deshabitada y comienza a investigar.
6. En la casa hay una radio sintonizada en una frecuencia que no corresponde a ninguna emisora convencional.
7. La primera advertencia que escucha es: **«No deberías haber vuelto»**.
8. Los padres de Brian investigaron la frecuencia y dejaron rastros de esa investigación en la casa.
9. La frecuencia es el eje del misterio y permite comunicaciones de audio entre distintos momentos temporales.
10. La mujer que envió el mensaje original es la hija de Brian.
11. Brian nunca supo que tenía una hija y nunca llegó a conocerla.
12. La hija murió antes de que Brian pudiera conocerla.
13. La hija emitió el mensaje original mientras todavía estaba viva. La anomalía hizo que Brian lo recibiera en otro momento, después de su muerte.
14. La identidad y el vínculo de la mujer deben permanecer ocultos hasta el desenlace final del juego.
15. La revelación final debe dar un nuevo significado a frases, sonidos y misterios presentados desde el primer capítulo.

---

# 4. Personajes

## 4.1. Brian — protagonista

**Rol:** protagonista jugable.  
**Punto de vista:** primera persona.  
**Conocimiento al inicio:** sabe que sus padres están vinculados con el mensaje recibido, pero desconoce qué ocurrió en la casa y quién lo contactó.

### Situación inicial

Brian recibe un mensaje inesperado de una mujer desconocida. Ella lo llama por su nombre y le pide que vuelva a la casa de sus padres. La comunicación es breve y no permite identificar a la remitente.

Brian decide regresar porque el mensaje sugiere que algo ocurrió con sus padres y que hay algo importante que debe encontrar.

### Personalidad y actuación

La personalidad detallada de Brian todavía debe definirse. Hasta entonces:

- mantener una reacción humana, contenida y creíble;
- evitar que actúe como un investigador profesional si la historia no lo establece;
- transmitir desconcierto, inquietud y curiosidad mediante pausas, respiración y observación;
- no hacer que comprenda el fenómeno antes que el jugador;
- no darle recuerdos, conocimientos o intuiciones sobre una hija que nunca supo que existía.

### Arco dramático

Brian comienza buscando respuestas sobre sus padres. Gradualmente descubre que la investigación familiar está conectada con una anomalía temporal. El recorrido lo conduce hacia una verdad personal que nunca habría podido anticipar: alguien intentó comunicarse con él porque era su hija.

El arco debe pasar de la investigación externa a una revelación íntima. Brian no estaba buscando a su hija; estaba siendo buscado por ella.

## 4.2. Mara — la mujer desconocida / hija de Brian

**Rol:** remitente del mensaje original y figura central del misterio.  
**Nombre:** Mara. El nombre no debe ser revelado al jugador ni a Brian antes del desenlace.  
**Identidad para el jugador al comienzo:** desconocida.  
**Identidad para Brian:** desconocida.  
**Identidad real:** hija de Brian.

### Verdad biográfica

Mara es la hija de Brian. Brian nunca supo que ella existía y no llegó a conocerla. Mara murió antes de que ambos pudieran encontrarse.

Mara llegó a conocer la existencia de Brian y, en algún momento de su vida, consiguió información que le permitió investigar la casa de sus abuelos y la frecuencia anómala.

La forma exacta en que descubrió quién era Brian, cómo accedió a la investigación y cuáles fueron las circunstancias de su muerte permanecen pendientes de definición.

### Motivación

Su motivación emocional principal es establecer contacto con su padre. No busca simplemente advertirle sobre un peligro: quiere llegar hasta él y, de algún modo, conocerlo.

El mensaje inicial utiliza la casa de los padres de Brian como motivo concreto para atraerlo hacia el lugar donde puede encontrar rastros de la frecuencia.

No presentar a Mara como una entidad maligna, un monstruo ni una voz que intenta engañar a Brian por crueldad. Su comunicación puede resultar inquietante por las condiciones del canal, pero su motivación es humana.

### Voz y caracterización

- La voz debe sentirse humana, reconocible y emocionalmente contenida.
- Debe conservar una identidad acústica consistente a lo largo del juego.
- No distorsionarla hasta volverla irreconocible cada vez que aparece.
- La interpretación no debe anunciar que es una hija, una niña ni una familiar.
- No introducir datos biográficos que permitan deducir su identidad antes del final.
- La familiaridad de su voz debe adquirir sentido retrospectivamente, no por pistas obvias sobre parentesco.

### Regla de revelación

El nombre Mara, su historia personal y su vínculo con Brian no deben aparecer explícitamente ante el jugador hasta la revelación final. En escenas y recursos previos utilizar identificadores neutros, por ejemplo `unknown_female_voice`, `female_transmission_01` o equivalentes.

## 4.3. Los padres de Brian

**Rol:** investigadores originales de la frecuencia y responsables de los rastros que Brian encuentra en la casa.  
**Nombres:** pendientes de definición.

### Función narrativa

Los padres de Brian descubrieron o investigaron el fenómeno de la frecuencia. Su casa y el equipamiento que instalaron allí constituyen el principal punto de acceso que Brian encontrará.

Sus anotaciones y experimentos permiten comprender gradualmente que:

- la señal no es una emisora normal;
- las transmisiones pueden responder;
- el orden de los mensajes no coincide necesariamente con el orden temporal esperado;
- las voces recibidas pueden pertenecer a personas reales en otros momentos;
- el fenómeno no está completamente controlado.

### Lo que no debe asumirse

Todavía no está definido:

- si ambos padres participaron por igual en la investigación;
- qué sabía cada uno sobre el fenómeno;
- qué ocurrió exactamente con ellos;
- si murieron, desaparecieron, huyeron o quedaron afectados por el experimento;
- si conocían la existencia de Mara;
- si llegaron a recibir mensajes de Brian desde otro momento.

No resolver ninguna de estas cuestiones por conveniencia de una escena.

---

# 5. El canal de comunicación: la última frecuencia

## 5.1. Principio fundamental

La frecuencia no conecta lugares distantes: **conecta momentos distintos**.

Es un fenómeno de comunicación temporal. Permite transmitir y recibir fragmentos de audio entre distintos puntos de una misma continuidad temporal, sin que el emisor y el receptor tengan que estar viviendo el mismo momento.

La radio no está sintonizando una emisora clandestina ni recibiendo necesariamente una transmisión del más allá. Está captando una señal emitida desde otro momento.

## 5.2. Reglas de funcionamiento

Estas reglas constituyen el modelo narrativo de trabajo. Todas las escenas futuras deben respetarlas salvo revisión explícita de la biblia.

### Regla 1 — La casa funciona como punto de anclaje

La casa de los padres de Brian está asociada al fenómeno. Los padres investigaron la señal y montaron equipamiento para detectarla, amplificarla o estabilizarla.

El equipo del estudio y el espacio oculto bajo la casa están relacionados con esa investigación.

La casa no tiene por qué ser el único punto donde existe el fenómeno, pero es el punto de acceso relevante para esta historia.

### Regla 2 — La transmisión cruza el tiempo

Una señal puede ser emitida en un momento y recibida en otro. El orden en que el jugador escucha las transmisiones no tiene por qué coincidir con el orden en que fueron emitidas.

Un mensaje recibido al principio del juego puede haber sido emitido mucho después de los acontecimientos que el jugador está presenciando.

### Regla 3 — El canal transporta audio

La frecuencia transmite sonido: voces, conversaciones, ruidos y grabaciones.

No permite transportar objetos ni establecer contacto visual. No utilizarla como un portal físico ni como una explicación universal para cualquier fenómeno sobrenatural.

### Regla 4 — La conexión es inestable y parcialmente impredecible

Los investigadores pueden detectar, sintonizar o influir en la señal, pero no controlan por completo el momento de destino ni la recepción.

Las transmisiones pueden llegar fragmentadas, mezcladas, con interferencias o fuera de secuencia.

La imprevisibilidad debe tener límites narrativos. No usarla para justificar cualquier contradicción: cada anomalía debe responder a una regla o tener una explicación que pueda descubrirse.

### Regla 5 — Las voces son de personas reales

La frecuencia no inventa voces ni imita personas para asustar al protagonista. Las voces corresponden a personas reales en otros momentos temporales.

Una grabación puede sonar extraña por la degradación de la señal, pero eso no significa que el emisor sea una entidad que suplanta a alguien.

### Regla 6 — Puede existir una transmisión de retorno

El canal permite que Brian intente transmitir. Una comunicación de retorno puede llegar a otro momento y formar parte de la cadena de acontecimientos que el jugador ya escuchó.

La posibilidad de una comunicación bidireccional no implica que Brian pueda elegir libremente el destino temporal de su mensaje.

### Regla 7 — La anomalía no equivale a viajar en el tiempo

Los personajes no viajan físicamente al pasado ni al futuro. La conexión afecta a la información sonora, no al desplazamiento físico de personas u objetos.

## 5.3. Qué significa que la frecuencia «responda»

La frase de los documentos de los padres:

> **«No es una emisora. Está respondiendo.»**

no significa necesariamente que la frecuencia tenga conciencia propia.

Puede significar que los mensajes recibidos son respuestas emitidas por personas en otros momentos, aunque la relación entre pregunta y respuesta no sea evidente para quien escucha.

Evitar convertir la frecuencia en un personaje omnisciente. El misterio surge de la comunicación temporal y de la información incompleta, no de una entidad que sabe todo.

## 5.4. Límites que protegen el misterio

No establecer todavía una cifra exacta de frecuencia, una ecuación física definitiva ni una explicación científica exhaustiva. La historia necesita consistencia interna, no una simulación de física teórica.

No resolver las limitaciones del canal con excepciones improvisadas. Si una escena necesita una nueva capacidad, primero debe actualizarse esta sección y comprobar cómo afecta a lo ya narrado.

---

# 6. Cronología narrativa

La cronología debe distinguir el orden real de los acontecimientos del orden en que Brian y el jugador los descubren.

## 6.1. Orden real: esquema provisional

1. Los padres de Brian descubren o comienzan a investigar una señal anómala.
2. La investigación se desarrolla en la casa y se instala equipamiento asociado a la frecuencia.
3. Ocurren acontecimientos relacionados con la anomalía. El destino de los padres todavía no está definido.
4. Mara nace y, en algún momento posterior, descubre la existencia de Brian. La cronología exacta y las circunstancias están pendientes.
5. Mara investiga o encuentra información sobre la frecuencia y la conexión con la casa.
6. Antes de morir, Mara emite un mensaje destinado a Brian.
7. Mara muere antes de que Brian llegue a conocerla.
8. Por el comportamiento temporal del canal, el mensaje de Mara llega a Brian en el momento en que comienza el juego.
9. Brian recibe el mensaje y regresa a la casa de sus padres.
10. Durante el juego, Brian descubre la investigación y la verdadera naturaleza del contacto.
11. En algún momento de la historia, Brian puede transmitir un mensaje hacia otro punto temporal. La relación exacta entre esa transmisión y los mensajes iniciales debe cerrarse al diseñar el desenlace.

Esta cronología es intencionalmente incompleta. No inventar fechas ni edades hasta que se definan.

## 6.2. Orden de descubrimiento del jugador

El jugador debería descubrir la información en este orden general:

1. Una desconocida contactó a Brian y lo hizo volver.
2. La casa está vacía y algo no encaja.
3. Los padres investigaban una frecuencia anómala.
4. La radio recibe voces y mensajes que parecen conocer a Brian.
5. Las transmisiones no siguen el orden temporal normal.
6. La señal permite comunicación entre distintos momentos.
7. Algunas advertencias y mensajes pueden proceder del propio Brian desde otro momento.
8. La mujer del mensaje original era la hija de Brian.
9. Mara murió antes de que Brian pudiera conocerla y el contacto fue su intento de llegar hasta él.

No adelantar información de etapas posteriores para acelerar la exposición.

---

# 7. Misterios, pistas y revelaciones

## 7.1. Misterio inicial: ¿qué ocurrió en la casa?

Es la pregunta que impulsa el primer capítulo.

El jugador debe creer que la historia se centra en los padres de Brian y en la desaparición o interrupción de su vida cotidiana.

La casa debe ofrecer pruebas de una investigación, pero no una explicación completa.

## 7.2. Segundo misterio: ¿quién está hablando?

Las voces parecen conocer a Brian, pero no se identifican.

El jugador debe considerar distintas posibilidades sin que el juego confirme prematuramente ninguna:

- alguien que estuvo en la casa;
- una persona involucrada en la investigación de los padres;
- una transmisión grabada en otro momento;
- una comunicación que todavía no ocurrió desde el punto de vista de Brian.

La posibilidad de una comunicación temporal debe hacerse cada vez más plausible, pero no explicarse de una sola vez.

## 7.3. Tercer misterio: ¿qué es la frecuencia?

El jugador descubre progresivamente que la señal conecta distintos momentos.

La revelación del mecanismo debe preceder a la revelación de la identidad de Mara. El jugador puede comprender cómo funciona el canal sin entender todavía quién lo contactó ni por qué.

## 7.4. Revelación final: ¿quién envió el mensaje?

La persona que envió el mensaje original es Mara, la hija de Brian.

Ella lo emitió mientras estaba viva. Brian lo recibió después de su muerte debido a la anomalía temporal.

Brian nunca supo que tenía una hija y nunca tuvo la oportunidad de conocerla.

La revelación debe reinterpretar el propósito del mensaje original. Lo que parecía una advertencia sobre los padres era también —y en el fondo, principalmente— un intento de llegar hasta su padre.

## 7.5. Cómo revelar la identidad

La revelación debe apoyarse en reconocimiento y recontextualización, no solamente en una explicación verbal.

Recursos posibles:

- reproducir nuevamente el mensaje original con contexto nuevo;
- reconocer la misma voz en una transmisión más clara;
- encontrar una prueba documental que confirme el vínculo;
- conectar una fecha, un nombre o un registro que antes parecía irrelevante;
- permitir que Brian comprenda quién le habló antes de explicárselo completamente al jugador.

La escena definitiva y la prueba concreta todavía deben diseñarse. No incluir pistas tempranas demasiado explícitas, como documentos que mencionen una hija desconocida, registros de embarazo o una partida de nacimiento visible desde el primer capítulo.

---

# 8. Frases y su doble significado

Las frases del primer capítulo deben funcionar en dos niveles: un significado inmediato, comprensible durante la primera partida, y otro significado retrospectivo que aparezca después de conocer la verdad.

| Frase / elemento | Interpretación inicial | Relectura posterior prevista |
|---|---|---|
| «Brian, necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar». | Una desconocida advierte a Brian sobre un problema familiar. | Es el mensaje de Mara intentando llevar a su padre al lugar donde puede establecer contacto con ella y descubrir la verdad. |
| «No deberías haber vuelto». | Una amenaza o una advertencia de origen desconocido. | **Hipótesis narrativa prioritaria:** puede ser Brian desde un momento posterior, enviando una advertencia hacia su propio pasado. Esta atribución debe confirmarse al diseñar el desenlace. |
| «No es una emisora. Está respondiendo». | Los padres encontraron un fenómeno de radio inexplicable. | Las respuestas pueden provenir de personas que transmiten desde otros momentos, no de una conciencia dentro de la radio. |
| «Si escuchás una voz conocida, no respondas». | Advertencia ante una presencia que puede engañar al jugador. | Responder puede generar una transmisión de retorno y alterar o completar una cadena causal. El motivo exacto debe resolverse en la trama. |
| «La transmisión todavía no ocurrió». | Una anotación absurda o una prueba de que el experimento falló. | El orden de recepción y emisión no coincide. Una transmisión puede recibirse antes de ser emitida desde el punto de vista del receptor. |
| «No abras la puerta». | Una advertencia literal sobre una puerta o un acceso de la casa. | Puede aludir al acceso físico al equipo subterráneo y, en un segundo nivel, a activar o profundizar la conexión. No decidir un significado definitivo sin resolver la escena. |
| Tres golpes. | Alguien golpea desde una habitación cerrada o detrás de una pared. | **Posibilidad de diseño:** pueden ser un patrón sonoro usado para establecer contacto o una señal reconocible entre momentos. No tratarlos como código confirmado hasta que la historia lo establezca. |

**Importante:** la interpretación retrospectiva no debe ser necesariamente conocida por el jugador durante el capítulo 1. Tampoco debe exponerse toda en una sola explicación final: cada frase debe encontrar su sentido cuando la historia esté preparada para revelarlo.

---

# 9. El primer capítulo: función narrativa y continuidad

## Título de trabajo

**Capítulo 1 — La casa todavía escucha**

## Objetivo dramático

Presentar a Brian, la casa y la frecuencia. Instalar la hipótesis de que algo ocurrió con los padres y que ellos investigaban una señal extraña. Cerrar el capítulo con una prueba de que la transmisión conoce a Brian y con el descubrimiento de un acceso oculto.

El capítulo no debe revelar la identidad de Mara ni el vínculo entre ella y Brian.

## Secuencia general

### 0. El mensaje original

> «Brian... necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar. Y si escuchás mi voz ahí adentro...»

La comunicación se corta. Si se omite el mensaje, Brian recuerda el motivo de su regreso al entrar en la casa. La continuación propuesta para la mejora 5, «no me contestes», queda reservada para la revisión del sótano.

### 1. La casa a oscuras

Brian llega a la casa deshabitada sin electricidad. Puede reconocer las llaves de ambos padres junto a la entrada y encontrar la mesa puesta para dos en la cocina. Son indicios de una interrupción. No confirman qué ocurrió ni cuándo.

La entrada y la cocina comparten un cuarto de herramientas. En el armario, Brian encuentra la linterna apagada a la vista y el fusible de repuesto más abajo, en una bandeja. Al instalarlo en el tablero de la cocina vuelve la corriente.

### 2. La primera transmisión

La radio del estudio se enciende sola.

> «No deberías haber vuelto.»

Brian puede haber visitado el estudio a oscuras. En ese caso ya reconoce la letra de sus padres y la ubicación del receptor.

### 3. El cuaderno y la segunda transmisión

Al leer el cuaderno, Brian distingue dos caligrafías. Sus padres registraron la misma señal en fechas distintas a las 03:17. Ambas entradas señalan 88,7 MHz. En esta versión la lectura habilita el dial. La sintonía libre se evaluará en la mejora 2.

> «Brian... en el pasillo todavía está la foto de ustedes tres. Mirá detrás del marco.»

### 4. Las fotografías

En el pasillo hay una foto familiar y otra de Brian sentado en un banco junto al río. En las dos, alguien dibujó una figura a su lado con tinta azul. Brian recuerda haber estado solo en el banco. Compararlas es opcional. Después de escuchar la transmisión, puede desplazar el marco familiar para descubrir un botón. Al pulsarlo, se abre el panel. La voz conoce a Brian y su casa. El jugador todavía desconoce cómo.

### 5. El acceso oculto

La escalera conduce a un espacio oculto relacionado con el equipamiento de radio de sus padres.

Una nota dice:

> «Ya no podemos apagarla».

Desde abajo se escucha:

> «Brian...»
>
> «¿Estás ahí?»

Brian se acerca a la escalera descendente. La radio del estudio vuelve a emitir:

> **«No deberías haber vuelto»**.

La voz parece estar detrás de Brian. Corte a negro.

**FIN DEL CAPÍTULO 1**

## Resultado esperado

El jugador termina con preguntas concretas:

- ¿Dónde están los padres de Brian?
- ¿Qué investigaban?
- ¿Quién le habla por la radio?
- ¿Por qué la señal conoce su nombre?
- ¿Qué hay debajo de la casa?
- ¿Por qué alguien le advierte que no abra la puerta?

No debe terminar preguntándose si Brian tiene una hija. Esa posibilidad no debe estar disponible todavía.

---

# 10. Dirección de tono y puesta en escena

## 10.1. Terror

El terror debe surgir de la incertidumbre, la exploración, la escucha y los cambios sutiles en espacios familiares.

Priorizar:

- silencio y pausas;
- sonidos con una ubicación difícil de determinar;
- pequeñas anomalías ambientales;
- interferencias que aparecen de forma significativa;
- objetos cotidianos que adquieren un sentido extraño;
- espacios que parecen haber cambiado cuando Brian no miraba.

Evitar:

- sustos constantes;
- monstruos o enemigos introducidos solo para mantener acción;
- explicaciones sobrenaturales genéricas;
- diálogos que describen lo que el jugador acaba de ver;
- documentos extensos que sustituyan la exploración.

## 10.2. Voz y diálogo

Los diálogos deben ser breves y naturales. Las voces pueden comunicar emociones contradictorias, pero no deben explicar la mitología de manera directa.

La voz de Mara debe conservar continuidad interpretativa. La distorsión pertenece al canal, no a su identidad.

## 10.3. Audio como narrativa

El sonido es una fuente de información y una mecánica del juego. Cada patrón sonoro recurrente debe tener un propósito o una posible relectura.

No usar ruido de radio aleatorio como decoración cuando pueda confundirse con una pista narrativa.

## 10.4. Estética

El juego tiene perspectiva en primera persona y una dirección retro. La casa debe sentirse como una vivienda real, con una historia familiar, no como un decorado de terror genérico.

La linterna es una herramienta importante de exploración. La oscuridad debe generar tensión sin impedir la navegación.

---

# 11. Pistas justas y protección del giro

La revelación final debe sentirse inesperada, pero legítima. Al volver a jugar, el jugador debe poder reconocer que la historia nunca mintió: simplemente ocultó información que todavía no podía interpretar.

## 11.1. Sí hacer

- Repetir patrones de audio con pequeñas variaciones significativas.
- Mantener consistente la voz de Mara.
- Presentar fechas o registros fuera de orden, sin explicar su significado.
- Hacer que las transmisiones respondan a eventos que Brian todavía no vivió.
- Usar objetos y documentos de los padres para construir la explicación del canal.
- Permitir que una frase cambie de significado a medida que se descubre información.
- Reproducir o evocar el mensaje original cerca del final para que el jugador reconozca la voz.

## 11.2. No hacer

- Mencionar explícitamente que Brian tuvo una hija antes del desenlace.
- Introducir diálogos sobre una hija perdida, un embarazo oculto o un vínculo paterno desconocido.
- Dar a Mara una voz deliberadamente infantil para que el jugador deduzca su edad o relación.
- Hacer que Brian reconozca la voz como alguien de su familia.
- Nombrar a Mara en documentos o interfaces visibles antes de la revelación.
- Resolver toda la anomalía mediante una nota explicativa.
- Convertir a la frecuencia en una entidad malvada con poderes ilimitados.
- Contradecir las reglas temporales para producir un susto o un giro fácil.

---

# 12. Preguntas abiertas que deben permanecer abiertas

Estas decisiones todavía no están cerradas. Los agentes no deben inventar respuestas ni tratarlas como canon.

## Personajes y pasado

- ¿Qué edad tenía Mara al morir?
- ¿Cuándo y cómo descubrió que Brian era su padre?
- ¿Quién fue la madre de Mara y qué sabía sobre Brian?
- ¿Por qué Brian nunca supo que tenía una hija?
- ¿Cómo murió Mara y qué relación, si alguna, tiene su muerte con la frecuencia?
- ¿Cómo se llaman los padres de Brian?
- ¿Qué sabían los padres sobre Mara o sobre la futura comunicación?

## La casa y la investigación

- ¿Qué acontecimiento concreto hizo que la casa quedara deshabitada?
- ¿Qué ocurrió con los padres de Brian?
- ¿La casa es el único punto de anclaje o solo el más estable?
- ¿Qué hay exactamente debajo de la casa?
- ¿Cuál fue el último experimento de los padres?
- ¿Intentaron cerrar el canal, estabilizarlo o comunicarse con alguien?

## Reglas temporales

- ¿Qué determina el momento exacto en que se recibe una transmisión?
- ¿Puede alguien elegir el destino temporal o solo influir en él?
- ¿Qué costo o riesgo tiene transmitir?
- ¿Por qué algunas señales son claras y otras fragmentarias?
- ¿La comunicación de retorno permite formar bucles causales?
- ¿Qué consecuencias concretas tiene responder a una voz?

## Desenlace

- ¿Cómo confirma Brian la identidad de Mara?
- ¿Brian llega a responderle a Mara?
- ¿Mara llega a escuchar una respuesta de Brian?
- ¿El mensaje «No deberías haber vuelto» es efectivamente enviado por Brian desde el futuro?
- ¿Qué significa exactamente «No abras la puerta»?
- ¿Cómo se resuelve el destino de los padres?
- ¿El ciclo temporal queda cerrado, se rompe o permanece abierto?

Estas preguntas deben resolverse mediante diseño narrativo deliberado. Hasta entonces, preservar la ambigüedad.

---

# 13. Orientación para agentes de desarrollo y contenido

Todo agente que trabaje en el repositorio debe seguir estas instrucciones.

## Antes de crear contenido narrativo

1. Leer este documento completo o, como mínimo, las secciones relacionadas con la tarea.
2. Identificar si la escena ocurre antes o después de cada revelación.
3. Determinar qué sabe Brian en ese momento.
4. Determinar qué sabe el jugador en ese momento.
5. Comprobar que el diálogo, documento o evento no revele información fuera de tiempo.
6. Comprobar que las transmisiones respeten las reglas del canal.

## Al implementar diálogos, documentos y audios

- Separar el texto visible del jugador de los metadatos internos.
- Usar nombres neutros para voces no identificadas.
- No incluir el nombre interno de Mara en texto visible antes del final.
- Registrar la procedencia temporal de cada transmisión en metadatos internos cuando sea útil, pero no mostrarla al jugador.
- Mantener un registro de qué pistas ya fueron presentadas y qué revelaciones habilitan.
- Evitar duplicar explicaciones que el entorno ya comunica.

## Al proponer cambios de historia

Si una tarea requiere cambiar un hecho de esta biblia:

1. Explicar qué contradicción o necesidad motivó el cambio.
2. Indicar qué escenas, frases, documentos y personajes quedan afectados.
3. Proponer la actualización de este archivo.
4. No implementar el cambio como canon de manera silenciosa.

## Al finalizar una tarea

Informar:

- qué contenido narrativo nuevo se agregó;
- qué información conoce ahora el jugador;
- qué información conoce Brian;
- qué misterios siguen sin resolver;
- qué secciones de esta biblia deberían actualizarse, si corresponde.

---

# 14. Glosario

**La frecuencia / La Última Frecuencia:** fenómeno de comunicación sonora entre distintos momentos temporales. No es una emisora convencional.

**El canal:** nombre genérico para el mecanismo mediante el cual la señal conecta momentos distintos.

**Punto de anclaje:** lugar y equipamiento asociados a la recepción y estabilización de la señal. La casa de los padres de Brian es el punto de anclaje principal de la historia.

**Transmisión:** fragmento de audio emitido desde un momento y recibido en otro.

**Mara:** la mujer desconocida que contacta a Brian. Es su hija, aunque esa identidad se revela únicamente al final.

**Bucle causal:** cadena de acontecimientos en la que un mensaje recibido en un momento puede haber sido enviado desde otro momento posterior. La posible participación de Brian en el origen de la primera advertencia es una hipótesis narrativa prioritaria, todavía pendiente de confirmación definitiva.

---

# 15. Principio rector

Cada misterio debe tener una explicación coherente, pero el jugador no necesita conocerla inmediatamente.

Cada frase importante debe poder sostener dos lecturas: una que funcione en el momento en que se escucha y otra que se revele cuando el jugador comprenda la historia completa.

La frecuencia no debe ser un recurso para introducir sustos sin explicación. Es el mecanismo que conecta la trama, los personajes y el desenlace.

**La pregunta superficial es qué ocurrió en la casa de los padres de Brian. La pregunta verdadera es quién intentó comunicarse con él y por qué.**

La respuesta final es que una hija que nunca pudo conocer a su padre encontró una manera imposible de llegar hasta él.

</details>
