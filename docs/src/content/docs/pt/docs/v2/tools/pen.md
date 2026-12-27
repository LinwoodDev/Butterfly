---
title: Ferramenta «Caneta»
---

Use esta ferramenta para desenhar traços na tela infinita!

Os traços são as linhas que desenha com a caneta.

Nas propriedades da ferramenta, escolha uma cor sólida, um gradiente, uma imagem ou um SVG para o traço e o preenchimento. Consulte [Tintas](../../paints/) para ver as opções de cada tipo.

A caneta tem tantas opções que até pode transformá-la num marcador de texto!

## Como usar o ~~estilete~~ marcador

Também pode usar a caneta como marcador de texto!

### Siga estes passos ou veja o vídeo abaixo

Primeiro, adicione uma nova caneta à barra de ferramentas.

1. Prima o botão + na barra de ferramentas.
2. Adicione uma caneta.
3. Mantenha premido o ícone da nova caneta para o mover.
   - Nota: ao mover uma ferramenta, ajuste as definições no separador Comportamentos para que cada entrada ative a ferramenta correta.

Depois, ajuste a nova caneta.

1. Toque novamente na nova caneta para abrir o painel de propriedades.
2. Toque duas vezes no nome da ferramenta para mudar o nome da caneta.
3. Depois de mudar o nome da caneta para Marcador de texto, toque no ícone para escolher um que corresponda ao novo nome.

A aparência da ferramenta já está ajustada. É hora de ajustar as propriedades!

1. Escolha uma espessura de traço elevada, por exemplo, 50.
   Afinal, os marcadores de texto fazem traços grossos.
2. Defina o afinamento como 0.  
   A espessura do traço do marcador de texto é constante.
3. Defina também a suavização como 0.  
   Os marcadores de texto não suavizam os traços.
4. Defina a estabilização no máximo (1) para obter traços mais retos com o marcador de texto :]
5. Ajuste o [alfa da tinta](../../paints/#solid-color) para cerca de 50.
   Assim, os traços sob o destaque continuam visíveis.

### Este vídeo mostra os passos acima

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
 
 O seu navegador não suporta a etiqueta de vídeo.
</video>

**Parabéns, agora tem um marcador de texto!**

## Configuração

|             Propriedade |                          Padrão                          | Descrição                                                                                                                          |
| ----------------------: | :------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------------------------------- |
| Dependente da ampliação |                           false                          | Ajusta a largura do traço em função do nível de zoom.                                                              |
|       Combinar caminhos |                           false                          | Une todos os traços tocados num único caminho.                                                                     |
|        Deteção de forma | false (atraso: 0,5 s) | Tenta detetar formas durante o desenho. Se reconhecer uma forma, substitui o traço por essa forma. |
|        Largura do traço |                             5                            | A largura do traço                                                                                                                 |
|               Espessura |                    0.4                   | Efeito da pressão na espessura do traço.                                                                           |
|              Suavização |                    0.5                   | Suaviza os contornos do traço.                                                                                     |
|  Estabilização do traço |                    0.3                   | Precisão com que a caneta acompanha o movimento do rato.                                                           |
|                   Traço |           Cor sólida (preto)          | [Tinta](../../paints/) ao longo do traçado da caneta.                                                              |
|               Preencher |       Cor sólida (transparente)       | [Tinta](../../paints/) no interior de um caminho fechado.                                                          |
