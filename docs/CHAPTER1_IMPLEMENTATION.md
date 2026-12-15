# Capítulo 1 — estado de implementación

La escena `scenes/main/main.tscn` mantiene la habitación inicial y suma `ChapterOne`, que prolonga el corredor con una cocina y un estudio mediante geometría nativa. `scripts/world/chapter_one.gd` crea el contenido y centraliza el estado narrativo; `scripts/world/chapter_prop.gd` adapta las interacciones al contrato `interact(actor)` existente. El menú, el jugador, la linterna, el HUD, la pausa y la radio inicial siguen siendo los sistemas originales.

El flujo disponible incluye el mensaje telefónico inicial, la primera advertencia con anomalía de luz, acceso a cocina y estudio, recogida e instalación de un fusible, tres anotaciones, reproducción de texto de casete, receptor sintonizable con indicador de señal, panel físico y escalones descendentes. Los estados viven en el controlador y las inspecciones pueden repetirse. La frecuencia objetivo y los subtítulos están en el recurso reutilizable `resources/transmissions/chapter_one_call.tres`. El mensaje de la remitente no contiene identidad ni información que adelante el giro.

El corredor de la habitación inicial queda abierto hacia la ampliación. Pasillo, cocina, estudio y cuarto técnico tienen techo y suelo con umbrales solapados, paredes perimetrales y aberturas intencionales al recorrido. Ocho luces prácticas cálidas iluminan las zonas nuevas; el fusible aumenta su intensidad. Los focos no proyectan sombras para controlar el costo de iluminación dinámica.

## Límites actuales

Esta ampliación sigue siendo un prototipo jugable de flujo, no una entrega de producción completa. Las voces, estática, casete, golpes y ambiente aún son texto; no hay grabaciones de voz ni mezcla espacial. El dial tiene controles de teclado y feedback visual, pero no audio reactivo ni animación analógica. Los espacios usan primitivas y necesitan un acabado de habitación, mobiliario y ambientación más detallados. La instalación eléctrica se representa con interacciones, luces y props básicos. El tiempo de juego todavía no está validado contra el objetivo de 15–25 minutos.

## Validación efectuada

- Godot 4.8: escaneo del proyecto con `--editor --quit`, sin errores de parseo de recursos/scripts.
- Carga headless de la escena principal y salida normal con `--quit-after 3`.
- `tests/chapter_one_check.gd`: paso completo por fusible, documentos, casete, frecuencia, panel y final: PASS.
- `tests/ux_regressions_check.gd`: simula el recorrido desde el inicio al pasillo y a la cocina; verifica puntos de cobertura de suelo, techo y paredes en el corredor, cocina, estudio y espacio técnico; revisa la cantidad e intensidad de luces: PASS.
- `tools/capture_graphics.gd` en Godot 4.8 con Forward+ / AMD Radeon Graphics (RADV RENOIR) / calidad Low: se capturaron y revisaron vistas del pasillo, cocina, estudio y cuarto técnico. Las salas se distinguen y las superficies quedan orientables con las luces prácticas.
- `tests/phase1_check.gd` con `XDG_DATA_HOME=/tmp/tlf-godot-test`: persiste preferencias, valida radio y rig del jugador; quedan dos fallos del test de base en el perfil Low de gráficos y en la inspección de controles del menú. Sin ese `XDG_DATA_HOME`, el sandbox impide escribir `user://` y aparecen además los fallos de persistencia. Godot también informa errores al intentar escuchar su puerto de depuración en este entorno headless.

La Biblia narrativa consultada es `STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md`; no se modificó. No se establecieron respuestas a preguntas abiertas ni se revelaron los misterios protegidos.
