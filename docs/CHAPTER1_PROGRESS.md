# Episodio 1 — La casa todavía escucha

Seguimiento de las cinco mejoras propuestas para el prototipo. Las casillas reflejan el avance del rediseño. La [implementación actual](CHAPTER1_IMPLEMENTATION.md) ya incluye el fusible, el dial, la foto y el acceso oculto.

El [plan de implementación de las versiones 0.2 a 0.6](EPISODE_1_ROADMAP.md) detalla el orden de trabajo, las dependencias y las pruebas de cada entrega. Incluye también rendimiento, accesibilidad, partidas guardadas y controles para Android.

## Progreso general

- [ ] 1. Reescribir y ampliar la progresión narrativa. **En validación.**
- [ ] 2. Convertir la radio en una herramienta de investigación.
- [ ] 3. Incorporar inspección de objetos, documentos y puzzles. **En curso.**
- [ ] 4. Implementar eventos paranormales y cambios ambientales.
- [ ] 5. Construir la primera habitación del sótano y el nuevo final.

Marcá cada tarea al verificarla. Para cerrar una mejora, completá sus tareas, probá el criterio de cierre y registrá el resultado al final del documento. Después marcá la casilla del resumen.

## 1. Progresión narrativa

[Plan de trabajo, guion y pruebas](CHAPTER1_NARRATIVE_PLAN.md)

- [x] Revisar los cambios propuestos con la [biblia narrativa](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md), especialmente la sintonía libre y el nuevo final. Documentar allí las decisiones aprobadas.
- [x] Escribir el mensaje interrumpido de la llegada y su continuación en el sótano.
- [x] Integrar la intro de 20 segundos con audio ambiente y subtítulos sincronizados con el celular. Verificar la transición a la casa y el resumen de Brian al omitirla.
- [x] Incorporar la locución del mensaje inicial y comprobar la sincronización con los subtítulos.
- [x] Distribuir indicios de la desaparición de los padres entre la entrada, la cocina y el estudio.
- [x] Definir qué descubre Brian en cada acto y qué pistas son opcionales.
- [x] Reemplazar las instrucciones inmediatas por pensamientos que den pistas graduales si el jugador se traba.
- [ ] Escuchar las voces en contexto y revisar pronunciación, expresividad y volumen frente al ambiente. Repetir el recorrido sin audio para comprobar los subtítulos.
- [ ] Observar una primera partida sin guía y registrar respuestas, duración y bloqueos.

**Cierre.** En una primera partida sin guía, el jugador puede explicar por qué volvió Brian y qué investigaban sus padres. La identidad de la mujer sigue abierta.

## 2. Radio e investigación

- [ ] Hacer que la estática, las voces y el indicador de señal respondan al movimiento del dial.
- [ ] Agregar transmisiones opcionales con pistas sobre los padres y subtítulos que reflejen la recepción.
- [ ] Permitir descubrir 88.7 MHz por experimentación o mediante las notas del estudio.
- [ ] Emitir tres golpes y el sonido de un vaso que se rompe antes de que ocurran en la casa. Coordinar la secuencia con la mejora 4.

**Cierre.** Probar ambas rutas a 88.7 MHz. En las dos se puede avanzar sin perder pistas esenciales ni repetir eventos únicos.

## 3. Objetos, documentos y puzzles

- [x] Ampliar por separado la foto familiar y la de Brian junto al río. Al comparar ambas, Brian reconoce la tinta azul.
- [x] Permitir mover el marco familiar después de la transmisión de 88,7 MHz. Verificar que Esc cancela y E descubre el botón, incluso si se examinó la foto antes.
- [ ] Permitir acercar, girar y devolver objetos para inspeccionar ambas caras.
- [ ] Crear un tablero con tres circuitos y capacidad para dos. Permitir corregir cualquier combinación.
- [ ] Convertir el cuaderno en un registro de experimentos con pistas para deducir la frecuencia.
- [ ] Conectar el dibujo infantil, el reverso de la foto y el botón oculto con un recuerdo de Brian.

**Cierre.** El jugador puede deducir cómo abrir el acceso, incluso si examinó la foto antes de escuchar la transmisión o dejó el estudio sin corriente.

## 4. Eventos paranormales y ambiente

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
| 2026-12-19 | Foundation · Patio a escaleras con audio y en silencio | Los dos recorridos automáticos llegaron al menú final en 2309 cuadros de física (38,48 s a 60 Hz, sin intro), sin ayudas temporizadas ni recuperaciones. Coinciden con `8a0d033`. Sigue pendiente medir una primera partida humana. | [Prueba de recorrido](../tests/route_check.gd) · [Resultados](FOUNDATION_VALIDATION.md) |
| 2026-12-17 | 1 · Recorrido directo y exploración anticipada | Pruebas automáticas aprobadas. Video y fotos integrados. Pendiente una primera partida sin guía. | [Prueba del capítulo](../tests/chapter_one_check.gd) |
| 2026-12-17 | 1 · Intro completa y omitida | En tiempo real, las dos rutas llegan a la casa. Brian recuerda el mensaje solo al omitir la intro. | [Cinemática](../scripts/menu/intro_cinematic.gd) |
| 2026-12-17 | 3 · Fotografías | Pasaron la comparación opcional, la cancelación y el acceso por el botón oculto. | [Prueba del capítulo](../tests/chapter_one_check.gd) |
| 2026-12-17 | 1 · Mensaje del celular | La voz de Valentina y los subtítulos se activan durante el video. Omitirlo detiene la voz y conserva el resumen. | [Prueba de locución](../tests/intro_voice_check.gd) |
