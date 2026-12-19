# Capítulo 1 — estado de implementación

[Seguimiento de las cinco mejoras del episodio 1](CHAPTER1_PROGRESS.md)

La partida empieza en el patio. Mirá la puerta principal y presioná E para abrirla o cerrarla desde cualquiera de los dos lados. Si Brian bloquea el cierre, la puerta vuelve a abrirse. Se puede salir y volver a entrar sin perder el progreso de la partida.

`arrival.tscn` hereda de `main.tscn` y solo cambia la posición inicial del jugador. Las dos escenas comparten la fachada, el patio y el interior. El primer ingreso activa el resumen si se omitió la intro. El tiempo de las pistas se detiene en el patio.

El farol del porche arranca apagado. Tanto la luz como el brillo del vidrio se activan al restablecer la corriente en el tablero de la cocina. Los interiores combinan paredes de revoque mate y cielorrasos de machimbre pintado.

La planta de `scripts/world/house_layout.gd` define los ambientes y los límites de recuperación. La sala de entrada da a un pasillo de 1,6 × 5 m con cocina a la izquierda, fotos a la derecha y estudio al fondo. El panel abre hacia una escalera con dos descansos. La prueba `house_check` desactiva las barreras de respaldo y la recuperación para controlar la arquitectura. Al final provoca una caída deliberada para probar la recuperación, que registra una advertencia.

`scripts/world/chapter_one.gd` coordina las interacciones de la casa. `chapter_prop.gd` conserva el contrato `interact(actor)`. La radio está en el estudio.

- `house_builder.gd` arma los ambientes y agrupa las superficies fijas. Conserva referencias a las luces, los objetos interactivos y las piezas móviles.
- `chapter_state.gd` registra los descubrimientos, la corriente y la advertencia pendiente de cada partida. Calcula el objetivo y expone una copia de las banderas para las herramientas anteriores.
- `chapter_hints.gd` administra los pensamientos y las ayudas. `fuse_board.gd` controla la reparación y las luces. `chapter_sequences.gd` anima la cámara, el marco, el panel y el cierre.
- `scripts/player/interaction_controller.gd` suspende el movimiento durante los primeros planos y devuelve el control, la cámara y el foco al cerrarlos. La radio y el visor de fotos gestionan sus propias interfaces.

La introducción de 20 segundos usa `assets/videos/intro.ogv`, convertido desde el MP4 de la misma carpeta. Los subtítulos siguen el reloj del video desde el segundo 9. Si se omite, Brian recuerda el mensaje al entrar a la casa. La voz del celular se reproduce por separado y el volumen del video baja durante el mensaje. Las llaves y la mesa son interacciones opcionales.

Instalar el fusible activa la advertencia de la radio. El cuaderno muestra dos registros de 88,7 MHz y habilita la sintonía. Al encontrar la señal, la voz indica revisar la foto familiar. Las dos fotos del pasillo se amplían con E. Al ver ambas, Brian reconoce la tinta azul. Después de la transmisión, E en la vista familiar desplaza el marco y Esc cancela. El botón abre el panel y revela la nota «Ya no podemos apagarla». Las escaleras conducen al cierre y al menú de salida.

Cada objetivo tiene dos pensamientos de ayuda, separados por 45 segundos de exploración activa. La pausa, la lectura y las voces suspenden la cuenta. El cambio de objetivo descarta las ayudas anteriores.

## Validación

La [guía de voces](../VOICES.md) enumera los audios y sus textos. El primer comando ejecuta todas las pruebas con datos temporales. El segundo verifica solo el capítulo y ambos recorridos. La prueba de la intro corre en tiempo real.

```sh
tools/test.sh
tools/test.sh arrival house chapter_one reveal ux_regressions foundation route
```

Los [resultados de Foundation](FOUNDATION_VALIDATION.md) incluyen la comparación con el prototipo anterior. Queda por validar con una primera partida sin guía si se entienden el motivo del regreso y la investigación de los padres. Registrar tiempos y bloqueos en el checklist.
