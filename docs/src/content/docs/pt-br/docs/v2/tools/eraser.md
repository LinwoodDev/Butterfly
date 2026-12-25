---
title: Ferramenta «Borracha»
---

Com esta ferramenta, você pode apagar elementos do papel.

## Configuração

|               Propriedade |          Padrão         | Descrição                                                                                                                                                        |
| ------------------------: | :---------------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|                      Modo |          Traço          | `Traço` apaga as partes tocadas dos traços e mantém os fragmentos restantes. `Caminho` remove todo o caminho ou elemento tocado. |
|        Espessura do traço |            5            | A espessura do traço                                                                                                                                             |
|             Apagar formas | Tocar em qualquer ponto | [Modo de apagar formas](#erase-shapes-mode)                                                                                                                      |
| Apagar todos os elementos |          false          | Permite apagar todos os elementos, como imagens e códigos de barras, exceto os descritos em Apagar formas.                                       |

### Modo de apagar formas {#erase-shapes-mode}

Define a parte de uma [forma](../shape) ou de um [polígono](../polygon) que é preciso tocar para apagar o elemento.

|                                  Modo | Descrição                                                                            |
| ------------------------------------: | :----------------------------------------------------------------------------------- |
|                     Não apagar formas | A borracha ignora as formas.                                         |
|             Apagar ao tocar as bordas | A borracha apaga a forma ao tocar em qualquer borda.                 |
| Apagar quando tocar em qualquer lugar | A borracha apaga a forma ao tocar em qualquer ponto no seu interior. |
