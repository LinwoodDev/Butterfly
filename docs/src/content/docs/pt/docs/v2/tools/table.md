---
title: Tabela
---

Use a ferramenta Tabela para adicionar uma grelha de células à tela. Adicione a ferramenta em **Adicionar → Superfície**, selecione-a e toque ou clique num ponto vazio para criar uma tabela. Por predefinição, a tabela tem três linhas e três colunas. O tamanho inicial depende do número de linhas e colunas, a menos que defina uma largura ou altura fixa nas propriedades da ferramenta.

## Configurar a ferramenta

Selecione novamente a ferramenta Tabela para abrir as propriedades. Pode definir o número de linhas e colunas, a largura e a altura, a cor do contorno, a espessura e o estilo do traço, a cor de preenchimento e se a aparência varia com o zoom. Use o [seletor de cores](../../colors/) para os contornos e os preenchimentos. Estas definições aplicam-se às tabelas que criar com esta ferramenta.

## Editar uma tabela existente

- Selecione uma célula com a ferramenta Tabela. Arraste sobre várias células para selecionar um intervalo.
- O menu de contexto da célula permite inserir uma linha acima ou abaixo, inserir uma coluna antes ou depois ou apagar a linha ou coluna da célula. A tabela deve manter pelo menos uma linha e uma coluna.
- Abra **Propriedades** no menu de contexto para alterar o preenchimento, os contornos, a altura da linha ou a largura da coluna da célula selecionada. As alterações de altura e largura afetam toda a linha ou coluna correspondente.
- Selecione uma linha de contorno para a editar por inteiro. Selecione novamente a mesma linha para editar apenas um segmento. Abra **Propriedades** para mudar a cor, a espessura ou o estilo do traço.
- Arraste um contorno interno para redimensionar linhas ou colunas adjacentes.

Para alterar a tabela inteira, selecione-a e use as propriedades para mudar o número de linhas e colunas, o contorno e o preenchimento. Use a [ferramenta de seleção](../select/) para mover a tabela ou a organizar em relação aos restantes elementos da tela.

A ferramenta Tabela cria uma grelha visual. Não inclui fórmulas de folha de cálculo nem edição de texto nas células. Adicione [etiquetas](../label/) separadamente para colocar texto sobre uma tabela.

## Configuração

Estas definições aplicam-se a novas tabelas. Selecione uma tabela existente para editar as suas propriedades.

| Propriedade             | Padrão                             | Descrição                                                                                                                                                                       |
| ----------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Linhas                  | 3                                  | Número inicial de linhas.                                                                                                                                       |
| Colunas                 | 3                                  | Número inicial de colunas.                                                                                                                                      |
| Largura                 | 0                                  | Largura fixa da tabela. Com `0`, a largura predefinida depende das colunas.                                                                     |
| Altura                  | 0                                  | Altura fixa da tabela. Com `0`, a altura predefinida depende das linhas.                                                                        |
| Contorno                | Preto, traço contínuo, espessura 1 | Cor, espessura e estilo do traço dos contornos da tabela. Nos estilos descontínuos, pode também definir o comprimento dos traços e dos espaços. |
| Preencher               | Transparente                       | Cor de fundo e valor alfa da tabela.                                                                                                                            |
| Dependente da ampliação | Desligado                          | Ajusta o tamanho inicial da tabela ao nível de zoom.                                                                                                            |
