---
title: Herramienta «Seleccionar»
---

Con la herramienta Seleccionar, elige uno o varios elementos del lienzo para moverlos, cambiar su tamaño o abrir su [menú contextual](../../context_menu). Elige **Rectángulo** para arrastrar una selección rectangular o **Lazo** para rodear contenido irregular.

Abre las propiedades del elemento seleccionado para cambiar su posición, rotación y otros valores. El menú contextual ofrece acciones de portapapeles, orden, capas, colecciones y exportación. Mantén pulsado un espacio vacío del lienzo para pegar allí el contenido del portapapeles.

## Configuración

| Propiedad                       |        Por defecto       | Descripción                                                                                                                             |
| ------------------------------- | :----------------------: | --------------------------------------------------------------------------------------------------------------------------------------- |
| Modo                            |        Rectángulo        | Modo de selección. Puedes elegir Rectángulo o Lazo.                                                     |
| Modo de detección               | Tocar en cualquier lugar | [Detección de formas](#hit-mode)                                                                                                        |
| Redimensionamiento proporcional |             —            | Despliega esta sección para elegir qué partes de los elementos seleccionados deben cambiar de tamaño proporcionalmente. |

La sección **Cambio de tamaño proporcional** contiene dos opciones independientes:

| Opción                          | Por defecto | Descripción                                                                                                                                                                                         |
| ------------------------------- | :---------: | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Mantener la relación de aspecto |   Apagado   | Mantiene las proporciones de los elementos seleccionados al cambiar su tamaño. Si la opción está desactivada, mantén pulsada Mayús para conservar las proporciones. |
| Escalar el grosor de los trazos |   Apagado   | Ajusta proporcionalmente el grosor de los trazos al cambiar el tamaño de los elementos.                                                                                             |

El candado del contorno de selección solo restringe el movimiento. No afecta a la conservación de las proporciones.

### Modo de detección {#hit-mode}

Define qué parte de un elemento hay que tocar para seleccionarlo.

Tocar bordes y Tocar en cualquier lugar solo se aplican a [formas](../shape) y [polígonos](../polygon).

|                                    Modo | Descripción                                                                             |
| --------------------------------------: | :-------------------------------------------------------------------------------------- |
|                      Selección completa | La selección debe abarcar todo el elemento.                             |
|         Seleccionar al tocar los bordes | La forma se selecciona si la selección cruza alguno de sus bordes.      |
| Seleccionar al tocar en cualquier lugar | La forma se selecciona si cualquier parte queda dentro de la selección. |
