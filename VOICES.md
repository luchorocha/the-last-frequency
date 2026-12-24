# Voces y generación de audio

<a id="v3"></a>

## Voces de la demo 0.3.0

La demo reproduce los WAV sin conexión. Los perfiles de Qwen3-TTS Studio solo hacen falta para grabar otra toma. La carpeta [`assets/audio/v3/`](assets/audio/v3/) contiene nueve locuciones y una respiración. Las pistas anteriores que todavía usa Brian siguen en [`thoughts/`](assets/audio/thoughts/).

| Personaje | Perfil en Studio | Tomas nuevas |
|---|---|---|
| Brian | **Luciano** (antes Lucho) | Resumen al entrar y cinco pistas sobre el recorrido |
| Mujer del teléfono y de la radio | **Valentina** | Llamada del taller, pedido de auxilio 01 y orden 02 |

### Teléfono y receptor

La primera columna identifica el reloj que sigue cada subtítulo. La [cinemática](scripts/menu/intro_cinematic.gd) usa segundos desde el inicio del video. Los recursos [01](resources/transmissions/plea.tres) y [02](resources/transmissions/order.tres) cuentan desde el inicio de cada WAV. Las indicaciones entre corchetes solo aparecen en pantalla.

| Reloj | Inicio | Subtítulo |
|---|---:|---|
| Video | 9,000 s | [Llamada · Taller] Brian... ¿me escuchás? |
| Video | 11,609 s | Necesito ayuda. |
| Video | 12,944 s | Estoy en la casa de tus viejos. |
| Video | 14,647 s | Por favor, volvé. |
| `msg_01` | 0,000 s | [Radio · La voz de la llamada] Brian... estoy abajo. |
| `msg_01` | 2,295 s | Pasó algo horrible con tus viejos. |
| `msg_01` | 4,042 s | Me duele mucho, perdí sangre. |
| `msg_01` | 5,996 s | Por favor, bajá antes de que vuelva. |
| `msg_02` | 0,000 s | [Radio · 88,7 MHz] No llames a la policía todavía. |
| `msg_02` | 3,049 s | No van a llegar a tiempo. |
| `msg_02` | 4,640 s | En el pasillo, detrás del retrato de ustedes tres, |
| `msg_02` | 7,089 s | está el botón del panel. |
| `msg_02` | 9,037 s | Apurate, Brian. |

- **Celular** · [`phone.wav`](assets/audio/v3/phone.wav) dura 6,480 s. Omitir el viaje detiene la llamada y deja un solo resumen para el primer ingreso.
- **01** · [`plea.wav`](assets/audio/v3/plea.wav) dura 7,760 s. Suena al restablecer la corriente. Omitir el primer plano mantiene el audio. Si se interrumpe al salir al patio, vuelve a empezar al entrar.
- **02** · [`order.wav`](assets/audio/v3/order.wav) dura 10,560 s. Se elige en el estudio. Cerrar antes del final permite volver a intentarlo. Solo completar 02 habilita el movimiento del marco.

[RadioVoice](scripts/interactables/radio_voice.gd) avanza las frases según la posición del audio, incluso con Master silenciado. [RecordedMessage](scripts/interactables/recorded_message.gd) reúne esas mismas frases para la consulta de texto. `source_notes` queda reservado al equipo. Cada intento tiene su propio número y los mensajes completados se identifican por ID, aunque ambos usen 88,7 MHz.

### Brian · Luciano

| WAV en `v3/` | Duración | Cuándo se oye | Texto |
|---|---:|---|---|
| [`recap.wav`](assets/audio/v3/recap.wav) | 5,280 s | Primer ingreso tras omitir la intro | «Una mujer me llamó desde la casa de mis viejos. Me pidió que volviera. Necesita ayuda.» |
| [`spare_room.wav`](assets/audio/v3/spare_room.wav) | 4,960 s | Buscar el repuesto | «¿Y en el armario del cuarto de herramientas? Debería revisar el estante de abajo.» |
| [`study.wav`](assets/audio/v3/study.wav) | 4,720 s | Encontrar la escalera | «La radio está arriba, en el estudio de papá. La escalera está al fondo del pasillo.» |
| [`receiver.wav`](assets/audio/v3/receiver.wav) | 3,840 s | Examinar la luz del receptor | «Esa luz en la radio... parece que quedó otro mensaje.» |
| [`memory.wav`](assets/audio/v3/memory.wav) | 3,680 s | Revisar el mensaje pendiente | «Tengo que escuchar el mensaje que quedó en el receptor del escritorio.» |
| [`below.wav`](assets/audio/v3/below.wav) | 3,200 s | Seguir el cable del pasaje | «El cable sigue por la escalera. Tengo que encontrarla.» |

