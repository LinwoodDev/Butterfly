---
title: Herramienta «Lápiz»
---

Con esta herramienta puedes dibujar trazos en el lienzo infinito.

Los trazos son las líneas que dibujas con el lápiz.

En las propiedades de la herramienta, elige un color sólido, un degradado, una imagen o un SVG para el trazo y el relleno. Consulta los ajustes de cada tipo en [Pinturas](../../paints/).

El lápiz tiene tantas opciones que puedes convertirlo en resaltador.

## Cómo usar el ~~lápiz~~ resaltador

Puedes usar el lápiz como resaltador.

### Sigue estos pasos o mira el vídeo de abajo

Primero, añade un lápiz a la barra de herramientas.

1. Pulsa el botón + de la barra de herramientas.
2. Añade un lápiz.
3. Mantén pulsado el icono del nuevo lápiz para moverlo.
   - Al mover una herramienta, revisa los ajustes de comportamiento para que cada entrada siga activando la herramienta correcta.

A continuación, modifica el nuevo lápiz.

1. Vuelve a pulsar el lápiz para abrir sus propiedades.
2. Toca dos veces el nombre de la herramienta para cambiarlo.
3. Tras cambiar el nombre del lápiz a «Resaltador», pulsa su icono y elige el de un resaltador.

Ya has terminado de modificar el aspecto de la herramienta. Ahora ajusta sus propiedades.

1. Aumenta el grosor del trazo, por ejemplo, a 50.
   Los resaltadores dibujan trazos gruesos.
2. Ajusta el adelgazamiento a 0.  
   El grosor del trazo de un resaltador es constante.
3. Ajusta también el suavizado a 0.  
   Los resaltadores no suavizan los trazos.
4. Ajusta la estabilización al máximo (1) para conseguir trazos más rectos.
5. Ajusta el [valor alfa de la pintura](../../paints/#solid-color) a 50 o un valor similar.
   Así seguirán viéndose los trazos bajo el resaltado.

### Este vídeo muestra los pasos anteriores

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  Tu navegador no admite la etiqueta de vídeo.
</video>

**¡Enhorabuena, ya tienes un resaltador!**

## Configuración

|                Propiedad |                        Por defecto                        | Descripción                                                                                                                            |
| -----------------------: | :-------------------------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------- |
|      Dependiente de zoom |                           false                           | Ajusta el ancho del trazo según el nivel de zoom.                                                                      |
|           Combinar rutas |                           false                           | Combina todos los trazos que toca en un solo trazado.                                                                  |
|       Detección de forma | false (retardo: 0,5 s) | Intenta reconocer formas mientras dibujas. Si se reconoce una forma, sustituye el trazo por esa forma. |
|          Ancho del trazo |                             5                             | El ancho del trazo                                                                                                                     |
|              Lanzamiento |                    0.4                    | Efecto de la presión en el grosor del trazo                                                                                            |
|                Suavizado |                    0.5                    | Suaviza los bordes del trazo.                                                                                          |
| Estabilización del trazo |                    0.3                    | En qué medida el lápiz sigue el movimiento del ratón.                                                                  |
|                    Trazo |         Color uniforme (negro)         | [Pintura](../../paints/) aplicada al trazado del lápiz.                                                                |
|                 Rellenar |      Color uniforme (transparente)     | [Pintura](../../paints/) aplicada dentro de un trazado cerrado.                                                        |
