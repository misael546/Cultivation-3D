# Cultivation 3D

RPG de cultivación espiritual en tercera persona, diseñado primero para Android y construido con Godot 4.

## Prototipo implementado

- Escena de cueva privada con iluminación cálida, cristales espirituales luminosos y salida enmarcada; la geometría sigue siendo provisional.
- Personaje provisional con colisión física.
- Cámara orbital de tercera persona corregida para mirar al personaje; control táctil en Android y ratón en PC.
- Orientación horizontal en Android; los controles táctiles se ocultan durante las pruebas de escritorio.
- Movimiento relativo a la cámara, joystick, salto y carrera.
- Creación inicial de personaje: nombre y camino de Luz u Oscuridad.
- Guardado local en `user://cultivation_save.json`.
- Restauración de posición, reino, Qi, piedras espirituales e inventario.
- Meditación que acumula Qi y se guarda periódicamente.
- Ocho etapas iniciales de reino y avance al llenar la reserva de Qi.
- Pergamino fijo en la cueva: el botón de mercado solo aparece al acercarse.
- Mercado local con compra de píldoras, hierbas y amuletos.
- Inventario local y consumo de píldoras de Qi.

## Abrir y ejecutar

1. Instala Godot 4.3 o una versión 4.x posterior.
2. Clona este repositorio.
3. Abre `project.godot` desde el Project Manager de Godot.
4. Ejecuta con F6/F5.

## Probar en Android

1. Instala **Godot Engine 4 para Android** desde [la página oficial](https://godotengine.org/download/android/).
2. Descarga el proyecto como ZIP desde [Cultivation-3D](https://github.com/misael546/Cultivation-3D/archive/refs/heads/main.zip).
3. Extrae la carpeta en Descargas.
4. En Godot, pulsa **Importar** y selecciona el archivo `project.godot` de esa carpeta.
5. Abre el proyecto y pulsa **Ejecutar proyecto**.

Esto ejecuta la cueva dentro del editor; todavía no es un APK independiente. El editor de Android sigue siendo experimental y su interfaz no está optimizada para teléfonos. [Detalles oficiales](https://docs.godotengine.org/en/4.7/tutorials/editor/using_the_android_editor.html).

## Controles

### PC
- WASD o flechas: movimiento.
- Espacio: saltar.
- Shift: correr.
- Mantener botón derecho y mover ratón: girar cámara.

### Android
- Joystick izquierdo: caminar.
- Arrastrar en el lado derecho: girar cámara.
- Botones de pantalla: saltar y correr.
- Botones de interfaz: meditar, inventario y mercado cuando se está junto al pergamino.

## Guardado y privacidad

El refugio y su progreso se guardan localmente en el dispositivo. El mercado actual es personal y offline. El pergamino es parte fija del escenario: no se añade al inventario y no existe fuera de la cueva.

La conexión al mundo compartido todavía no está implementada. No se simula un servidor ni se sincroniza progreso local con cuentas.

## Recursos visuales

Los recursos gráficos definitivos se incorporarán desde paquetes externos con licencias verificadas. Consulta [ASSET_SOURCES.md](ASSET_SOURCES.md). La cueva y el personaje actuales son únicamente un greybox de programación, no el arte final.

## Verificación

GitHub Actions valida el proyecto con Godot 4.3:
- Importa el proyecto y analiza los scripts.
- Arranca la escena principal sin errores del renderer.
- Ejecuta `tests/gameplay_smoke_test.gd`: comprueba el modelo humanoide y su pose, cámara, movimiento, carrera, salto, colisiones de salida y paredes, activación del pergamino, meditación, compras, consumo de píldoras, avance de reino y restauración del guardado local.
- Ejecuta `tests/visual_capture.gd` con Xvfb y renderizado OpenGL por software; genera seis capturas PNG de 960 × 540: cueva, primer plano del personaje, cámara girada, mercado, inventario y controles móviles. Se publican como artefacto `cave-visual-capture` en GitHub Actions.

Última ejecución confirmada: [GitHub Actions #59](https://github.com/misael546/Cultivation-3D/actions/runs/47041818315), con importación, arranque, pruebas de jugabilidad y capturas visuales completadas correctamente. La captura automática confirma que las escenas se renderizan y quedan guardadas como artefactos; aún falta inspeccionar el resultado en un teléfono real.

Pendiente: probar gestos táctiles y rendimiento en Android real, crear un APK independiente e integrar los modelos 3D definitivos. La cueva y el personaje siguen siendo un prototipo visual provisional, no el arte final.
