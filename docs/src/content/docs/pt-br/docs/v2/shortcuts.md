---
title: Atalhos
---

Os atalhos associam entradas específicas a ações no editor.

## Configurar atalhos {#configure}

Abra `Configurações` → `Entradas` e escolha o método a configurar, como `Mouse`, `Toque`, `Teclado` ou `Caneta digital`. A lista mostra as entradas configuráveis e as ações atualmente associadas.

Essas ações se dividem em [ativadores de ferramentas](#tool-activators) e [ações do documento](#document-actions).

**Nota:** atribuir um atalho ao toque duplo ou triplo retém temporariamente a entrada normal do botão do mouse, do toque ou da caneta correspondente. Um único toque curto é processado 500 ms depois de soltar. Um movimento superior a 18 pixels lógicos desde a posição inicial libera a entrada de imediato, sem atrasar o desenho. Defina ambos os atalhos dessa entrada como `Nenhum` para eliminar a espera. Os atalhos de pressão prolongada de teclas e de toque com dois ou três dedos não ativam esta espera.

## Ativação de ferramentas {#tool-activators}

Personalize os controles atribuindo ferramentas a cada entrada.

**Nota:** os ativadores são ignorados quando certas ferramentas estão selecionadas, como Seleção, Rótulo e Área.

- `Nenhum`: nada acontece.
- `Ferramenta ativa`: a entrada usa a ferramenta selecionada na barra de ferramentas.
- `Mão`: usa a mão como [ferramenta temporária](../tools#temporary-tools) para navegar pela tela.
- `Predefinições`: escolha uma predefinição de um pacote integrado ou do usuário como [ferramenta temporária](../tools#temporary-tools), independentemente da barra. Os atalhos mostram o nome da ferramenta seguido do nome do pacote. As configurações salvam apenas o caminho do pacote e da predefinição, por isso as alterações também se aplicam à entrada.
- `Ferramenta específica da barra`: usa a ferramenta na posição indicada da barra como [ferramenta temporária](../tools#temporary-tools). As posições são contadas da esquerda para a direita. A posição `1` seleciona a primeira ferramenta à esquerda. A captura de tela abaixo mostra como as posições são numeradas. Para reordenar as ferramentas, consulte [Personalizar a barra de ferramentas](../intro/#customizing-the-toolbar).

![Barra de ferramentas numerada](toolbar_numbered.png)

## Ações do documento {#document-actions}

- `Nenhum`: nada acontece.
- `Toque longo`: abre o [menu de contexto](../context_menu).
- `Pesquisar`: procura páginas e ferramentas no documento.
- `Desfazer`: ativa a ferramenta [Desfazer](../tools/undo).
- `Refazer`: ativa a ferramenta [Refazer](../tools/redo).
- `Fundo`: abre a [caixa de diálogo do fundo](../background).
- `Salvar`: salva o estado atual do documento.
- `Alterar caminho`: altera o local do documento em relação à pasta `Documents` na [pasta de dados](../storage/#data-directory).
- `Ampliar`: aumenta o zoom da tela na posição atual. Consulte [Câmera](../utilities/#camera).
- `Reduzir`: diminui o zoom da tela na posição atual. Consulte [Câmera](../utilities/#camera).
- `Girar à esquerda`: gira a tela no sentido anti-horário. Consulte [Câmera](../utilities/#camera).
- `Girar à direita`: gira a tela no sentido horário. Consulte [Câmera](../utilities/#camera).
- `Tela cheia`: alterna o modo de [tela cheia](../tools/full_screen).
- `Ocultar interface`: oculta tudo exceto a tela. Para sair desta vista, clique em `Sair` no canto inferior direito.
- `Próxima página`: abre a próxima [página](../pages).
- `Página anterior`: abre a [página](../pages) anterior.
- `Selecionar tudo`: seleciona todos os elementos da tela.
- `Colar`: cola o conteúdo da área de transferência.
- `Ferramenta 1–10`: ativa a ferramenta na posição indicada da barra.

Ajuste os incrementos de rotação e zoom da tela em `Configurações` → `Comportamentos`.

---

## Mouse

### Configurações do mouse

|                      Propriedade | Padrão | Descrição                                                                                        |
| -------------------------------: | :----: | :----------------------------------------------------------------------------------------------- |
| Ocultar cursor durante o desenho |  true  | Oculta o ponteiro do mouse enquanto você desenha para que ele não cubra o traço. |

### Atalhos do mouse

**Ativação de ferramentas**:

- `Esquerdo`: manter o botão esquerdo do mouse pressionado. Padrão: `Ferramenta ativa`
- `Central`: manter a roda do mouse pressionada. Padrão: `Mão`
- `Direito`: manter o botão direito do mouse pressionado. Padrão: `Posição 2 na barra`
- `Voltar`: clique no quarto botão, na lateral de alguns mouses.
- `Avançar`: clique no quinto botão, na lateral de alguns mouses.

**Ações do documento**:

_Por padrão, todas as ações do documento com o mouse estão definidas como `Nenhum`._

- `Duplo esquerdo`: clique duplo no botão esquerdo do mouse
- `Triplo esquerdo`: clique triplo no botão esquerdo do mouse
- `Duplo central`: clique duplo na roda do mouse
- `Triplo central`: clique triplo na roda do mouse
- `Duplo direito`: clique duplo no botão direito do mouse
- `Triplo direito`: clique triplo no botão direito do mouse
- `Duplo voltar`: clique duplo no quarto botão lateral do mouse
- `Triplo voltar`: clique triplo no quarto botão lateral do mouse
- `Duplo avançar`: clique duplo no quinto botão lateral do mouse
- `Triplo avançar`: clique triplo no quinto botão lateral do mouse

## Toque

### Configurações de toque

|       Propriedade | Padrão | Descrição                                                                                                                   |
| ----------------: | :----: | :-------------------------------------------------------------------------------------------------------------------------- |
| Gestos de entrada |  true  | Permite mover a tela e ajustar o zoom com gestos de toque, mesmo com uma ferramenta de desenho selecionada. |
|  Mover para gesto |  true  | Permite que os gestos de vários toque movam a tela em vez de interagir com o conteúdo de notas.             |

### Atalhos de toque

**Ativação de ferramentas**:

- `Toque`: ao tocar na tela. Padrão: `Ferramenta ativa`

**Ações do documento**:

_Por padrão, todas as ações do documento por toque estão definidas como `Nenhum`._

- `Ação de toque duplo`: dois toques
- `Ação de toque triplo`: três toques
- `Toque com dois dedos`: toque simultâneo com dois dedos
- `Toque com três dedos`: toque simultâneo com três dedos

## Teclado {#keyboard}

Em **Configurações → Entradas → Teclado**, use **Atalhos de pressão prolongada** para ativar ferramentas, **Geral** e **Projeto** para ações do documento e **Rótulo** para [formatar rótulos](#editing-a-label).

Selecione uma ação e pressione a nova combinação de teclas. Se outra ação já usar essa combinação, altere primeiro o atalho dela. Use o botão de redefinição para restaurar o atalho padrão.
Se após uma atualização um novo atalho padrão entrar em conflito com um atalho personalizado salvo, o personalizado continua funcionando. As configurações do teclado mostram as duas ações em conflito.

### Atalhos ao manter uma tecla pressionada

_Não há configuração padrão. Você pode atribuir qualquer tecla aos **ativadores de ferramentas**._

### Gerais

- `Ctrl` + `N`: Novo arquivo
- `Ctrl` + `Shift` + `N`: Novo arquivo do template
- `Ctrl` + `Shift` + `S`: Exportar
- `Ctrl` + `Shift` + `E`: Exportar como texto
- `Ctrl` + `Alt` + `Shift` + `E`: Exportar como imagem
- `Ctrl` + `Shift` + `P`: Exportar como PDF
- `Ctrl` + `Alt` + `E`: Exportar como SVG
- `Ctrl` + `Alt` + `P`: Abrir pacotes
- `Ctrl` + `Alt` + `S`: Abrir configurações
- `Escape`: cancelar

### Projecto

- `Ctrl` + `K`: abrir a pesquisa
- `Ctrl` + `Z`: Desfazer
- `Ctrl` + `Y`: Refazer
- `Ctrl` + `Shift` + `B`: abrir a caixa de diálogo do fundo
- `Ctrl` + `S`: Salvar
- `Alt` + `S`: Mudar caminho
- `Ctrl` + `+`: Ampliar
- `Ctrl` + `-`: Reduzir
- `Ctrl` + `Shift` + `Left`: Girar à esquerda
- `Ctrl` + `Shift` + `Right`: Girar à direita
- Mantenha pressionadas `Shift` + `Espaço` e arraste com o mouse ou a caneta para girar em torno do centro da tela (configurável em Configurações → Entradas → Teclado → Projeto).
- `F11`: Tela cheia
- `F12`: Ocultar interface
- `Arrow Right`: Próximo slide
- `Arrow Left`: Slide anterior
- `Page Down`: Página seguinte
- `Page Up`: Página anterior
- `Ctrl` + `Space`: Pausar apresentação
- `Ctrl` + `A`: Selecionar todos
- `Ctrl` + `V`: Colar
- `Ctrl` + (`1` - `0`): Mude para a ferramenta

### Editar um rótulo

Estes atalhos funcionam ao editar um rótulo. No macOS e no iOS, você também pode usar `Command` em vez de `Ctrl` nos atalhos padrão das rótulos.

| Atalho                 | Texto formatado    | Markdown        |
| ---------------------- | ------------------ | --------------- |
| `Ctrl` + `B`           | Negrito            | Negrito         |
| `Ctrl` + `I`           | Itálico            | Itálico         |
| `Ctrl` + `U`           | Sublinhar          | —               |
| `Ctrl` + `Shift` + `X` | Riscado            | Riscado         |
| `Ctrl` + acento grave  | —                  | Código em linha |
| `Ctrl` + `L`           | Alinhar à esquerda | —               |
| `Ctrl` + `E`           | Centralizar        | —               |
| `Ctrl` + `R`           | Alinhar à direita  | —               |
| `Ctrl` + `J`           | Justificar         | —               |

Selecione o texto a formatar ou use um atalho antes de digitar. Em Markdown, o atalho envolve a seleção em marcadores ou coloca o cursor entre eles.

## Caneta digital

### Configurações da caneta digital

|                              Propriedade |                   Valores                   | Descrição                                                                                                                                 |
| ---------------------------------------: | :-----------------------------------------: | :---------------------------------------------------------------------------------------------------------------------------------------- |
|                   Somente caneta digital | Automático, Sempre Ligado, Sempre desligado | Evita marcas acidentais da mão ou do mouse ao permitir desenhar apenas com a caneta digital.                              |
| Mostrar o botão “Somente caneta digital” |                 true, false                 | Quando o Butterfly detecta uma caneta digital, exibe um botão no editor para ativar o modo de entrada somente com caneta. |
|                          Ignorar pressão |           nunca, Primeiro, Sempre           | Controla se a pressão da caneta altera o traço e contorna leituras de pressão imprecisas de algumas canetas.              |

### Atalhos da caneta digital

Por padrão, a caneta digital usa os seguintes **ativadores de ferramentas**:

- `Caneta digital`: utilização normal da caneta. Padrão: `Ferramenta ativa`
- `Caneta invertida`: uso da caneta em modo invertido. Por padrão, usa a borracha de caminhos integrada e mantém as associações salvas.
- `Primeiro`: ao manter o botão principal pressionado, se disponível. Padrão: `Posição 3 na barra` (geralmente a borracha de caminhos)
- `Segundo`: ao manter o botão secundário pressionado, se disponível. Padrão: `Posição 2 na barra`

_Por padrão, todas as **ações do documento** com a caneta estão definidas como `Nenhum`._

- `Toque duplo – caneta`: dois toques com a caneta
- `Toque triplo – caneta`: três toques com a caneta
- `Toque duplo – caneta invertida`: dois toques com a caneta invertida
- `Toque triplo – caneta invertida`: três toques com a caneta invertida
- `Toque duplo – primeiro botão`: dois toques com a caneta e o botão principal pressionado
- `Toque triplo – primeiro botão`: três toques com a caneta e o botão principal pressionado
- `Toque duplo – segundo botão`: dois toques com a caneta e o botão secundário pressionado
- `Toque triplo – segundo botão`: três toques com a caneta e o botão secundário pressionado
