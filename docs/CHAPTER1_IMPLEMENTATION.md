# Capítulo 1 — estado de implementación

**Base jugable R2d · 23 de diciembre de 2026.** Este documento describe lo que se puede jugar hoy. El [plan de migración a V3](R3_IMPLEMENTATION_PLAN.md) y el [seguimiento del episodio](CHAPTER1_PROGRESS.md) describen los cambios pendientes.

En el menú se oye la lluvia sobre el techo y se ven gotas en las ventanas. Tanto el menú principal como el de pausa usan sonidos distintos para recorrer y confirmar opciones.

Se puede omitir la cinemática desde el primer cuadro, incluso durante el fundido del menú. La partida empieza en el patio. Si Brian se queda quieto, a los 3,5 segundos aparecen las ayudas de movimiento y cámara. Cada una se retira al usar el control correspondiente. Mirá la puerta principal y presioná E para abrirla o cerrarla desde cualquiera de los dos lados. Las puertas del pasillo, la cocina, el estudio y los dos accesos al cuarto de herramientas funcionan igual. Si Brian bloquea el cierre, la puerta vuelve a abrirse. Se puede salir y volver a entrar sin perder el progreso de la partida.

`arrival.tscn` hereda de `main.tscn` y solo cambia la posición inicial del jugador. Las dos escenas comparten la fachada, el patio y el interior. El primer ingreso activa el resumen si se omitió la intro. El tiempo de las pistas se detiene en el patio.

El farol del porche arranca apagado. Tanto la luz como el brillo del vidrio se activan al restablecer la corriente en el tablero de la cocina. Los interiores combinan paredes de revoque mate y cielorrasos de machimbre pintado.

El reloj marca las 03:17 sobre el escritorio de la entrada. El escritorio y la silla quedan al sur, a 1,60 m del borde de la abertura al cuarto de herramientas. La casa tiene seis ventanas con marcos de madera que cubren el espesor del revoque. Hay dos en la entrada, una en la cocina, otra junto al armario de herramientas y otra sobre el escritorio de la radio. La del pasillo queda en lo alto, sobre las fotografías. Al acercarse a cada vidrio se oyen las gotas de lluvia.

A la izquierda, el cuarto de herramientas comunica la entrada con la cocina. Cuando termina el resumen, una pista invita a buscar una linterna si la casa sigue a oscuras. La linterna amarilla está a la vista en el armario. Se recoge apagada con E y se enciende con F. El fusible está en una bandeja del estante inferior. La caja de fusibles queda a la derecha de la ventana de la cocina.

La planta de `scripts/world/house_layout.gd` define los ambientes y los límites de recuperación. La sala de entrada da a un pasillo de 1,6 × 5 m con cocina a la izquierda, fotos a la derecha y estudio al fondo. El panel abre hacia una escalera con dos descansos. La prueba `house_check` desactiva las barreras de respaldo y la recuperación para controlar la arquitectura. Al final provoca una caída deliberada para probar la recuperación, que registra una advertencia.

`scripts/world/chapter_one.gd` coordina las interacciones de la casa. `chapter_prop.gd` conserva el contrato `interact(actor)`. La radio está en el estudio.

- `house_builder.gd` arma los ambientes y agrupa las superficies fijas. Conserva referencias a las luces, los objetos interactivos y las piezas móviles.
- `chapter_state.gd` registra los descubrimientos, la corriente y la advertencia pendiente de cada partida. Calcula el objetivo y expone una copia de las banderas para las herramientas anteriores.
- `chapter_hints.gd` administra los pensamientos y las ayudas. `fuse_board.gd` controla la reparación y las luces. `chapter_sequences.gd` anima la cámara, el marco, el panel y el cierre.
- `scripts/player/interaction_controller.gd` suspende el movimiento durante los primeros planos y devuelve el control, la cámara y el foco al cerrarlos. La radio, las fotografías y los documentos tienen vistas propias.
- `scripts/dialogue_mixer.gd` atenúa `Ambience` y `Effects` mientras se oye una voz de `Dialogue` o se inspecciona un objeto. Los subtítulos tienen prioridad sobre las pistas y se muestran aparte de las descripciones y las acciones disponibles.

En la cinemática y durante la partida, los subtítulos se centran a 32 píxeles del borde inferior en el lienzo de referencia de 1280 × 720. Las líneas adicionales crecen hacia arriba. El aviso para omitir la intro queda arriba a la derecha. Durante el juego, las acciones y las descripciones suben mientras hay diálogo. Las notas y las fotos reservan espacio debajo de sus controles para que se pueda seguir leyendo la voz de la radio.

La introducción de 20 segundos usa `assets/videos/intro.ogv`, convertido desde el MP4 de la misma carpeta. Los subtítulos siguen el reloj del video desde el segundo 9. Si se omite, Brian recuerda el mensaje al entrar a la casa. La voz del celular se reproduce por separado y el volumen del video baja durante el mensaje. Las llaves y la mesa son interacciones opcionales.

La lista de compras, el cuaderno del estudio y la nota del pasaje se abren en grande cada vez que se leen. E, Enter o Esc cierran la hoja. Desactivar el movimiento de cámara reemplaza la animación por un fundido.

## Radio del estudio

Instalar el fusible activa la advertencia de la radio cuando se cierra cualquier inspección pendiente. Antes del aviso, Brian reconoce las dos letras en el cuaderno pero no distingue las cifras. Después debe leerlo para ver los dos registros de 88,7 MHz y habilitar el dial.

