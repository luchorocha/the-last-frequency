# R3 · El pedido de auxilio en 88,7 MHz

**Próxima entrega de 0.2 · Plan V3, sin cambios de juego todavía.** [Roadmap](EPISODE_1_ROADMAP.md#r3) · [Recorrido narrativo](CHAPTER1_NARRATIVE_PLAN.md) · [Audios 01–08](lista-de-audios---la-última-frecuencia-v3.md) · [Base R2d](CHAPTER1_IMPLEMENTATION.md)

**Resultado jugable.** El celular trae a Brian a la casa. Al reponer la luz, la radio común del estudio deja oír el pedido de auxilio **01**. Al consultar el receptor, fijo en **88,7 MHz**, escucha la orden **02** y puede buscar el botón detrás del retrato. Puede terminar esta entrega sin leer el cuaderno, sin sonido y sin mover una perilla.

**Qué se retira del plan anterior.** Las dos formas de sintonizar, la tira de calibración, el pensamiento alternativo de Brian y la predicción de 88,2 quedan descartados. Conservar la recuperación de mensajes interrumpidos, la consulta de texto y las pruebas de rutas. R4 completa las pistas físicas de la llamada. El sótano jugable y 03–07 llegan en B1–B3.

<a id="r3a"></a>

## R3a · Primer cambio comprobable

- [ ] Preparar tres guiones de prueba distintos para celular, 01 y 02, más el resumen si se omite la intro. Usar [la guía de voces](../VOICES.md#v3) y tiempos provisionales. Probar con texto y una pista de duración conocida antes de producir voces. Mantener las tomas actuales mientras siga activa la ruta R2d.
- [ ] Extraer de [RadioTransmission](../scripts/interactables/radio_transmission.gd) un recurso de mensaje que reutilice `identifier`, el clip, lista ordenada de [RadioCaption](../scripts/interactables/radio_caption.gd), transcripción derivada y notas internas. Proponer `msg_01` y `msg_02` como claves, independientes de los MHz. Separar la identidad de la grabación del aparato que la reproduce. La frecuencia identifica el canal. El ID distingue los mensajes completados. Dejar distancia, tolerancia, espera y prioridad de estaciones en la implementación anterior.
- [ ] En [chapter_state.gd](../scripts/world/chapter_state.gd) añadir el conjunto de mensajes completados por partida y probar que 02 exige 01, que completar dos veces no produce efectos y que dos mensajes pueden compartir 88,7. Conservar provisionalmente las entradas de R2d hasta R3b. En [foundation_check.gd](../tests/foundation_check.gd) validar claves únicas, clip disponible, tiempos crecientes dentro del WAV, transcripción y ausencia de nombres internos en la interfaz.
- [ ] En [radio_voice.gd](../scripts/interactables/radio_voice.gd) distinguir fin natural de reemplazo, fundido y cancelación. Probar un corte en la última frase con [radio_audio_check.gd](../tests/radio_audio_check.gd). El primer cambio se acepta cuando se puede reintentar el mensaje y el recorrido R2d todavía pasa.

## R3b · Sustituir la ruta de principio a fin

Integrar estos cambios juntos en la ruta activa. Separar el calendario de producción de las voces del cambio de lógica. Evitar que convivan dos condiciones para abrir el pasaje.

| Área actual | Trabajo previsto | Prueba de aceptación |
|---|---|---|
| [Intro](../scripts/menu/intro_cinematic.gd) y [escena](../scenes/cinematics/intro.tscn) | Conservar el viaje, `PhoneVoice`, la atenuación y el reloj del video. Reemplazar el pedido de buscar algo por un pedido de auxilio reenviado por el avisador. Ajustar `CUES`, inicio y ocultación al nuevo montaje. Reescribir `recap` en [chapter_hints.gd](../scripts/world/chapter_hints.gd). | Intro completa sin resumen. Salto en el primer cuadro, a mitad de voz y durante fundido con un solo resumen al entrar. Sin frase residual ni mención del giro. |
| [Tablero](../scripts/world/fuse_board.gd), [coordinador](../scripts/world/chapter_one.gd) y [secuencia](../scripts/world/chapter_sequences.gd) | Conservar fusible, luces, demora y primer plano. Reemplazar `warning_due`, `play_first_warning()` y `on_first_warning()` por una solicitud pendiente de 01. Reevaluar al cerrar una inspección o volver del patio. | Si se saltea el movimiento de cámara, 01 sigue. Si se corta la luz, el fundido del encendido no vuelve a encender la radio. |
| [Receptor](../scripts/interactables/radio.gd) y [escena](../scenes/interactables/radio.tscn) | Cambiar el texto «Sintonizar» por «Escuchar» o «Consultar mensajes». Retirar la toma antigua precargada. Fijar aguja, perilla y lectura en 88,7 en `_ready()`, `animate_start()`, `finish_start()` y al restablecer alimentación. Animar solo luz y nivel de señal. Reutilizar [estática y zumbido](../scripts/interactables/radio_reception.gd) con estados de espera y voz. | Encendido normal, cámara sin movimiento, salto y reinicio coinciden. Ningún barrido hacia 87,5, voz filtrada ni cambio de frecuencia por teclado, mouse o toque. |
| [Dial](../scripts/interactables/radio_tuner.gd), [catálogo](../resources/transmissions/chapter_one.tres) y controlador | Reutilizar cámara, escala y cierre. Desconectar `tuner.locked`, espera de 0,4 s, repetición y arrastre. Sacar del capítulo el selector de estaciones, los fragmentos 88,5 y 89,8 y la llamada anterior. Retirar sus precargas, acciones y ayudas de pantalla tras revisar consumidores y pruebas. Conservar fuentes reutilizables en el historial. | Consultar el receptor con o sin lectura inicia el mismo 02 una sola vez. No hay adelantos al mantener una tecla ni al volver a entrar. |
| [Estado](../scripts/world/chapter_state.gd), pistas y recursos | Reemplazar `warning_pending`, `first_warning_heard`, `radio_tuning_unlocked`, `correct_frequency_found` y `heard_stations` en lógica, `flags()`, requisitos y pruebas. Derivar el permiso de mover el marco de 02 completado, foto vista y botón aún oculto. Conservar `research_note_read` solo como evidencia opcional. | Mirar la foto antes de 02 permite reconocerla luego. Nunca se mueve sola. Leer tarde, cortar la luz o revisar un texto no borra el progreso. |
| [Notas](../scripts/interactables/note_view.gd), [fotos](../scripts/interactables/photo_view.gd) y [objetos](../scripts/world/house_builder.gd) | Quitar el desbloqueo por lectura y la coincidencia obligatoria de las 03:17. Usar la iluminación para elegir la página oscura o legible. Retirar la pista de tinta azul y el texto «Ya no podemos apagarla». R4 incorpora el material definitivo del taller y del pasaje. | Revisitas en ambos órdenes. Conservar cancelar, mover el marco, descubrir el botón y esperar a que despeje el panel. |
| Escalera y menú | En `house_builder.gd` y `handle_prop()`, sustituir la acción `chapter_completed` por una salida temporal sin llamar a `state.finish()`. Sustituir la antigua advertencia final de `play_ending()` por un fin de demo neutral. Mantener los controles de salida. Separar este límite temporal del estado de final V3. | Llegar a la escalera y volver al menú sin revelar el desenlace. B1 elimina este corte al conectar el nivel inferior. |

### Estado y orden de los objetivos

Usar una instancia de estado por partida. El coordinador decide qué reproducir y el reproductor informa cómo terminó. Los mensajes almacenados en el avisador existen dentro de la ficción. La lista de mensajes **ya escuchados** limita lo que puede leer el jugador.

| Condición | Acción y siguiente objetivo |
|---|---|
| Sin fusible o sin corriente | Buscar el repuesto o usar el tablero. Se pueden visitar estudio, cuaderno y retrato. La radio apagada no consume mensajes. |
| Con corriente, falta 01 | Esperar a que Brian esté adentro y se libere la interfaz. Emitir 01 automáticamente. Una consulta simultánea no crea otro intento. |
| 01 completo, falta 02 | Guiar al estudio o al receptor si ya conoce el lugar. Interactuar reproduce 02. La lectura no cambia el objetivo. |
| 01 o 02 en curso | Suspender pistas y aperturas que tapen el subtítulo. Pausa disponible. Al salir del primer plano, conservar la voz mientras sea audible. |
| 02 completo | Guiar al retrato, luego al botón y a la bajada. Permitir revisar ambos textos aunque el marco ya se haya desplazado. |
| Panel abierto | Mantener el paso libre aun sin corriente. En B1 continuar al banco de trabajo. |

En `objective()` evaluar primero el final y el acceso ya abierto. Ante un corte, pedir corriente solo para el siguiente paso que realmente la necesite. La inspección del retrato y el botón mecánico siguen disponibles tras 02. Mantener los dos niveles de ayuda cada 45 segundos activos. Cambiar de objetivo descarta pistas anteriores. Reabrir la radio o el cuaderno no reinicia el tiempo. Sustituir `notes`, `notebook`, `number` y `frequency_hint` por indicaciones de ubicación o de mensaje pendiente.

## R3c · Interrupciones, escucha y consulta

Hoy `_receive_call()` consume la estación antes de iniciar el WAV y la advertencia se marca al arrancar. Aplicar el contrato de R3a a ambos mensajes y reutilizarlo en el subsuelo.

1. **Solicitar.** Evaluar condiciones antes de reproducir. Conservar la solicitud si hay una inspección, un resumen o una transición pendiente. Identificar el intento por partida, mensaje, emisor y número de intento. Permitir un solo intento activo.
2. **Reproducir.** Dar prioridad a la voz sobre pensamientos y ruidos incidentales. Sincronizar cada subtítulo con la posición del clip, incluso con Master silenciado. Pausar congela ambos. Al terminar el primer plano de 01, asegurar inteligibilidad desde la cocina. Comprobar alcance por zona de escucha aunque Master esté silenciado. Si Brian sale del alcance definido, interrumpir y dejar disponible el mensaje en lugar de darlo por oído.
3. **Completar.** Aceptar solo el fin natural del clip y del intento vigentes con la fuente disponible. Marcar una sola vez, actualizar objetivo y habilitar la transcripción. Mantener legible el último subtítulo. La animación, un temporizador o la mera apertura nunca completan una escucha.
4. **Interrumpir.** Invalidar antes de fundir. Limpiar subtítulos del emisor, conexiones, espera y cámara. Conservar completados. Reintentar desde la primera frase al volver a condiciones válidas, automáticamente para 01 y al consultar para 02. Al salir al menú desechar la partida. Una devolución tardía no afecta al siguiente intento.
5. **Consultar.** Mostrar únicamente los textos completados desde las mismas marcas del audio. En el primer plano, separar «Escuchar mensaje pendiente», «Mensajes anteriores» y «Cerrar» cuando corresponda. La consulta no reproduce la voz ni dispara eventos. Restaurar cámara, cursor, foco y movimiento mediante [InteractionController](../scripts/player/interaction_controller.gd).

## R3d · Pruebas y entrega

| Cobertura | Cambio respecto de R2d |
|---|---|
| `intro_voice`, `arrival`, `reveal` | Validar la nueva locución y resumen, visita temprana, inspección durante encendido, salto, pausa y pérdida de luz. |
| `foundation`, `chapter_one`, `notes` | Cortar antes y después de completar cada mensaje. Verificar objetivos, ayudas sin datos prematuros, lectura opcional, foto anticipada y cancelación del marco. |
| `radio`, `radio_audio` | Sustituir las pruebas de búsqueda en la ruta V3 por frecuencia fija, reintento y consulta. Cortar al inicio, entre frases, en la última, justo después del fin y durante un fundido anterior. Probar pausa, salir al patio, volver y empezar otra partida. |
| `mobile_controls`, `ux_regressions` | Consultar y cerrar con toque, teclado y acción reasignada. Comprobar foco, control restaurado y texto legible a 960×540, 1280×720 y pantalla ancha. |
| [route](../tests/route_check.gd) | Desacoplar atajo, lectura y silencio. Sustituir los doce pasos, las esperas fijas y la advertencia final por entradas reales y comprobaciones del objetivo, una escucha completa por ID, un marco, un botón y salida limpia. |

Ejecutar pasillo sin lectura con sonido, taller sin lectura en silencio, taller con lectura temprana y sonido, y pasillo con lectura posterior a 02 en silencio. Visitar antes el retrato en al menos una partida. Esperar transiciones con límite y diagnóstico del intento activo. [El ejecutor](../tools/test.sh) usa 60 FPS fijos para `route` y 60 segundos de límite por suite. Separar los casos si exceden el límite. Medir el final de los WAV en tiempo real en `radio_audio` e `intro_voice`. Si la ruta depende del reloj de audio real, adaptar también su modo y límite.

```sh
tools/test.sh foundation radio_audio
tools/test.sh intro_voice arrival reveal chapter_one notes radio
tools/test.sh mobile_controls ux_regressions route
tools/test.sh
```

- [ ] Repetir las pruebas de interfaz a 30, 60, 120 y 144 FPS. Hacer una importación limpia y revisar exportación sin dependencias de las estaciones retiradas.
- [ ] Probar la ruta sin ayuda y sin audio. Registrar cómo entendió el pedido, dónde buscó el acceso y si pudo recuperar una frase perdida.
- [ ] Actualizar [implementación](CHAPTER1_IMPLEMENTATION.md), [registro](CHAPTER1_PROGRESS.md#registro-de-pruebas), [voces](../VOICES.md), README y roadmap con lo verificado. Registrar por separado texto provisional, tomas escuchadas, controles simulados y pruebas en dispositivo.

**Cierre de R3.** Ambos caminos físicos llegan al corte de demo sin buscar una frecuencia. El marco permanece bloqueado hasta el final de 02. Los mensajes interrumpidos se recuperan y los completados solo se consultan. R4 verifica que el escenario explique de dónde salió la llamada.
