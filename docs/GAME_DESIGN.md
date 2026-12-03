# Diseño base del juego

## Decisiones confirmadas

- Juego 3D en tercera persona, desarrollado con Godot 4 y pensado para Android.
- El jugador crea un personaje y elige cultivación de Luz u Oscuridad.
- El comienzo ocurre en una cueva privada.
- La cueva funciona offline y conserva su progreso local.
- El mundo compartido se abre al salir de la cueva; la integración online queda para una fase posterior.
- El pergamino de mercado es fijo y exclusivo de la cueva: no se recoge ni se transporta.
- El mercado de inicio es personal; el futuro mercado global no sustituirá al pergamino privado.
- El usuario decide/selecciona los recursos visuales definitivos; el proyecto los integra y programa.

## Sistemas previstos

1. Personaje, cámara y controles táctiles.
2. Refugio, guardado local y personalización.
3. Qi, meditación, cuerpo, alma, comprensión y reinos.
4. Inventario, píldoras, hierbas, tesoros y alquimia.
5. Pergamino y mercado privado.
6. Cultivo de plantas y mejoras de la cueva.
7. Salida de la cueva y transición al mundo persistente online.
8. Sectas, cooperación, combate, comercio y PvP.

## Seguridad para la futura modalidad online

El guardado local solo es autoridad en modo offline. Al crear el mundo online, el servidor debe validar posición, progresión, objetos, monedas, comercio y resultados de combate. No se debe confiar automáticamente en el archivo local del dispositivo para otorgar recompensas online.

## Estado del prototipo

La primera iteración de programación incluye creación básica del personaje, movimiento, cueva greybox, guardado, meditación, Qi, reinos iniciales, inventario y mercado local. Falta validar con el editor Godot y Android real. El arte final, criaturas, mundo exterior, alquimia completa y multijugador no están implementados.
