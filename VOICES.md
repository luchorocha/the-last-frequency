# Voces y generación de audio

Este documento registra las voces de Piper usadas por el juego y el flujo para
crear nuevas líneas. El servidor local de ejemplo corre en
`http://localhost:5000`; consultá `/openapi.json` si cambia la versión de la
API.

## Voces del juego

| Uso | ID de voz Piper | Variante | Archivos |
| --- | --- | --- | --- |
| Pensamientos de Brian | `es_MX-claude-high` | Español latinoamericano, calidad alta, voz masculina | `assets/audio/thoughts/*.wav` |
| Voz de la radio | `es_AR-daniela-high` | Español argentino, calidad alta, voz femenina | `assets/audio/radio_warning.wav` y `assets/audio/radio_call.wav` |

El catálogo consultado no ofrecía una voz masculina rioplatense de calidad alta;
para Brian se eligió la variante latinoamericana `es_MX-claude-high`. La radio
conserva una voz argentina distinta para que se perciba como otra fuente.

Los audios del juego son WAV PCM mono, 16 bits y 22.050 Hz. Piper devuelve WAV
directamente; no hace falta convertirlos para reproducirlos en Godot.

Godot también necesita importar cada WAV. Después de agregar archivos nuevos,
ejecutá una importación inicial y conservá los archivos `.wav.import` que
genera junto a sus fuentes. La caché bajo `.godot/` es local y no se versiona:

```sh
godot --headless --editor --path . --import --quit
```

### Pensamientos de Brian

| Archivo | Texto sintetizado |
| --- | --- |
| `return_home.wav` | «Volver a esta casa... pensé que nunca iba a hacerlo.» |
| `power_hint.wav` | «¿Qué habrá pasado? ¿Dónde estaba el tablero eléctrico...?» |
| `frequency_hint.wav` | «Ochenta y ocho coma siete megahercios.» |
| `button_hint.wav` | «Un botón detrás del marco... ¿tendrá algo que ver con ese panel sin manija?» |
| `recap.wav` | «Esa mujer sabía mi nombre. Dijo que algo pasó en casa de mis padres y que tenía que volver a buscar algo.» |
| `spare.wav` | «Papá siempre guardaba fusibles de repuesto.» |
| `spare_room.wav` | «Voy a revisar la mesa de la habitación de la entrada.» |
| `kitchen.wav` | «El tablero estaba en la cocina.» |
| `sound.wav` | «La voz venía del fondo del pasillo.» |
| `study.wav` | «Todavía no revisé el estudio.» |
| `notes.wav` | «Papá anotaba todo.» |
| `notebook.wav` | «Hay un cuaderno al lado de la radio.» |
| `parents.wav` | «Esa es la letra de papá. Y estos números al margen son de mamá. Los dos seguían la misma señal.» |
| `number.wav` | «Los dos marcaron el mismo número.» |
| `photo.wav` | «¿Cómo sabe de esa foto?» |
| `seen.wav` | «Es la que vi en el pasillo.» |
| `frame.wav` | «Voy a mirar detrás de la foto del pasillo.» |
| `switch.wav` | «Hay algo detrás del marco.» |
| `stairs.wav` | «¿A dónde llevan esas escaleras?» |
| `descend.wav` | «Tengo que averiguar qué hay abajo.» |

### Voz de la radio

- `radio_warning.wav` · «No deberías haber vuelto.»
- `radio_call.wav` · «Brian... en el pasillo todavía está la foto de ustedes tres. Mirá detrás del marco.»

El subtítulo de la segunda transmisión está en `resources/transmissions/chapter_one_call.tres`.
Estas voces pertenecen al interior de la casa. La locución del mensaje inicial se producirá por separado.

## Consultar y descargar voces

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
  --data '{"voice":"es_MX-claude-high"}' \
  "$PIPER_API_URL/download"
```

## Sintetizar una línea WAV

`POST /` acepta un JSON `SynthesisRequest` y devuelve audio WAV crudo por
defecto. Guardá la respuesta con `--output`:

```sh
curl -sS --fail --show-error --max-time 120 -X POST \
  -H 'Content-Type: application/json' \
  --data '{
    "text":"La casa está a oscuras... algo falta en el tablero.",
    "voice":"es_MX-claude-high",
    "length_scale":1.12,
    "noise_scale":0.72,
    "noise_w_scale":0.8,
    "volume":0.92,
    "normalize_audio":true,
    "sentence_silence":0.28
  }' \
  --output assets/audio/thoughts/panel_hint.wav \
  "$PIPER_API_URL/"
```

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

Guardá el WAV dentro de `assets/audio/thoughts/` y agregá una constante `preload`
en `scripts/world/chapter_one.gd`:

```gdscript
const THOUGHT_PANEL_HINT = preload("res://assets/audio/thoughts/panel_hint.wav")
```

Cuando corresponda, enviá el recurso y el texto hablado al grupo del jugador:

```gdscript
get_tree().call_group(
    "player_voice",
    "narrate_thought",
    THOUGHT_PANEL_HINT,
    "La casa está a oscuras... algo falta en el tablero."
)
```

`PlayerController.narrate_thought()` reproduce el audio y muestra ese texto en
los subtítulos durante la duración del clip. Mantené el subtítulo igual al texto
sintetizado; si cambia la frase, regenerá el WAV. Una transmisión de radio
detiene el pensamiento activo para evitar que se encimen las voces. La radio usa
su propio `AudioStreamPlayer3D` en `scenes/interactables/radio.tscn`.

La estática de fondo de la radio se crea en tiempo de ejecución mediante
`Radio._build_static()` en `scripts/interactables/radio.gd`; no es un audio TTS.