La cámara muestra el [receptor del escritorio](../scenes/interactables/radio.tscn) en primer plano. Si desactivás el movimiento de cámara, el encuadre aparece fijo desde el primer cuadro. La aguja y la marca de la perilla giratoria siguen el [dial](../scripts/interactables/radio_tuner.gd), que usa décimas enteras de 875 a 900. La luz de la escala y el medidor responden a la misma señal. Los controles quedan por encima de los subtítulos.

- **Teclado.** Cada toque de A/D o de las flechas izquierda y derecha mueve el dial 0,1 MHz. Si mantenés la tecla, después de 0,28 s el dial avanza a razón de diez pasos por segundo. Desde 87,5 MHz, doce pasos hacia la derecha llevan a 88,7 MHz.
- **Mouse o pantalla táctil.** Elegí una marca en la escala iluminada o arrastrá sobre ella. Para afinar, arrastrá la perilla grande hacia la izquierda o la derecha. Al tomar la perilla se conserva la frecuencia actual.
- **Salida.** Usá **Cerrar**, Enter o Esc para volver a la vista del jugador. Al reabrir la radio, la frecuencia se conserva y la espera empieza de cero.

La ráfaga de estática de un segundo se reserva para el encendido. Con el dial abierto, la [mezcla de recepción](../scripts/interactables/radio_reception.gd) mantiene dos bucles de ruido y zumbido. Cada paso reajusta el volumen de ambos durante 120 ms sin reiniciarlos. La escala y el medidor responden a la misma intensidad.

Con «INTERFERENCIA», dejá el dial quieto durante 0,4 s para escuchar unas palabras filtradas. Por ejemplo, en 88,8 MHz se oye «Brian...» entre el ruido. El recorte no cuenta como una estación escuchada. Cuando aparece «SINTONIZANDO…», la misma espera permite recibir la transmisión. Cada paso reinicia la espera y la pausa la suspende.

El [catálogo](../resources/transmissions/chapter_one.tres) contiene dos fragmentos opcionales y la [llamada de 88,7 MHz](../resources/transmissions/chapter_one_call.tres). Los fragmentos de 88,5 y 89,8 MHz dejan el dial abierto y se pueden repetir. Cambiar de frecuencia o salir retira el subtítulo y baja la voz hasta apagarla en 90 ms. Un corte de corriente cancela también el primer plano y las frases pendientes. El tablero actual todavía tiene una sola alimentación. Las pruebas simulan la pérdida de corriente mediante el estado del capítulo.

El [estado del capítulo](../scripts/world/chapter_state.gd) comprueba la corriente, la primera advertencia y la lectura del cuaderno. Solo la llamada principal habilita el marco. Al recibirla, el dial se cierra y la voz se reproduce una vez. La [radio](../scripts/interactables/radio_voice.gd) muestra cada frase cuando el WAV alcanza su marca, incluso en silencio. Al terminar, podés releer el mensaje completo en el receptor hasta mover el marco.

| Dato del recurso | Uso actual y trabajo pendiente |
| --- | --- |
| `frequency_mhz` y `tolerance_mhz` | La llamada de 88,7 MHz admite un margen de ±0,08 MHz. |
| `reception_width_mhz` y `dwell_seconds` | El indicador y la interferencia usan el ancho de cada estación. El dial elige la señal habilitada más cercana y desempata por prioridad e identificador. Cada señal define su tiempo de espera. Las tres usan 0,4 s. |
| `clip`, `filtered_clip` y `caption_cues` | La transmisión y su recorte comparten los [tiempos de cada frase](../VOICES.md#voz-de-la-radio). Fuera del margen de sintonía, una intensidad mayor al 15 % permite reproducir el recorte si existe. |
| `source_notes` y `payoff_notes` | Documentan la procedencia y la función narrativa de la señal. Solo las ve el equipo. |

## Fotografías y acceso oculto

La voz indica revisar la foto familiar. Las dos fotos del pasillo se amplían con E. Al ver ambas, Brian reconoce la tinta azul. Después de la transmisión, E en la vista familiar desplaza el marco y Esc cancela. El botón abre el panel y revela la nota «Ya no podemos apagarla». La hoja queda en la pared del pasaje para volver a leerla. Las escaleras conducen al cierre y al menú de salida.

Cada objetivo tiene dos pensamientos de ayuda, separados por 45 segundos de exploración activa. La pausa, la lectura y las voces suspenden la cuenta. El cambio de objetivo descarta las ayudas anteriores.

## Validación

El primer comando ejecuta todas las pruebas con datos temporales. El segundo cubre el capítulo y ambos recorridos. Las pruebas de audio de la radio y de la intro corren en tiempo real.

```sh
tools/test.sh
tools/test.sh arrival house chapter_one notes reveal ux_regressions foundation route
```

Para revisar la radio, ejecutá `tools/test.sh radio radio_audio foundation chapter_one route`. [Radio](../tests/radio_check.gd) verifica los controles, los fundidos, la cancelación, la reapertura y la pérdida de corriente. [Audio](../tests/radio_audio_check.gd) compara los subtítulos con la posición del WAV, con sonido y en silencio. [Foundation](../tests/foundation_check.gd) comprueba el encuadre y la devolución del control al jugador. [Capítulo](../tests/chapter_one_check.gd) verifica la prioridad de la voz y el subtítulo. [Recorridos](../tests/route_check.gd) prueba los doce pasos del dial en ambas rutas.

Los [resultados de Foundation](FOUNDATION_VALIDATION.md) incluyen la comparación con el prototipo anterior. Queda por validar con una primera partida sin guía si se entienden el motivo del regreso y la investigación de los padres. Registrar tiempos y bloqueos en el checklist.
