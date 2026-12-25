---
title: Herramienta de área
---

La herramienta de área te permite crear, editar y remover áreas.

Para entender cómo funcionan las áreas, consulta [Áreas](../../areas).

## Acciones

| Ratón                                  | Pulsar                           | Acción                                       |
| :------------------------------------- | :------------------------------- | :------------------------------------------- |
| Arrastrar desde un espacio vacío       | Arrastrar desde un espacio vacío | Crear una nueva área                         |
| Arrastrar dentro de un área            | Arrastrar dentro de un área      | Mover el área y su contenido                 |
| Hacer clic en un área                  | Tocar un área                    | Mostrar los tiradores para cambiar el tamaño |
| Arrastrar un tirador                   | Arrastrar un tirador             | Cambiar el tamaño del área                   |
| Arrastrar con el botón central pulsado | Dos dedos                        | Desplazar el lienzo                          |
| **Ctrl** + arrastrar                   | Mantener pulsado y arrastrar     | Crear un área dentro de otra                 |
| Clic derecho                           | Mantener pulsado y soltar        | Editar el área                               |

## Ajustes {#configuration}

|           Propiedad |   Por defecto  | Descripción                                                                                                                                                                                                                                                                                                                                                                                                              |
| ------------------: | :------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|    Solicitar nombre |      false     | Indica si se pide un nombre antes de crear el elemento.                                                                                                                                                                                                                                                                                                                                                  |
|               Color | No establecido | Color opcional del área.                                                                                                                                                                                                                                                                                                                                                                                 |
|          Preajustes |     Ninguno    | Ajustes predefinidos de tamaño y proporción en los controles del área.                                                                                                                                                                                                                                                                                                                                   |
|               Ancho |       `0`      | El ancho fijo de nuevas áreas. Si puesto en 0, esta configuración será ignorada.                                                                                                                                                                                                                                                                                                         |
|              Altura |       `0`      | La altura fija para nuevas áreas. Si puesto en 0, esta configuración será ignorada.                                                                                                                                                                                                                                                                                                      |
| Relación de aspecto |       `0`      | La relación de aspecto fija para nuevas áreas. Elige un ajuste predefinido en el selector o introduce un valor personalizado. Una relación de aspecto está definida cómo ancho / altura, así que valores menores que 1 serán más altos que anchos, y valores mayores que 1 serán más anchos que altos. Si puesto en 0, esta configuración será ignorada. |

Hay tres ajustes predeterminados de relación de aspecto:

- Cuadrado (1:1)
- Vertical (1/sqrt(2)) es la proporción de una página A4 en vertical.
- Horizontal (sqrt(2)) es la proporción de una página A4 en horizontal.
