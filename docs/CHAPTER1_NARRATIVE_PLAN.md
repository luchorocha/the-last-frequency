# Mejora 1 — Progresión narrativa de La casa todavía escucha

**Estado** · En validación. El guion de abajo conserva las propuestas iniciales. Consultá la [implementación actual](CHAPTER1_IMPLEMENTATION.md) para ver qué se integró. La [biblia narrativa](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md) sigue siendo la referencia de continuidad.

**Objetivo de la primera partida** · Que el jugador pueda contar por qué volvió Brian, qué investigaban sus padres y qué oyó para pensar que la señal lo conoce. Debería poder sostener esa interpretación incluso si pasó de largo todas las pistas opcionales.

## 1. Resolver la continuidad antes de grabar

| Punto | Situación actual | Decisión propuesta |
|---|---|---|
| Llegada | La mujer pide que Brian vuelva. Se puede saltar la cinemática. | Interrumpir una advertencia y recuperar el motivo del viaje con un pensamiento si se omitió la escena. |
| Cuaderno | La biblia limita la pista a 88,7 MHz. Brian menciona un dibujo que el jugador no vio. | Eliminar esa referencia de todos los pensamientos. Usar la voz para guiar hacia la foto. Reservar el dibujo físico para la mejora 3. |
| Sintonía | La transmisión requiere haber leído el cuaderno. | Conservar el requisito durante esta entrega. Preparar una reacción que funcione sin haber leído nada para la sintonía libre de la mejora 2. |
| Escaleras | La biblia incluye «Ya no podemos apagarla». El cierre en pantalla pasa directamente a la voz. | Incorporar la nota al acceso y conservar la secuencia actual con sus controles de salida. Escribir ahora la continuación para el sótano y activarla en la mejora 5. |

Antes de implementar, registrar en la sección del capítulo de la biblia los cambios de guion acordados. Mantener abiertas la identidad de la mujer, la suerte de los padres y la procedencia de la primera advertencia.

## 2. Escribir el recorrido y distribuir las pistas

| Momento | Qué hace el jugador | Qué aprende por el recorrido principal | Detalle opcional |
|---|---|---|---|
| Llegada | Escucha el mensaje y entra. | Una desconocida sabe su nombre y le pidió buscar algo en la casa de sus padres. | En la entrada siguen colgadas las dos llaves de uso diario. |
| Casa a oscuras | Busca el repuesto y restablece la corriente en la cocina. | Nadie lo recibe. Alguien le dice «No deberías haber vuelto» desde el fondo. | Dos platos servidos y una silla apartada sugieren una interrupción. |
| Estudio | Examina el cuaderno y prueba 88,7 MHz. | Brian reconoce la letra de ambos padres junto a varias mediciones de la misma señal. | Dos anotaciones con distintas fechas registran la misma hora. |
| Pasillo | Relaciona la segunda transmisión con la foto, desplaza el marco y pulsa el botón. | La voz conoce un detalle de su infancia. Sus padres ocultaron un acceso en la casa. | Si ya miró la foto, Brian recuerda dónde está. |
| Escalera | Lee la nota al abrirse el panel y se acerca a los escalones. | Alguien intentó apagar algo sin éxito. Desde abajo lo llaman por su nombre. | Dejar un silencio antes de que se repita la advertencia del estudio. |

Las llaves, los platos y las anotaciones adicionales se pueden examinar en cualquier orden. Ninguno debe habilitar el siguiente paso. Si el jugador llega temprano al estudio, permitir reconocer la letra y consultar otra vez la frecuencia al volver la luz.

### Borrador de las líneas centrales

**Mensaje de llegada** 
«Brian… necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar. Y si escuchás mi voz ahí adentro…» [corte]

**Brian, solo si se saltó el mensaje** 
«¿Cómo sabía mi nombre esa mujer? Dijo que algo les pasó a mis padres y que tenía que buscar algo acá.»

**Brian, al leer el cuaderno** 
«Esa es la letra de papá. Y estos números al margen… son de mamá. Los dos estaban siguiendo la misma señal.»

**Segunda transmisión en 88,7 MHz** 
«Brian… en la foto del pasillo, tu papá te lleva en hombros. Mirá debajo de vos.»