[ChapterHints](scripts/world/chapter_hints.gd) también reutiliza las siguientes pistas de `thoughts/`. Los nombres iguales en `v3/` corresponden a las tomas nuevas.

`button_hint.wav`, `frame.wav`, `kitchen.wav`, `parents.wav`, `photo.wav`, `power_hint.wav`, `return_home.wav`, `seen.wav`, `sound.wav`, `spare.wav`, `stairs.wav`, `switch.wav`.

[`breath.wav`](assets/audio/v3/breath.wav) es un recorte de 0,415 s de la inhalación de Luciano al comienzo de la toma original de `below.wav`. Se oye después de un crujido. La opción **Respiración** permite apagarlo sin modificar el movimiento de cámara. El relé del tablero usa `assets/audio/controls/dial.wav` a velocidad 0,72.

### Producción y comprobación

Las nueve locuciones se hicieron en español con `Qwen3-TTS-12Hz-1.7B-Base` y temperatura 0,75. Se exportaron en WAV PCM mono de 16 bits a 24 kHz, con objetivo de −18 LUFS y techo de −2 dBTP. Se aplicó un filtro de graves a 65 Hz a Brian y bandas de 230–4700 Hz al celular y 185–5200 Hz a la radio.

Al reemplazar una toma, conservá el original limpio. Revisá la duración y ajustá `CUES` en la intro o `caption_cues` en la transmisión. Guardá los `.wav.import` junto a los WAV. La caché `.godot/` queda afuera del repositorio.

```sh
godot --headless --import
tools/test.sh intro_voice radio_audio foundation radio reveal chapter_one route
```

Las pruebas verifican las marcas y los reintentos. Queda evaluar la actuación y la voz de 01 desde la cocina con las puertas cerradas, tanto con auriculares como con parlantes.

## Grabaciones pendientes · Subsuelo

La [lista V3](docs/lista-de-audios---la-última-frecuencia-v3.md) contiene el guion de trabajo. Los siguientes mensajes quedan fuera de la demo. La tabla revela el desenlace.

| Entrega e ID | Fuente y actuación | Adaptación y subtítulos |
|---|---|---|
| B2 · 03 El cuaderno de audio | Cinta del banco. Padre y madre de Brian, voces diferenciables. | Identificar a los padres desde la perspectiva de Brian. Explicar la demora y mencionar la carpeta. Incluir arrastre de cinta. |
| B2 · 04 El primer desliz | Radio por parlante cableado. El tono se endurece. | Revisar estantería, térmica y alusión a diecisiete años contra el escenario. Mantener etiqueta neutral. |
| B2 · 05 La pelea real | Grabadora caída. Los padres y la visitante durante el forcejeo. | Marcar golpes y vidrio en la cinta. El nombre se descubre al oírlo. Distinguir el reproche de la reacción al descubrir la falsificación. |
| B3 · 06 Se cae la careta | Mensaje diferido por el parlante tras la comparación. | Incorporar la confesión del relato y el propósito de la trampa. Evitar respuestas en vivo y referencias a peligros que el juego no presenta. |
| B3 · 07 El último aliento | Cola local de la sesión en el transmisor. Voz cercana, sin filtro de radio. | Probar la transición desde 06 antes de grabar. Preservar «Hola, papá», la respiración final, el chasquido y el silencio. |
| Opcional · 08 Eco residual | Radio del estudio. Susurro. | Fuera de la entrega base. Evaluar solo como variante del epílogo. |

