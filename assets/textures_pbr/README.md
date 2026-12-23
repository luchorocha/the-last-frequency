# The Last Frequency — texturas PBR

## Contenido

Hay 15 materiales de superficie. Cada carpeta contiene mapas PNG con los mismos nombres base que las texturas originales.

- Albedo, RGB en sRGB.
- Normal, RGB en espacio tangente con Y positiva (convención OpenGL).
- Roughness y AO, escala de grises lineal de 8 bits.
- Height, escala de grises lineal de 16 bits. Blanco indica mayor altura.
- Metallic, cuando corresponde. El latón es metálico. La pintura es mayormente dieléctrica, con metal expuesto en los arañazos.

Se entregan en 2048 × 2048, salvo floor_wood, plaster_wall y stone, en 4096 × 4096. La carpeta special conserva el encuadre de flashlight_cookie (2048 × 2048) y night_backdrop (4096 × 2048). Son imágenes de proyección y fondo, sin mapas PBR ni repetición.

## Uso en Godot

Los 79 PNG incluyen su configuración de importación. Desde la raíz del proyecto ejecutá `godot --headless --import` antes de jugar desde la terminal. También podés abrir el proyecto en el editor y esperar a que termine la importación. Godot genera los archivos locales de `.godot/imported/` para escritorio y móvil.

Los mapas se usan en `materials/` con mipmaps y compresión de memoria de video. El color, las normales y la altura se importan a 2048 píxeles en pisos, paredes, machimbre, muebles, terreno y piedra, y a 1024 en las demás superficies. Rugosidad y oclusión usan la mitad de esa resolución. La linterna usa una proyección de 1024 y el cielo un fondo de 2048 × 1024.

Los tres perfiles usan color, normales, rugosidad y metal cuando corresponde. Baja desactiva el relieve. Media y Alta incorporan oclusión del material. Media usa paralaje simple y Alta usa paralaje profundo de 8 a 24 capas. Podés personalizar el relieve y la oclusión desde el menú principal y la pausa. Volver a elegir un perfil restablece sus valores.

Las superficies conservan las proporciones y la distribución UV originales. El detalle fino es sintético. La altura y la oclusión se estimaron a partir de las normales originales y el relieve añadido.
