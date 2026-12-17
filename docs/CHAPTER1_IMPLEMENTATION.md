# Capítulo 1 — estado de implementación

[Seguimiento de las cinco mejoras del episodio 1](CHAPTER1_PROGRESS.md)

La escena `scenes/main/main.tscn` mantiene la habitación inicial y suma `ChapterOne`, que prolonga el corredor con una cocina y un estudio mediante geometría nativa. `scripts/world/chapter_one.gd` crea el contenido y centraliza el estado narrativo; `scripts/world/chapter_prop.gd` adapta las interacciones al contrato `interact(actor)` existente. El menú, el jugador, la linterna, el HUD y la pausa siguen siendo los sistemas originales. La radio ya no aparece en la primera habitación: está en el estudio.

La secuencia comienza a oscuras: el jugador encuentra e instala el fusible, y la radio escondida reproduce automáticamente «No deberías haber vuelto». Junto a ella hay un único cuaderno legible. Sus anotaciones habilitan la sintonía a 88,7 MHz; el segundo mensaje dirige al jugador hacia la fotografía familiar. Al analizar la foto de Brian de chico se abre el panel y se despeja el acceso a las escaleras. Los subtítulos de la segunda transmisión están en `resources/transmissions/chapter_one_call.tres`.

El corredor de la habitación inicial queda abierto hacia la ampliación. Pasillo, cocina, estudio y cuarto técnico tienen techo y suelo con umbrales solapados, paredes perimetrales y aberturas intencionales al recorrido. Las luces prácticas cálidas comienzan apagadas y se encienden al instalar el fusible. Los focos no proyectan sombras para controlar el costo de iluminación dinámica.

## Límites actuales

Esta ampliación sigue siendo un prototipo jugable de flujo, no una entrega de producción completa. Los mensajes se muestran como texto y la radio usa estática de prueba; no hay voces grabadas ni mezcla espacial. El dial tiene controles de teclado y feedback visual, pero no audio reactivo ni animación analógica. Los espacios usan primitivas y necesitan un acabado de habitación, mobiliario y ambientación más detallados. La instalación eléctrica se representa con interacciones, luces y props básicos. El tiempo de juego todavía no está validado contra el objetivo de 15–25 minutos.

## Validación

No se ejecutaron checks de progresión ni capturas visuales durante este cambio.

La Biblia narrativa `STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md` refleja este orden de progresión. No se añadieron respuestas a preguntas abiertas ni se revelaron los misterios protegidos.
