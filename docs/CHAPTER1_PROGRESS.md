# Episodio 1 — La casa todavía escucha

Seguimiento de las cinco mejoras propuestas para el prototipo. Las casillas reflejan el avance del rediseño. La [implementación actual](CHAPTER1_IMPLEMENTATION.md) ya incluye el fusible, el dial, la foto y el acceso oculto.

El [plan de implementación de las versiones 0.2 a 0.6](EPISODE_1_ROADMAP.md) detalla el orden de trabajo, las dependencias y las pruebas de cada entrega. Incluye también rendimiento, accesibilidad, partidas guardadas y controles para Android.

## Estado actual · 23 de diciembre de 2026

- [x] **Foundation (F1–F3).** Pruebas aisladas, mediciones y separación de responsabilidades del capítulo. [Informe de validación](FOUNDATION_VALIDATION.md).
- [x] **0.2 · R1.** Controles, audio y ayudas contextuales. Subtítulos centrados al pie de la pantalla en la intro y durante la partida. [Pruebas de pantalla](#registro-de-pruebas).
- [x] **0.2 · R2a.** La transmisión de 88,7 MHz incluye el audio y los [tiempos de sus tres fragmentos](../VOICES.md#voz-de-la-radio).
- [x] **0.2 · [R2b](EPISODE_1_ROADMAP.md#r2b).** Dial en décimas, tres señales y espera de 0,4 s. Solo 88,7 MHz permite mover el marco.
- [x] **0.2 · [R2c](EPISODE_1_ROADMAP.md#r2c).** Receptor en primer plano, escala iluminada y sintonía con teclado, mouse o pantalla táctil.
- [x] **0.2 · [R2d](EPISODE_1_ROADMAP.md#r2d).** Estática y zumbido continuos, voz filtrada entre estaciones y subtítulos sincronizados con cada frase.
- [ ] **Siguiente paso · [R3](EPISODE_1_ROADMAP.md#r3).** Revisar la propuesta de sintonía libre para que Brian pueda encontrar la señal por oído o mediante el cuaderno. Hoy la lectura sigue siendo obligatoria.

Las dos rutas automáticas pasan por el pasillo o por el taller. Ambas requieren el cuaderno. Queda probar con una persona sin guía, escuchar las voces en contexto y [grabar la pista del armario](../VOICES.md).

### Avances de la versión 0.6

- [x] **U1.** Compartir los ajustes gráficos avanzados entre el menú principal y la pausa. Conservar las preferencias y restablecerlas al volver a elegir un perfil.
- [x] **U2.** Agregar controles táctiles de movimiento, cámara, interacción y linterna en Android.
- [x] **U2.** Ocultar los controles de exploración durante los primeros planos. Permitir el arrastre de la perilla y la escala y el cierre táctil del receptor.
- [ ] **U2.** Agregar botones de ±0,1 MHz y completar los controles de carrera, pausa e inspección. Probar una partida solo con la pantalla táctil en un dispositivo real.
- [x] **U3.** Verificar el paquete ARM64 y la firma de los APK de depuración y de lanzamiento. Queda probar la instalación y la actualización en un teléfono.

## Progreso general

- [ ] 1. Reescribir y ampliar la progresión narrativa. **En validación.**
- [ ] 2. Convertir la radio en una herramienta de investigación. **En curso.**
- [ ] 3. Incorporar inspección de objetos, documentos y puzzles. **En curso.**
- [ ] 4. Implementar eventos paranormales y cambios ambientales. **En curso.**
- [ ] 5. Construir la primera habitación del sótano y el nuevo final.

Marcá cada tarea al verificarla. Para cerrar una mejora, completá sus tareas, probá el criterio de cierre y registrá el resultado al final del documento. Después marcá la casilla del resumen.

## 1. Progresión narrativa

[Plan de trabajo, guion y pruebas](CHAPTER1_NARRATIVE_PLAN.md)

- [x] Revisar los cambios propuestos con la [biblia narrativa](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md), especialmente la sintonía libre y el nuevo final. Documentar allí las decisiones aprobadas.
- [x] Escribir el mensaje interrumpido de la llegada y su continuación en el sótano.
- [x] Integrar la intro de 20 segundos con audio ambiente y subtítulos sincronizados con el celular. Verificar la transición a la casa y el resumen de Brian al omitirla.
- [x] Incorporar la locución del mensaje inicial y comprobar la sincronización con los subtítulos.
- [x] Centrar los subtítulos al pie de la pantalla en la intro y durante la partida. Mantenerlos legibles al abrir una nota o una foto.
- [x] Distribuir indicios de la desaparición de los padres entre la entrada, la cocina y el estudio.
- [x] Definir qué descubre Brian en cada acto y qué pistas son opcionales.
- [x] Reemplazar las instrucciones inmediatas por pensamientos que den pistas graduales si el jugador se traba.
- [ ] Escuchar las voces en contexto y revisar pronunciación, expresividad y volumen frente al ambiente. Repetir el recorrido sin audio para comprobar los subtítulos.
- [ ] Observar una primera partida sin guía y registrar respuestas, duración y bloqueos.

**Cierre.** En una primera partida sin guía, el jugador puede explicar por qué volvió Brian y qué investigaban sus padres. La identidad de la mujer sigue abierta.

## 2. Radio e investigación

- [x] Completar [R1](EPISODE_1_ROADMAP.md#radio) con controles contextuales, mezcla de voces y ambiente, subtítulos independientes y ayudas que respetan la pausa y las inspecciones.
- [x] Variar el sonido del dial y el indicador con la cercanía a la señal. Cortar la interferencia del dial cuando entra la voz.
- [x] Conservar la frecuencia al cerrar y reabrir el dial. Empezar una partida nueva en 87,5 MHz.
- [x] **R2a.** Asociar a cada transmisión su audio, subtítulos con tiempos, ancho de recepción, tiempo de espera y notas internas.
- [x] **R2b · Dial y selección de estaciones.** Verificar cada cambio con `tools/test.sh radio radio_audio foundation chapter_one route`.
  - [x] **Dial en décimas enteras.** Comprobar los límites de 875 a 900 y los doce pasos de 87,5 a 88,7 MHz. Conservar la frecuencia al reabrir y reiniciarla al comenzar otra partida.
  - [x] **Catálogo.** Elegir la estación habilitada más cercana. Desempatar por prioridad y luego por identificador. Ajustar la intensidad según el ancho de recepción de cada señal.
  - [x] **Espera de sintonía.** Comprobar que se puede pasar de largo por 88,7 MHz, volver y escuchar la llamada al permanecer 0,4 s en la señal. Cerrar el dial antes debe cancelar la espera.
- [x] Sintonizar los [fragmentos opcionales](../VOICES.md#voz-de-la-radio) de 88,5 y 89,8 MHz sin habilitar el movimiento del marco. La toma de 89,8 es provisional.
- [x] **R2c · Receptor físico.**
  - [x] Sincronizar la perilla y la aguja con las 26 posiciones de la escala. Variar la iluminación y el medidor según la intensidad de la señal.
  - [x] Encuadrar el receptor del escritorio y reservar espacio para los subtítulos. Con movimiento de cámara desactivado, mostrar el primer plano fijo desde el inicio.
  - [x] Avanzar de a una décima o mantener la tecla para recorrer la banda. Seleccionar una marca y arrastrar la escala o la perilla con mouse o pantalla táctil. Recuperar la cámara, el cursor y el foco al salir.
- [x] **R2d · Recepción continua.**
  - [x] Mantener los bucles de estática y zumbido durante la sintonía. Reservar la ráfaga de un segundo para el encendido.
  - [x] Graduar el ruido, la voz filtrada y el medidor con la intensidad de la señal. Evitar que un recorte revele la pista de la foto o cuente como estación escuchada.
  - [x] Mostrar las tres frases de la llamada según la posición del audio. Comprobar la pausa, el silencio y la relectura posterior.
  - [x] Apagar el sonido gradualmente al cambiar de frecuencia, cerrar el dial o perder corriente. Cancelar los subtítulos pendientes y devolver el control al jugador.
- [ ] Agregar transmisiones opcionales con pistas sobre los padres y subtítulos que reflejen la recepción.
- [ ] **R3.** Permitir descubrir 88,7 MHz por experimentación o mediante las notas del estudio.
- [ ] **R4.** Emitir tres golpes y el sonido de un vaso que se rompe antes de que ocurran en la casa. Coordinar la secuencia con la mejora 4.

**Cierre.** Llegar a 88,7 MHz por experimentación y mediante el cuaderno. En ambas partidas se puede avanzar sin perder pistas esenciales ni repetir eventos únicos.

## 3. Objetos, documentos y puzzles

- [x] Abrir y cerrar desde ambos lados las seis puertas de la casa, incluidas las dos del cuarto de herramientas. Mantener despejado el paso junto al escritorio.
- [x] Recoger la linterna apagada y encontrar el repuesto en la bandeja inferior del armario.
- [x] Animar cada lectura y ampliar la lista de compras, el cuaderno y la nota del pasaje. Mantener las cifras ocultas hasta la advertencia.
- [x] Ampliar por separado la foto familiar y la de Brian junto al río. Al comparar ambas, Brian reconoce la tinta azul.
- [x] Permitir mover el marco familiar después de la transmisión de 88,7 MHz. Verificar que Esc cancela y E descubre el botón, incluso si se examinó la foto antes.
- [ ] Permitir acercar, girar y devolver objetos para inspeccionar ambas caras.
- [ ] Crear un tablero con tres circuitos y capacidad para dos. Permitir corregir cualquier combinación.
- [ ] Convertir el cuaderno en un registro de experimentos con pistas para deducir la frecuencia.
- [ ] Conectar el dibujo infantil, el reverso de la foto y el botón oculto con un recuerdo de Brian.

**Cierre.** El jugador puede deducir cómo abrir el acceso, incluso si examinó la foto antes de escuchar la transmisión o dejó el estudio sin corriente.

## 4. Eventos paranormales y ambiente

- [x] Añadir lluvia al menú principal y sonidos de navegación y selección a los menús.
- [x] Colgar el reloj sobre el escritorio de entrada y separar la madera del revoque en las dos ventanas de la entrada.
- [x] Agregar ventanas en la cocina, el cuarto de herramientas, el estudio y el pasillo. Mantener visibles las fotografías y despejar la caja de fusibles.
- [x] Integrar las [79 texturas PBR](../assets/textures_pbr/README.md) y ajustar el detalle según la calidad gráfica. Comprobar la importación antes de jugar desde el proyecto.
- [x] Incorporar tormenta nocturna, lluvia en las ventanas, pisadas según el suelo y crujidos ocasionales dentro de la casa. Atenuar el ambiente durante las voces.
- [ ] Definir los cambios de luz, sonido y objetos para la llegada, la vuelta de la electricidad, la primera conexión y la señal estable.
- [ ] Hacer que el reloj detenido a las 03:17 avance tras el primer aviso y vuelva a esa hora más adelante.
- [ ] Reproducir en la entrada y la cocina los sonidos anticipados por la radio, en el mismo orden.
- [ ] Agregar eventos opcionales al revisitar habitaciones, como el teléfono sin línea que empieza a sonar.
- [ ] Evitar que los eventos tapen diálogos importantes o se repitan al cruzar un umbral.

**Cierre.** Probar una partida directa y otra con retrocesos. La anticipación de la radio se entiende en ambas y ningún evento opcional bloquea el avance.

## 5. Sótano y final

- [ ] Extender la escalera hasta una habitación explorable con equipos de transmisión y una grabadora.
- [ ] Preparar la cinta del padre y permitir que el jugador la reproduzca.
- [ ] Retomar el mensaje de la llegada y revelar la advertencia que quedó cortada.
- [ ] Encender el indicador «TRANSMITIENDO» y reproducir la voz de Brian antes de que hable.
- [ ] Mover el cierre del episodio al final de la transmisión y verificar la transición a créditos.

**Cierre.** Bajar las escaleras permite seguir jugando. La secuencia final ocurre una sola vez y preserva el misterio de la mujer.

## Registro de pruebas

En las partidas completas, registrar la duración y dónde hicieron falta ayudas. El objetivo propuesto es de 20 a 30 minutos.

| Fecha | Mejora o recorrido | Resultado y pendientes | Commit o evidencia |
|---|---|---|---|
| 2026-12-23 | U3 · Android | Godot 4.8 generó ambos APK para `arm64-v8a`. Se conservó `com.luchorocha.thelastfrequenct`, versión 1.0.0 (1). `apksigner` validó ambas firmas. El certificado de lanzamiento coincide con la nueva clave y el APK pasó `zipalign`. La prueba de actualización requiere dos versiones con la misma firma. | `e5ac5dd` · [Firma de Android](../README.md#android-release-signing) |
| 2026-12-23 | R2d · Recepción continua | Pasaron las 16 suites con una importación limpia. La prueba del dial pasó a 30, 60, 120 y 144 FPS. Con y sin sonido, las frases aparecieron dentro de 0,1 s de sus marcas. Los dos recorridos terminaron sin recuperaciones. Se simularon cortes de corriente durante el encendido, la espera, el recorte y la llamada. La recuperación de una llamada incompleta queda para R3. | [Mezcla y subtítulos](../tests/radio_audio_check.gd) · [Dial](../tests/radio_check.gd) · [Encendido](../tests/reveal_check.gd) |
| 2026-12-23 | R2c · Receptor físico | Pasaron las 15 suites con una importación limpia y la de radio a 30, 60, 120 y 144 FPS. En Vulkan se verificaron las 26 posiciones, el arrastre y el cierre en cinco resoluciones entre 960 × 540 y 1920 × 1080, incluidas 4:3 y 21:9. Los dos recorridos terminaron sin recuperaciones. Los gestos táctiles se simularon. Falta la prueba en un teléfono. | `03306a7` · `46dec2c` · `b518082` · `95b38d8` · `c1423a8` · `1fb20d4` · [Radio](../tests/radio_check.gd) · [Cámara](../tests/foundation_check.gd) |
| 2026-12-23 | R2b · Sintonía | Pasaron las 15 suites con una importación limpia. La prueba de radio pasó a 30, 60, 120 y 144 FPS. En Vulkan se verificó el barrido hasta 89,8 MHz y la vuelta a 88,7 MHz. Los recorridos a 60 Hz terminaron sin recuperaciones, en 2844 cuadros con audio (47,40 s) y 2641 en silencio (44,02 s). | [Radio](../tests/radio_check.gd) · [Recorridos](../tests/route_check.gd) |
| 2026-12-23 | Gráficos y Android | Pasaron las 14 suites de Godot con una importación limpia de `697a99f`. La prueba de Android simula los toques. Queda verificar el APK en un teléfono. | [Controles](../tests/mobile_controls_check.gd) · [Menús](../tests/phase1_check.gd) · [Gráficos](../tests/graphics_check.gd) |
| 2026-12-22 | Subtítulos | Pasaron las 13 suites tras los cambios de interfaz. Se revisaron la intro, el resumen, la lectura y la llamada. Se comprobó la foto con el subtítulo de la radio en seis resoluciones, de 960 × 540 a 1920 × 1080, incluidas 4:3 y 21:9. | `1cdde84` · `85d68df` · [Notas](../tests/notes_check.gd) · [Capítulo](../tests/chapter_one_check.gd) · [Intro](../tests/intro_voice_check.gd) |
| 2026-12-22 | R2a · Llamada de 88,7 MHz | Pasaron las 13 suites tras `71500b4`. Se conservaron el texto completo, la grabación, los requisitos y la reproducción única. Ambos recorridos terminaron en 2821 y 2618 cuadros, sin recuperaciones. | [Datos](../tests/foundation_check.gd) · [Capítulo](../tests/chapter_one_check.gd) · [Recorridos](../tests/route_check.gd) |
| 2026-12-22 | Base para R2 | Pasaron las 13 suites de Godot desde una importación limpia de `23f1749`. La intro se probó completa, al omitir durante la locución y al omitir en el primer cuadro. | [Pruebas](../tools/test.sh) · [Intro](../tests/intro_voice_check.gd) |
| 2026-12-22 | Cinemática y texturas | Con Vulkan, omitir en el primer cuadro permitió caminar 2,60 m en el patio. Al retirar una textura de la caché en una copia de prueba, el menú identificó el archivo y evitó cargar la casa incompleta. | [Cinemática](../tests/intro_voice_check.gd) · [Materiales](../tests/graphics_check.gd) |
| 2026-12-22 | Puertas de servicio | Los dos recorridos a 60 Hz terminaron sin recuperaciones. Pasillo con audio en 2821 cuadros (47,02 s) y taller en silencio en 2618 (43,63 s). | [Casa](../tests/house_check.gd) · [Recorridos](../tests/route_check.gd) |
| 2026-12-22 | Ventanas y tormenta | Se verificaron los cuatro huecos, las colisiones y el acceso a los objetos. Las seis ventanas mantienen sus gotas y su sonido al reanudar la partida. Se revisaron las vistas con y sin electricidad en las tres calidades gráficas. | [Casa](../tests/house_check.gd) · [Gráficos](../tests/graphics_check.gd) · [Tormenta](../tests/storm_check.gd) |
| 2026-12-22 | R1 · Patio, puertas, armario y radio | Los dos recorridos automáticos llegaron al final sin recuperaciones. Por el pasillo con audio fueron 2761 cuadros de física (46,02 s) y por el cuarto de herramientas en silencio, 2518 (41,97 s). Ambos a 60 Hz, sin intro. | [Recorridos](../tests/route_check.gd) · [Puertas](../tests/house_check.gd) · [Llegada](../tests/arrival_check.gd) |
| 2026-12-22 | R1 · Audio y lectura | Pasaron las 13 suites desde una importación limpia. Se verificaron la prioridad de las voces, las tres lecturas, la pausa y la cancelación. Queda grabar la pista nueva del armario y observar una partida sin guía. | [Lectura](../tests/notes_check.gd) · [Capítulo](../tests/chapter_one_check.gd) · [Voces](../VOICES.md) |
| 2026-12-19 | Foundation · Patio a escaleras con audio y en silencio | Los dos recorridos automáticos llegaron al menú final en 2309 cuadros de física (38,48 s a 60 Hz, sin intro), sin ayudas temporizadas ni recuperaciones. Coinciden con `8a0d033`. Sigue pendiente medir una primera partida humana. | [Prueba de recorrido](../tests/route_check.gd) · [Resultados](FOUNDATION_VALIDATION.md) |
| 2026-12-17 | 1 · Recorrido directo y exploración anticipada | Pruebas automáticas aprobadas. Video y fotos integrados. Pendiente una primera partida sin guía. | [Prueba del capítulo](../tests/chapter_one_check.gd) |
| 2026-12-17 | 1 · Intro completa y omitida | En tiempo real, las dos rutas llegan a la casa. Brian recuerda el mensaje solo al omitir la intro. | [Cinemática](../scripts/menu/intro_cinematic.gd) |
| 2026-12-17 | 3 · Fotografías | Pasaron la comparación opcional, la cancelación y el acceso por el botón oculto. | [Prueba del capítulo](../tests/chapter_one_check.gd) |
| 2026-12-17 | 1 · Mensaje del celular | La voz de Valentina y los subtítulos se activan durante el video. Omitirlo detiene la voz y conserva el resumen. | [Prueba de locución](../tests/intro_voice_check.gd) |
