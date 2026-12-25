---
title: Herramienta «Etiqueta»
---

Añade texto, Markdown o fórmulas matemáticas al lienzo infinito.

## Modos

La herramienta Etiqueta ofrece varios modos.

|     Modo | Descripción                                           |
| -------: | :---------------------------------------------------- |
|    Texto | Añade etiquetas de texto enriquecido. |
| Markdown | Añade etiquetas con formato Markdown. |

## Atajos

Usa `Ctrl+B` para negrita, `Ctrl+I` para cursiva y `Ctrl+Mayús+X` para tachado.
En el modo Texto, usa `Ctrl+U` para subrayar. Consulta los [atajos de las etiquetas](../../shortcuts/#editing-a-label) para conocer las opciones de alineación y Markdown y aprender a cambiar las combinaciones de teclas.

## Matemáticas

La herramienta Etiqueta permite escribir fórmulas matemáticas en lugar de dibujarlas.

La herramienta Etiqueta admite **LaTeX** para escribir fórmulas matemáticas.

## ¿Qué es LaTeX?

LaTeX es un lenguaje de marcado con numerosas funciones. Puedes usarlo para **escribir** fórmulas matemáticas en Butterfly.

### ¿Por qué escribir ecuaciones si puedo dibujarlas?

Tú decides. A veces una expresión matemática bien formateada resulta más legible que una manuscrita.

## ¿Cómo aplico LaTeX?

Para aplicar LaTeX, selecciona el texto que has escrito y pulsa el símbolo matemático de la barra de herramientas.

El texto debe respetar la sintaxis de LaTeX.

## Sintaxis de LaTeX

Para empezar a usar LaTeX, familiarízate con su sintaxis.

Cada comando de LaTeX debe empezar por una barra invertida (`\`).

Por ejemplo, el comando `\int_{7}^{6}` muestra el símbolo de integral.

$$
\int_{7}^{6}
$$

### Comandos útiles

| Comando                                    | Descripción                                                                                                          | Ejemplo                                                             | Ejemplo de comando                        |
| ------------------------------------------ | -------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                           | Raíz cuadrada o enésima                                                                                              | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                         | Fracción con numerador y denominador                                                                                 | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                         | Coloca `a` encima de `b`                                                                                             | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` y `\right<delimiter>` | Delimitadores de tamaño adaptable. Cada `\left` debe ir acompañado de un `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                    | Símbolo de sumatorio con límites                                                                                     | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                    | Barra vertical de relación, para divisibilidad o condición                                                           | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                   | Símbolo de producto con límites                                                                                      | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                            | Integral con límites                                                                                                 | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` y `\rangle`                    | Corchetes angulares para productos internos o tuplas                                                                 | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` y `\notin`                         | Pertenencia o no pertenencia a un conjunto                                                                           | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` y `\exists`                    | Cuantificadores universales o existenciales                                                                          | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                     | Flecha hacia la derecha para funciones o límites                                                                     | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Configuración

|           Propiedad | Por defecto | Descripción                                                                                      |
| ------------------: | :---------: | :----------------------------------------------------------------------------------------------- |
|                Modo |    Texto    | Modo de la etiqueta. Los modos disponibles son Texto y Markdown. |
|        Primer plano |    Negro    | Color del texto.                                                                 |
|                Alfa |     255     | Opacidad del color de primer plano.                                              |
|              Escala |      2      | Escala de la etiqueta.                                                           |
| Dependiente de zoom |    false    | Ajusta el tamaño de la etiqueta al nivel de zoom.                                |
|     Hoja de estilos |   Ninguna   | Hoja de estilos de la etiqueta.                                                  |
