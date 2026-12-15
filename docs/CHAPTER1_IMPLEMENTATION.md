# Capítulo 1 — estado de implementación

La escena `scenes/main/main.tscn` mantiene la habitación inicial y suma `ChapterOne`, que prolonga el corredor con una cocina y un estudio mediante geometría nativa. `scripts/world/chapter_one.gd` crea el contenido y centraliza el estado narrativo; `scripts/world/chapter_prop.gd` adapta las interacciones al contrato `interact(actor)` existente. El menú, el jugador, la linterna, el HUD, la pausa y la radio inicial siguen siendo los sistemas originales.

El flujo disponible incluye el mensaje telefónico inicial, exploración del pasillo, recogida e instalación de un fusible, encendido de luces, tres anotaciones, reproducción de texto de casete, búsqueda de señal por interacciones repetidas, panel y cierre de capítulo. Los estados viven en el controlador y las inspecciones pueden repetirse. El mensaje de la remitente no contiene identidad ni información que adelante el giro.

## Límites actuales

Esta ampliación es un prototipo jugable de flujo, no una entrega de producción completa. Las voces, estática, casete, golpes y ambiente aún son texto; no hay grabaciones de voz ni mezcla espacial. La sintonización es un ciclo de interacciones y no un dial analógico con audio reactivo. Los espacios agregados usan primitivas y no tienen todavía acabado de habitación, mobiliario detallado, puertas animadas, modelo funcional de caja eléctrica ni escalera descendente construida. El tiempo de juego depende de la exploración y todavía no está validado contra el objetivo de 15–25 minutos.

## Validación efectuada

- Godot 4.8: escaneo del proyecto con `--editor --quit`, sin errores de parseo de recursos/scripts.
- Carga headless de la escena principal y salida normal con `--quit-after 3`.
- `tests/phase1_check.gd`: carga de escenas, contrato de radio y rig de jugador pasan; el test global falla en ocho comprobaciones preexistentes relacionadas con escritura de `user://`, valores de preferencias y expectativas del menú. El entorno también impide la escritura del log de Godot.

La Biblia narrativa consultada es `STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md`; no se modificó. No se establecieron respuestas a preguntas abiertas ni se revelaron los misterios protegidos.
