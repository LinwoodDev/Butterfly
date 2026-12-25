---
title: Traços e preenchimentos
---

As definições de pintura determinam a aparência de um traço ou preenchimento. As ferramentas [Caneta](../tools/pen/), [Forma](../tools/shape/) e [Polígono](../tools/polygon/) permitem configurar a pintura do traço e, quando aplicável, do preenchimento. Abra as propriedades da ferramenta e escolha Cor sólida, Gradiente, Imagem ou SVG no controlo de pintura.

## Cor sólida {#solid-color}

Use uma única cor em todo o traço ou preenchimento. Escolha a cor com o [seletor de cores](../colors/). As ferramentas que permitem fechar uma área usam inicialmente uma cor sólida transparente como preenchimento.

| Propriedade   | Padrão                                                     | Descrição                                                                                              |
| ------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| Cor           | Preto para os traços e transparente para os preenchimentos | Cor da região pintada.                                                                 |
| Transparência | 255 para os traços e 0 para os preenchimentos              | Opacidade de transparente (`0`) a opaco (`255`). |
| Desfoque      | 0                                                          | Suaviza o limite da região pintada.                                                    |

## Gradiente

Crie uma transição linear ou radial entre os pontos de cor. Ao mudar para um gradiente, o primeiro ponto herda a cor e o valor alfa atuais. O controlo geral **Alfa** altera o valor alfa de todos os pontos de cor. Também pode ajustar cada ponto em separado.

| Propriedade   | Padrão                                                                      | Descrição                                                                                                                    |
| ------------- | --------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| Cor de parada | Preto em `0` e branco em `1`                                                | Cada ponto tem uma posição, uma cor e um valor alfa. A posição determina onde aparece a cor. |
| Transparência | 255 para um novo traço opaco e 0 ao converter um preenchimento transparente | Altera a opacidade de todos os pontos de `0` a `255`.                                                        |
| Desfoque      | `0`                                                                         | Suaviza o limite da pintura.                                                                                 |

### Gradiente linear

As posições inicial e final definem o eixo do gradiente. As coordenadas são relativas ao elemento pintado. `(0, 0)` indica o canto superior esquerdo e `(1, 1)` o canto inferior direito.

| Propriedade | Padrão   | Descrição                                    |
| ----------- | -------- | -------------------------------------------- |
| Iniciar     | `(0, 0)` | Início do eixo do gradiente. |
| Término     | `(1, 0)` | Fim do eixo do gradiente.    |

### Gradiente radial

Um gradiente radial estende-se de um ponto interior até um círculo exterior. As posições são relativas ao elemento pintado e os raios a metade da diagonal do retângulo delimitador.

| Propriedade | Padrão                   | Descrição                                                                                     |
| ----------- | ------------------------ | --------------------------------------------------------------------------------------------- |
| Centro      | `(0.5, 0.5)`             | Centro do círculo exterior em relação aos limites do elemento.                |
| Radius      | `0.5`                    | Raio do círculo exterior.                                                     |
| Ponto focal | Desativado, usa o centro | Ative esta opção para deslocar o ponto inicial interior em relação ao centro. |
| Raio focal  | `0`                      | Raio do círculo interior quando o ponto focal está ativo.                     |

## Imagens e SVG como fontes de pintura

Use uma imagem rasterizada ou um SVG importado como fonte de pintura. Selecione **Imagem** ou **SVG** e depois **Importar** nos controlos de pintura para escolher um ficheiro. A origem é guardada com o documento.

| Propriedade   | Padrão  | Descrição                                                                                                  |
| ------------- | ------- | ---------------------------------------------------------------------------------------------------------- |
| Fonte         | Nenhuma | Imagem ou SVG a usar na região pintada.                                                    |
| Tonalidade    | Branco  | Filtro de cor. O branco com valor alfa máximo preserva as cores originais. |
| Transparência | 255     | Opacidade da imagem com o filtro de cor, de `0` a `255`.                                   |
| Escala        | `0.25`  | Tamanho do padrão de origem na região pintada.                                             |
| Desfoque      | `0`     | Suaviza o limite da pintura.                                                               |

Para colocar uma imagem ou um SVG como elemento independente na tela, consulte [Importação](../importing/). Para cobrir uma área retangular com linhas ou pontos, use a [ferramenta Textura](../tools/texture/). Configure os padrões que cobrem a página inteira em [Fundo](../background/).
