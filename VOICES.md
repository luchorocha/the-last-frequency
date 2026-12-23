# Voces y generación de audio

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
| 89,8 MHz | [`future_echo.wav`](resources/transmissions/future_echo.wav) | De 0,320 a 1,114 s de `thoughts/stairs.wav`. «Nunca supe...» Se reemplazará por la toma del sótano en B2. |

Entre estaciones, `filtered_clip` deja pasar solo el comienzo de la toma. La llamada comparte «Brian...» con 88,5 MHz. Los dos fragmentos opcionales ya están filtrados y se oyen a menor volumen cuando la recepción es débil. El recorte debe empezar en el mismo punto que `clip` porque comparte los tiempos de los subtítulos.

Si reemplazás una toma, revisá `clip`, `filtered_clip` y `caption_cues` en el recurso. Ajustá cada `start_seconds` al audio nuevo, en orden creciente y dentro de la duración del WAV. Reservá `source_notes` y `payoff_notes` para el equipo. Ejecutá `tools/test.sh radio radio_audio foundation chapter_one route` y escuchá la llamada con la tormenta de fondo para comprobar el ajuste.

La toma de archivo `radio_under_voice.wav` dice «Debajo de ti... debajo de ti...». No se reproduce en la secuencia actual.

### Mensaje del celular

`intro.wav` · «Brian... necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar. Y si escuchás mi voz ahí adentro...»

El nodo `PhoneVoice` reproduce la voz por separado desde el segundo 9. Los tiempos de los subtítulos están en `scripts/menu/intro_cinematic.gd`. Para probar la reproducción y el salto, usá el reloj en tiempo real.

```sh
godot --headless --path . -s res://tests/intro_voice_check.gd
```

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

## Integrar un pensamiento en Godot

Guardá el WAV en `assets/audio/thoughts/`. Para los pensamientos del interior, registrá la clave, el recurso y su subtítulo en `THOUGHTS` de `scripts/world/chapter_hints.gd`. Llamá a `_think(clave)` para una reacción puntual o usá la clave en `HINTS` para una ayuda gradual. La reacción del exterior se configura en `arrival_guidance()` del mismo archivo.

`PlayerController.narrate_thought()` reproduce el audio y muestra ese texto en
los subtítulos durante la duración del clip. Mantené el subtítulo igual al texto
sintetizado; si cambia la frase, regenerá el WAV. Una transmisión de radio
detiene el pensamiento activo para evitar que se encimen las voces. La radio usa
su propio `AudioStreamPlayer3D` en `scenes/interactables/radio.tscn`.

La [ráfaga de encendido](scripts/interactables/radio.gd) dura un segundo.
Durante la sintonía, [RadioReception](scripts/interactables/radio_reception.gd)
mezcla dos bucles independientes de estática y zumbido de 120 Hz. El juego genera
las muestras una sola vez y las reutiliza en las partidas siguientes.
