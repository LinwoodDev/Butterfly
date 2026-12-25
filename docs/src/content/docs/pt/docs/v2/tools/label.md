---
title: Ferramenta «Etiqueta»
---

Adicione texto, Markdown ou fórmulas matemáticas à tela infinita.

## Modos

A ferramenta de etiquetas tem vários modos:

|     Modo | Descrição                                                  |
| -------: | :--------------------------------------------------------- |
|    Texto | Adiciona etiquetas de texto formatado.     |
| Markdown | Adiciona etiquetas formatadas em Markdown. |

## Atalhos

Use `Ctrl+B` para negrito, `Ctrl+I` para itálico e `Ctrl+Shift+X` para rasurado.
No modo Texto, use `Ctrl+U` para sublinhar. Consulte [Atalhos de etiquetas](../../shortcuts/#editing-a-label) para saber mais sobre alinhamento, Markdown e como alterar as associações.

## Matemática

Com a ferramenta de etiquetas de texto, pode escrever fórmulas matemáticas em vez de as desenhar.

A ferramenta de etiquetas de texto aceita **LaTeX** para escrever fórmulas matemáticas.

## O que é LaTeX?

LaTeX é uma linguagem de marcação com muitas funcionalidades. Permite **escrever** fórmulas matemáticas no Butterfly.

### Porquê escrever equações se as posso desenhar?

A escolha é sua, mas por vezes uma expressão bem formatada é mais legível do que uma escrita à mão.

## Como aplicar LaTeX?

Para aplicar LaTeX, selecione o texto escrito e prima o símbolo matemático na barra de ferramentas.

Para isso, respeite a sintaxe do LaTeX.

## Sintaxe do LaTeX

Para começar a usar LaTeX, aprenda a sua sintaxe.

Cada comando LaTeX começa com uma barra invertida (`\`) que o identifica como comando.

Por exemplo, o comando `\int_{7}^{6}` mostra o símbolo de integral:

$$
\int_{7}^{6}
$$

### Comandos úteis

| Comando                                    | Descrição                                                                                                | Exemplo                                                             | Exemplo de comando                        |
| ------------------------------------------ | -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                           | Raiz quadrada ou raiz de índice n                                                                        | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                         | Fração com numerador e denominador                                                                       | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                         | Coloca `a` acima de `b`                                                                                  | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` e `\right<delimiter>` | Delimitadores ajustáveis. Use sempre `\left` em conjunto com `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                    | Símbolo de somatório com limites                                                                         | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                    | Barra vertical para relações de divisibilidade ou condições                                              | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                   | Símbolo de produtório com limites                                                                        | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                            | Integral com limites                                                                                     | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` e `\rangle`                    | Parênteses angulares para produtos internos ou tuplos                                                    | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` e `\notin`                         | Pertença ou não pertença a um conjunto                                                                   | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` e `\exists`                    | Quantificadores universais ou existenciais                                                               | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                     | Seta para a direita para funções ou limites                                                              | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Configuração

|             Propriedade |  Padrão | Descrição                                                                                    |
| ----------------------: | :-----: | :------------------------------------------------------------------------------------------- |
|                    Modo |  Texto  | Modo da etiqueta. Os modos disponíveis são Texto e Markdown. |
|          Primeiro plano |  Preto  | Cor do texto.                                                                |
|           Transparência |   255   | Opacidade da cor de primeiro plano.                                          |
|                  Escala |    2    | Escala da etiqueta.                                                          |
| Dependente da ampliação |  false  | Ajusta o tamanho da etiqueta ao nível de zoom.                               |
|        Folha de estilos | Nenhuma | Folha de estilos usada na etiqueta.                                          |
