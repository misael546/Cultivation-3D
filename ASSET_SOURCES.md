# Fuentes de recursos gráficos

La dirección visual se decidirá con los recursos seleccionados. Antes de incorporar cada descarga se conservarán su URL original, nombre del paquete y licencia concreta.

## Candidatos revisados

| Uso | Recurso | Fuente | Licencia / observaciones |
|---|---|---|---|
| Personaje base | Universal Base Characters | https://quaternius.com/packs/universalbasecharacters.html | La ficha del paquete indica CC0. Seis bases humanoides riggeadas; comprobar el archivo de licencia incluido en la descarga. |
| Ropa | Modular Character Outfits - Fantasy | https://quaternius.com/packs/modularcharacteroutfitsfantasy.html | La ficha del paquete indica CC0. Diseñado para las bases humanoides de Quaternius. |
| Animaciones | Universal Animation Library | https://quaternius.com/packs/universalanimationlibrary2.html | 130+ animaciones, incluye locomoción, combos de combate, parkour y acciones de cultivo; la ficha declara CC0 y compatibilidad con Godot. |
| Entornos naturales | Stylized Nature MegaKit | https://quaternius.com/ | Candidato de vegetación y rocas; confirmar CC0 en la ficha y el ZIP concreto antes de integrarlo. |
| Objetos de fantasía | Fantasy Props MegaKit | https://quaternius.com/ | Candidato para libros, pociones, cofres, armas y utilería; confirmar CC0 en la ficha y el ZIP concreto. |
| Entornos y utilería | Catálogo Quaternius | https://quaternius.com/ | Cada paquete declara su propia licencia; no asumir una licencia global. Priorizar paquetes CC0. |
| Texturas, modelos y HDRI | Poly Haven | https://polyhaven.com/ | La biblioteca declara CC0 para sus recursos; guardar la página/licencia del recurso concreto. |

## Revisión de licencia

- Quaternius explica que cada paquete muestra su licencia y que puede ser CC0 o QAL: https://quaternius.com/faq.html
- Poly Haven declara que sus modelos, texturas y HDRI se publican bajo CC0: https://polyhaven.com/license
- No incluir recursos con licencia desconocida, restricciones incompatibles o coste sin aprobación.
- Antes de publicar una build, comprobar de nuevo las licencias de los archivos efectivamente descargados.

## Importación en Godot

Preferir glTF 2.0 (.glb/.gltf) cuando el paquete lo ofrezca. Para personajes, revisar escala, esqueleto, materiales y animaciones en una escena de prueba antes de conectarlos al controlador. Mantener los archivos originales y las notas de licencia dentro de `assets/licenses/`.