Verificar que la imagen coincida con la frase antes de grabarla. Si el encuadre no muestra esa pose, usar «Brian… en el pasillo todavía está la foto de ustedes tres. Mirá detrás del marco». Mantener la pista en los subtítulos.

**Continuación reservada para el sótano** 
Reutilizar el audio de llegada hasta el corte. Esta vez la frase termina con «…no me contestes». No identificar a quien habla ni explicar el mecanismo de la señal.

## 3. Dar ayudas según el progreso

Probar primero con 45 y 90 segundos de exploración activa sin avances. Son valores iniciales para ajustar durante las pruebas. La primera pista orienta y la segunda señala una acción concreta.

| Paso pendiente | Primera pista | Segunda pista |
|---|---|---|
| Encontrar el repuesto | «Papá guardaba repuestos en casa.» | «Me falta revisar la mesa de la habitación de la entrada.» |
| Instalar el fusible | «¿Dónde estaba el tablero?» | «Voy a mirar en la cocina.» |
| Encontrar la radio | «La voz venía del fondo.» | «Queda el estudio, al final del pasillo.» |
| Investigar la señal | «Papá anotaba todo.» | «Hay un cuaderno al lado del receptor.» |
| Sintonizar | «Los dos marcaron el mismo número.» | «Voy a probar con 88,7.» |
| Abrir el acceso | «Esa foto me suena.» | «Voy a revisar el marco del pasillo.» |
| Pulsar el botón | «Hay algo detrás del marco.» | «Ese botón podría mover el panel.» |

- Reiniciar el contador al cambiar de objetivo. Descartar las ayudas pendientes del paso anterior y emitir cada nivel una sola vez por partida.
- Suspender el contador durante la pausa, la lectura, las cinemáticas y las voces. Con el dial abierto, permitir únicamente la ayuda de sintonía entre transmisiones.
- Conservar respuestas breves a interacciones directas. Si ya examinó la foto, sustituir «Esa foto me suena» por «Es la que vi en el pasillo».
- Comprobar la ubicación y el aspecto del repuesto en la escena antes de cerrar el texto de la ayuda.

## 4. Orden de implementación

1. **Guion y continuidad.** Cerrar líneas y condiciones de reproducción. Registrar las decisiones en la biblia y preparar una tabla de voces en [VOICES.md](../VOICES.md).
2. **Llegada.** En `scripts/menu/intro_cinematic.gd` y `scripts/world/arrival.gd`, distinguir reproducción completa de salto y evitar que se superpongan el mensaje y el pensamiento.
3. **Recorrido.** En `scripts/world/chapter_one.gd`, reutilizar las interacciones y estados existentes para las pistas ambientales, la lectura del cuaderno y la nota. Actualizar `resources/transmissions/chapter_one_call.tres` junto con su audio.
4. **Ayudas.** Centralizar la selección de pensamientos por objetivo. Revisar los mensajes al interactuar antes de tiempo para que no adelanten las soluciones.
5. **Voces y pruebas.** Probar primero con texto, verificar referencias visuales, generar las voces definitivas y cotejar cada WAV con sus subtítulos. Probar de nuevo con sonido y en silencio.

## 5. Validación y cierre

- [x] Completar el recorrido directo sin pistas opcionales en la prueba automática del capítulo.
- [x] Introducción salteada. Se recupera el motivo del viaje una sola vez.
- [ ] Foto y estudio visitados antes de restaurar la luz. Ninguna frase presupone información que Brian todavía no recibió.
- [ ] Espera, pausa y avance justo antes de cada ayuda. No se repiten pistas, no se pisan voces y no se escucha una solución obsoleta.
- [ ] Partida sin audio. Los subtítulos conservan las pistas necesarias para terminar.
- [x] Repetir las pruebas de pausa, revelación de la radio y salida al menú principal.
- [ ] Observar una primera partida sin intervenir. Al terminar, preguntar «¿Por qué volvió Brian?», «¿Qué hacían sus padres?» y «¿Qué escuchaste que te hizo pensar eso?». Anotar respuestas y bloqueos sin sugerir interpretaciones.

Registrar resultados en el [checklist del episodio](CHAPTER1_PROGRESS.md). Cerrar la mejora cuando el recorrido sea comprensible sin guía, las respuestas se apoyen en pistas del juego y la identidad de la mujer siga abierta.
