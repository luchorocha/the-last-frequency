# Capítulo 1 — estado de implementación

[Seguimiento de las cinco mejoras del episodio 1](CHAPTER1_PROGRESS.md)

La escena `scenes/main/main.tscn` mantiene la habitación inicial y suma `ChapterOne`, que prolonga el corredor con una cocina y un estudio mediante geometría nativa. `scripts/world/chapter_one.gd` crea el contenido y centraliza el estado narrativo; `scripts/world/chapter_prop.gd` adapta las interacciones al contrato `interact(actor)` existente. El menú, el jugador, la linterna, el HUD y la pausa siguen siendo los sistemas originales. La radio ya no aparece en la primera habitación: está en el estudio.

La introducción de 20 segundos usa `assets/videos/intro.ogv`, convertido desde el MP4 de la misma carpeta. Los subtítulos siguen el reloj del video desde el segundo 9. Si se omite, Brian recuerda el mensaje al entrar a la casa. La voz del celular se reproduce por separado y el volumen del video baja durante el mensaje. Las llaves y la mesa son interacciones opcionales.

Instalar el fusible activa la advertencia de la radio. El cuaderno muestra dos registros de 88,7 MHz y habilita la sintonía. Al encontrar la señal, la voz indica revisar la foto familiar. Las dos fotos del pasillo se amplían con E. Al ver ambas, Brian reconoce la tinta azul. Después de la transmisión, E en la vista familiar desplaza el marco y Esc cancela. El botón abre el panel y revela la nota «Ya no podemos apagarla». Las escaleras conducen al cierre y al menú de salida.

Cada objetivo tiene dos pensamientos de ayuda, separados por 45 segundos de exploración activa. La pausa, la lectura y las voces suspenden la cuenta. El cambio de objetivo descarta las ayudas anteriores.

## Validación

La [guía de voces](../VOICES.md) enumera los audios y sus textos. Ejecutá la prueba de la intro en tiempo real para verificar la reproducción completa y el salto.

```sh
godot --headless --path . -s res://tests/intro_voice_check.gd
godot --headless --path . --fixed-fps 60 -s res://tests/chapter_one_check.gd
godot --headless --path . --fixed-fps 60 -s res://tests/reveal_check.gd
godot --headless --path . --fixed-fps 60 -s res://tests/ux_regressions_check.gd
```

Queda por validar con una primera partida sin guía si se entienden el motivo del regreso y la investigación de los padres. Registrar tiempos y bloqueos en el checklist.
