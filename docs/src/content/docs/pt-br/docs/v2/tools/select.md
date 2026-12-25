---
title: Ferramenta «Selecionar»
---

Use a ferramenta Seleção para escolher um ou mais elementos da tela. Mova-os, redimensione-os ou abra o [menu de contexto](../../context_menu). No modo **Retângulo**, arraste para criar uma seleção retangular. Use o **Laço** para contornar formas irregulares.

Após selecionar um elemento, abra as propriedades para editar valores como a posição e a rotação. O menu de contexto oferece ações de área de transferência, ordenação, camadas, coleções e exportação. Toque e segure uma área vazia da tela para colar ali o conteúdo da área de transferência.

## Configuração

| Propriedade                    |          Padrão         | Descrição                                                                                                          |
| ------------------------------ | :---------------------: | ------------------------------------------------------------------------------------------------------------------ |
| Modo                           |        Retângulo        | Modo de seleção. Escolha Retângulo ou Laço                                                         |
| Modo de detecção de toque      | Tocar em qualquer ponto | [Modo de seleção de formas](#hit-mode)                                                                             |
| Redimensionamento proporcional |            —            | Expanda esta seção para escolher que partes dos elementos selecionados devem manter as proporções. |

A seção **Redimensionamento proporcional** contém duas opções independentes:

| Alternativa                             |   Padrão  | Descrição                                                                                                                                                                      |
| --------------------------------------- | :-------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Manter proporção                        | Desligado | Mantém as proporções dos elementos selecionados ao redimensionar. Se estiver desativada, mantenha Shift pressionado para manter as proporções. |
| Ajustar a espessura dos traços à escala | Desligado | Ajusta a espessura dos traços em proporção ao tamanho dos elementos.                                                                                           |

O cadeado no contorno da seleção limita apenas o movimento. Não afeta a preservação das proporções.

### Modo de detecção de toque {#hit-mode}

Define a parte do elemento que é preciso tocar para selecioná-lo.

As opções de tocar nas bordas ou em qualquer ponto só se aplicam a [formas](../shape) e [polígonos](../polygon).

|                                 Modo | Descrição                                                                                       |
| -----------------------------------: | :---------------------------------------------------------------------------------------------- |
|                     Seleção completa | A seleção deve envolver todo o elemento.                                        |
|        Selecionar ao tocar as bordas | A forma é selecionada se a área de seleção cruzar qualquer borda.               |
| Selecione ao tocar em qualquer lugar | A forma é selecionada se qualquer parte dela estiver dentro da área de seleção. |
