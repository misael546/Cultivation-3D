# Cultivation 3D

RPG de cultivación espiritual en tercera persona, diseñado primero para Android y construido con Godot 4.

## Prototipo implementado

- Escena de cueva privada construida con geometría provisional.
- Personaje provisional con colisión física.
- Cámara orbital de tercera persona con control táctil y ratón.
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

GitHub Actions incluye una comprobación headless con Godot 4.3 que importa el proyecto, analiza los scripts y arranca la escena principal. La primera ejecución detectó un error de inferencia de tipo en el inventario; ya está corregido y el flujo ahora está configurado para fallar cuando encuentre errores de script o de ejecución. La versión corregida aún necesita una nueva ejecución confirmatoria y, además, una prueba visual en Godot y controles táctiles en un dispositivo Android. No se afirma que exista una compilación APK ni una prueba física en dispositivo.
