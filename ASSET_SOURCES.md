# Fuentes de recursos gráficos

La dirección visual propuesta es fantasía oriental estilizada. Estos paquetes son candidatos concretos para el prototipo. Los modelos definitivos se descargarán e importarán por lotes pequeños después de probar escala, materiales, rig y rendimiento en Godot Android.

## Selección principal

| Uso | Recurso | Enlace | Datos verificados |
|---|---|---|---|
| Geometría de cueva | Modular Cave Kit — Kenney | https://kenney.nl/assets/modular-cave-kit | 40 piezas modulares 3D; licencia CC0. Pendiente de descargar e integrar. |
| Uso | Recurso | Enlace | Datos verificados |
|---|---|---|---|
| Personaje base | Universal Base Characters | https://quaternius.com/packs/universalbasecharacters.html | 6 modelos humanoides, 20 peinados, rig humanoide, glTF/FBX, CC0. |
| Ropa | Modular Character Outfits - Fantasy | https://quaternius.com/packs/modularcharacteroutfitsfantasy.html | 12 conjuntos, 62 piezas modulares, 3 variantes de textura por conjunto, rig humanoide, CC0. |
| Animaciones | Universal Animation Library 2 | https://quaternius.com/packs/universalanimationlibrary2.html | 130+ animaciones, combos cuerpo a cuerpo, parkour, agricultura y pesca; compatible con Godot, CC0. |
| Naturaleza | Stylized Nature MegaKit | https://quaternius.com/packs/stylizednaturemegakit.html | 116 modelos: árboles, plantas, flores, rocas y vegetación; glTF/FBX, CC0. |
| Criaturas | Bestiary - Dungeon Monsters Kit | https://quaternius.com/packs/bestiarydungeonmonsterskit.html | 7 enemigos con 3 variantes de color, rig humanoide, GLB/FBX, CC0. |
| Objetos | Fantasy Props MegaKit | https://quaternius.com/packs/fantasypropsmegakit | 200+ modelos: muebles, herramientas, armas, libros, pociones y cofres; glTF/FBX, CC0. |
| Texturas e iluminación | Poly Haven | https://polyhaven.com/es | Modelos 3D, texturas PBR y HDRI publicados bajo CC0. |

## Licencias y cautelas

- Quaternius indica la licencia en la ficha de cada paquete y también incluye un archivo de licencia en la descarga: https://quaternius.com/faq.html
- Los seis paquetes Quaternius de la tabla indican CC0 en sus fichas consultadas.
- Poly Haven declara CC0 para sus HDRI, texturas y modelos: https://polyhaven.com/es/license
- Guardar los archivos de licencia originales en `assets/licenses/` cuando se incorporen los paquetes.
- No incluir archivos premium/source que requieran pago. Descargar únicamente la versión gratuita disponible y verificar el ZIP recibido.
- Aunque CC0 permite uso comercial, conservar un registro de procedencia por transparencia.

## Integración en Godot

1. Descargar el formato glTF/GLB cuando esté disponible.
2. Importar primero un personaje, un conjunto de animaciones y una pequeña selección de utilería.
3. Verificar el esqueleto humanoide y retargetear animaciones antes de sustituir el personaje provisional.
4. Probar materiales y coste de renderizado con GL Compatibility en Android.
5. No cargar todos los modelos del paquete en la escena: mantener recursos por zonas y usar LOD/instancing cuando corresponda.
