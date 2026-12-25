---
title: Tabela
---

Use a ferramenta Tabela para adicionar uma grade de células à tela. Adicione a ferramenta em **Adicionar → Superfície**, selecione-a e toque ou clique em um ponto vazio para criar uma tabela. Por padrão, a tabela tem três linhas e três colunas. O tamanho inicial depende do número de linhas e colunas, a menos que defina uma largura ou altura fixa nas propriedades da ferramenta.

## Configurar a ferramenta

Selecione novamente a ferramenta Tabela para abrir as propriedades. Pode definir o número de linhas e colunas, a largura e a altura, a cor da borda, a espessura e o estilo do traço, a cor de preenchimento e se a aparência varia com o zoom. Use o [seletor de cores](../../colors/) para as bordas e os preenchimentos. Estas configurações se aplicam às tabelas que criar com esta ferramenta.

## Editar uma tabela existente

- Selecione uma célula com a ferramenta Tabela. Arraste sobre várias células para selecionar um intervalo.
- O menu de contexto da célula permite inserir uma linha acima ou abaixo, inserir uma coluna antes ou depois ou excluir a linha ou coluna da célula. A tabela deve manter pelo menos uma linha e uma coluna.
- Abra **Propriedades** no menu de contexto para alterar o preenchimento, as bordas, a altura da linha ou a largura da coluna da célula selecionada. As alterações de altura e largura afetam toda a linha ou coluna correspondente.
- Selecione uma linha de borda para editá-la por inteiro. Selecione novamente a mesma linha para editar apenas um segmento. Abra **Propriedades** para mudar a cor, a espessura ou o estilo do traço.
- Arraste uma borda interna para redimensionar linhas ou colunas adjacentes.

Para alterar a tabela inteira, selecione-a e use as propriedades para mudar o número de linhas e colunas, a borda e o preenchimento. Use a [ferramenta de seleção](../select/) para mover a tabela ou organizá-la em relação aos demais elementos da tela.

A ferramenta Tabela cria uma grade visual. Não inclui fórmulas de planilha nem edição de texto nas células. Adicione [etiquetas](../label/) separadamente para colocar texto sobre uma tabela.

## Configuração

Estas configurações se aplicam a novas tabelas. Selecione uma tabela existente para editar as suas propriedades.

| Propriedade        | Padrão                             | Descrição                                                                                                                                                                    |
| ------------------ | ---------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Linhas             | 3                                  | Número inicial de linhas.                                                                                                                                    |
| Colunas            | 3                                  | Número inicial de colunas.                                                                                                                                   |
| Largura            | 0                                  | Largura fixa da tabela. Com `0`, a largura padrão depende das colunas.                                                                       |
| Altura             | 0                                  | Altura fixa da tabela. Com `0`, a altura padrão depende das linhas.                                                                          |
| Borda              | Preto, traço contínuo, espessura 1 | Cor, espessura e estilo do traço das bordas da tabela. Nos estilos descontínuos, pode também definir o comprimento dos traços e dos espaços. |
| Preencher          | Transparente                       | Cor de fundo e valor alfa da tabela.                                                                                                                         |
| Dependendo do zoom | Desligado                          | Ajusta o tamanho inicial da tabela ao nível de zoom.                                                                                                         |