**Prueba por toma.** Elegir voces autorizadas para ambos padres. Mantener una sola interpretación reconocible de la mujer en los distintos aparatos. Guardar un original limpio, aplicar el tratamiento por dispositivo y registrar el WAV, importación, fuente, texto, marcas reales y condición de reintento. Comparar con tormenta, silencio y Master silenciado. Validar pausa, corte en la última línea y consulta sin adelantos. Conservar los textos internos de producción fuera de la interfaz.

## Integrar un pensamiento en Godot

Guardá el WAV en `assets/audio/v3/`. Registrá el recurso y su subtítulo en `THOUGHTS` de [ChapterHints](scripts/world/chapter_hints.gd). Usá `_think(clave)` para una reacción puntual o agregá la clave a `HINTS` para una ayuda gradual. La reacción del exterior se configura en `arrival_guidance()`.

[PlayerController](scripts/player/player_controller.gd) mantiene el subtítulo de Brian durante la locución. La radio detiene el pensamiento activo para evitar que se encimen las voces. [RadioReception](scripts/interactables/radio_reception.gd) mantiene el ruido y el zumbido del equipo mientras haya corriente. La ráfaga del encendido dura un segundo.

## Archivo de producción

Los textos, enlaces a recursos y tiempos de R2d documentan el juego anterior. Para una toma nueva usá el [inventario de 0.3.0](#v3).

<details>
<summary>R2d · Tomas, estaciones y controles del receptor anterior</summary>

El episodio usa el motor local de Qwen3-TTS Studio con `Qwen3-TTS-12Hz-1.7B-Base`, idioma español y clonación con audio y transcripción de referencia. Los perfiles quedan en Studio. El juego solo necesita los WAV y sus archivos de importación.

| Personaje | Perfil local | Pistas |
| --- | --- | --- |
| Brian | Lucho | 20 pensamientos en `assets/audio/thoughts/` |
| Mujer desconocida | Valentina | `intro.wav`, `radio_warning.wav`, `radio_call.wav` y la toma de archivo `radio_under_voice.wav` en `assets/audio/` |

El lote de voces contiene 24 WAV. El episodio usa 22 y conserva dos tomas de archivo, `radio_under_voice.wav` y `spare_room.wav`. La pista del armario se muestra como texto hasta grabar la nueva frase. La lluvia y el motor forman parte del video. El receptor genera la estática inicial durante el juego. Los sonidos del menú y el dial se regeneran con `python3 tools/generate_control_audio.py`.

Para repetir una toma, elegí el perfil en Studio, seleccioná el modelo Base de 1,7B y usá el texto de abajo. Se usó la referencia completa y temperatura 0,75, salvo en `kitchen.wav` y `notes.wav`, con 0,68. El modelo Base usa la interpretación de la grabación. Para cambiar la intención de manera explícita, elegí otra referencia del mismo personaje con esa interpretación.

Exportá en WAV PCM mono de 16 bits a 24 kHz. En este lote se aplicó un filtro de graves a 65 Hz y se ajustó la ganancia hacia −18 LUFS con techo de −2 dBTP. El mensaje del celular tiene además un filtro de agudos a 6,4 kHz. Comprobá los tiempos si cambia la duración de una toma.

Godot también necesita importar cada WAV. Después de agregar archivos nuevos,
ejecutá una importación inicial y conservá los archivos `.wav.import` que
genera junto a sus fuentes. La caché bajo `.godot/` es local y no se versiona:

```sh
godot --headless --editor --path . --import --quit
```

### Pensamientos de Brian

| Archivo | Texto sintetizado |
| --- | --- |
| `return_home.wav` | «Nunca pensé que fuera a volver a esta casa.» |
| `power_hint.wav` | «Esto debería servir. Solo falta encontrar la caja de fusibles.» |
| `frequency_hint.wav` | «Habría que probar en el dial ese ochenta y ocho coma siete que marcaron.» |
| `button_hint.wav` | «Ese botón no está puesto por nada... tendría que probar qué acciona.» |
| `recap.wav` | «Esa mujer no dijo quién era, pero sabía mi nombre. Me pidió que viniera a la casa... que hay algo que tengo que encontrar.» |
| `spare.wav` | «Ni una luz en toda la casa. Si saltó un fusible, papá siempre dejaba alguno de repuesto.» |
| `spare_room.wav` | Toma anterior del escritorio, archivada. La pista actual se muestra como texto hasta grabar «¿Y en el armario del cuarto de herramientas? Debería revisar el estante de abajo.» |
| `kitchen.wav` | «Creo que la caja de fusibles estaba en la cocina.» |
| `sound.wav` | «Esa voz salió de una radio... venía del fondo.» |
| `study.wav` | «Al final del pasillo está el estudio de papá. Debe haber salido de ahí.» |
| `notes.wav` | «Si estaban buscando algo en esa radio, papá seguro lo dejó anotado.» |
| `notebook.wav` | «Sobre el escritorio había un cuaderno abierto... tal vez anotaron algo ahí.» |
| `parents.wav` | «Esta es la letra de papá. Y estas notas al margen son de mamá... los dos estaban siguiendo la misma señal.» |
| `number.wav` | «¿Por qué anotaron los dos exactamente la misma frecuencia?» |
| `photo.wav` | «¿Cómo puede saber que esa foto sigue colgada en el pasillo?» |
| `seen.wav` | «Esa foto... la acabo de ver colgada en el pasillo.» |
| `frame.wav` | «¿Qué podría haber escondido detrás de un marco en el pasillo?» |
| `switch.wav` | «Había un botón escondido detrás del marco...» |
| `stairs.wav` | «Nunca supe que hubiera algo detrás de esa pared...» |
| `descend.wav` | «Si escondieron esta bajada así, lo que buscaban tiene que estar abajo.» |

### Voz de la radio

Al volver la corriente, [la radio](scripts/interactables/radio.gd) reproduce `radio_warning.wav` con el subtítulo «No deberías haber vuelto.». Esta advertencia se activa antes de que Brian pueda usar el dial.

La [llamada de 88,7 MHz](resources/transmissions/chapter_one_call.tres) usa una sola toma de 4,8 s, [`radio_call.wav`](assets/audio/radio_call.wav). Cada [fragmento de texto](scripts/interactables/radio_caption.gd) indica cuándo empieza dentro de la toma.

| Inicio en el WAV | Texto |
| ---: | --- |
| 0,000 s | Brian... |
| 0,958 s | en el pasillo todavía está la foto de ustedes tres. |
| 3,617 s | Mirá detrás del marco. |

El [reproductor de la radio](scripts/interactables/radio_voice.gd) muestra una frase por vez según la posición del WAV, también con el volumen silenciado. La pausa detiene la voz y el subtítulo. Al terminar la llamada, [`RadioTransmission.subtitles`](scripts/interactables/radio_transmission.gd) une los tres textos para que el jugador pueda releerlos antes de mover la foto.

El [catálogo](resources/transmissions/chapter_one.tres) suma dos recortes de las voces existentes, filtrados en mono a 24 kHz. Ambos se pueden volver a sintonizar. El jugador solo ve las palabras que escucha.

| Dial | Archivo | Origen y texto |
| --- | --- | --- |
| 88,5 MHz | [`name_fragment.wav`](resources/transmissions/name_fragment.wav) | Primeros 0,820 s de `radio_call.wav`. «Brian...» |
| 89,8 MHz | [`future_echo.wav`](resources/transmissions/future_echo.wav) | De 0,320 a 1,114 s de `thoughts/stairs.wav`. «Nunca supe...» Recorte de R2d que se retira en R3b. |

Entre estaciones, `filtered_clip` deja pasar solo el comienzo de la toma. La llamada comparte «Brian...» con 88,5 MHz. Los dos fragmentos opcionales ya están filtrados y se oyen a menor volumen cuando la recepción es débil. El recorte debe empezar en el mismo punto que `clip` porque comparte los tiempos de los subtítulos.

Si reemplazás una toma, revisá `clip`, `filtered_clip` y `caption_cues` en el recurso. Ajustá cada `start_seconds` al audio nuevo, en orden creciente y dentro de la duración del WAV. Reservá `source_notes` y `payoff_notes` para el equipo. Ejecutá `tools/test.sh radio radio_audio foundation chapter_one route` y escuchá la llamada con la tormenta de fondo para comprobar el ajuste.

La toma de archivo `radio_under_voice.wav` dice «Debajo de ti... debajo de ti...». No se reproduce en la secuencia actual.

### Mensaje del celular

`intro.wav` · «Brian... necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar. Y si escuchás mi voz ahí adentro...»

El nodo `PhoneVoice` reproduce la voz por separado desde el segundo 9. Los tiempos de los subtítulos están en `scripts/menu/intro_cinematic.gd`. Para probar la reproducción y el salto, usá el reloj en tiempo real.

```sh
godot --headless --path . -s res://tests/intro_voice_check.gd
```

</details>

## Referencia histórica de Piper

Los comandos siguientes corresponden a la versión anterior.

### Consultar y descargar voces

Definí la dirección del servidor para los siguientes comandos:

```sh
export PIPER_API_URL=http://localhost:5000
```

El catálogo remoto se obtiene con `GET /all-voices`; las voces ya disponibles
localmente, con `GET /voices`:

```sh
curl -sS "$PIPER_API_URL/all-voices" | jq -r '
  to_entries[]
  | select(.value.language.name_english == "Spanish")
  | [.key, .value.quality, .value.name, .value.language.code]
  | @tsv
'

curl -sS "$PIPER_API_URL/voices" | jq
```

Si la voz elegida todavía no está descargada, `POST /download` la agrega al
servidor local. El ID debe coincidir con una entrada de `/all-voices`:

```sh
curl -sS --fail -X POST \
  -H 'Content-Type: application/json' \
  --data '{"voice":"es_ES-davefx-medium"}' \
  "$PIPER_API_URL/download"
```

### Sintetizar una línea WAV

`POST /` acepta un JSON `SynthesisRequest` y devuelve audio WAV crudo por
defecto. Guardá la respuesta con `--output`:

```sh
curl -sS --fail --show-error --max-time 120 -X POST \
  -H 'Content-Type: application/json' \
  --data '{
    "text":"Nunca pensé que fuera a volver a esta casa.",
    "voice":"es_ES-davefx-medium",
    "length_scale":1.08,
    "noise_scale":0.5,
    "noise_w_scale":0.35,
    "volume":0.92,
    "normalize_audio":true,
    "sentence_silence":0.0
  }' \
  --output /tmp/return_home_piper.wav \
  "$PIPER_API_URL/"
```

Estos valores están calibrados para `es_ES-davefx-medium` (cuyo perfil base usa
`noise_scale: 0.5` y `noise_w_scale: 0.333`). Dejá `sentence_silence` en `0.0`
para evitar ruido blanco al unir múltiples oraciones en Piper; las pausas de
puntuación siguen generándose de forma natural. Para `es_AR-daniela-high`
conviene mantener su perfil `high` (`length_scale: 1.05`, `noise_scale: 0.667`,
`noise_w_scale: 0.8`, `sentence_silence: 0.0`).

Los parámetros opcionales usados por este proyecto son:

- `length_scale`: ritmo; valores mayores alargan la locución.
- `noise_scale` y `noise_w_scale`: variación de la síntesis y de la duración de
  los fonemas.
- `volume`: multiplicador de amplitud.
- `normalize_audio`: normaliza el nivel de salida.
- `sentence_silence`: silencio, en segundos, entre fragmentos sintetizados.

`text` es obligatorio y admite hasta 1.000 caracteres. `voice` selecciona el
modelo; las voces multihablante también aceptan `speaker` o `speaker_id`. Para
ver todos los parámetros y respuestas, consultá `GET /openapi.json`.

Para recibir marcas de tiempo junto con el WAV, se puede usar `POST /timestamps`,
que devuelve JSON con el audio en base64 y alineación por palabra.
`POST /` también puede devolver esa estructura si se envía
`"include_alignments": true`.
