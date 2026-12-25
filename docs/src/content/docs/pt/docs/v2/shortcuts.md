---
title: Atalhos
---

Os atalhos associam entradas específicas a ações no editor.

## Configurar atalhos {#configure}

Abra `Definições` → `Entradas` e escolha o método a configurar, como `Rato`, `Toque`, `Teclado` ou `Caneta digital`. A lista mostra as entradas configuráveis e as ações atualmente associadas.

Estas ações dividem-se em [ativadores de ferramentas](#tool-activators) e [ações do documento](#document-actions).

**Nota:** atribuir um atalho ao toque duplo ou triplo retém temporariamente a entrada normal do botão do rato, do toque ou da caneta correspondente. Um único toque curto é processado 500 ms depois de soltar. Um movimento superior a 18 píxeis lógicos desde a posição inicial liberta a entrada de imediato, sem atrasar o desenho. Defina ambos os atalhos dessa entrada como `Nenhum` para eliminar a espera. Os atalhos de pressão prolongada de teclas e de toque com dois ou três dedos não ativam esta espera.

## Ativação de ferramentas {#tool-activators}

Personalize os controlos ao atribuir ferramentas a cada entrada.

**Nota:** os ativadores são ignorados quando certas ferramentas estão selecionadas, como Seleção, Etiqueta e Área.

- `Nenhum`: nada acontece.
- `Ferramenta ativa`: a entrada usa a ferramenta selecionada na barra de ferramentas.
- `Mão`: usa a mão como [ferramenta temporária](../tools#temporary-tools) para deslocar a vista pela tela.
- `Predefinições`: escolha uma predefinição de um pacote integrado ou do utilizador como [ferramenta temporária](../tools#temporary-tools), independentemente da barra. Os atalhos mostram o nome da ferramenta seguido do nome do pacote. As definições guardam apenas o caminho do pacote e da predefinição, por isso as alterações também se aplicam à entrada.
- `Ferramenta específica da barra`: usa a ferramenta na posição indicada da barra como [ferramenta temporária](../tools#temporary-tools). As posições são contadas da esquerda para a direita. A posição `1` seleciona a primeira ferramenta à esquerda. A captura de ecrã abaixo mostra como as posições são numeradas. Para reordenar as ferramentas, consulte [Personalizar a barra de ferramentas](../intro/#customizing-the-toolbar).

![Barra de ferramentas numerada](toolbar_numbered.png)

## Ações do documento {#document-actions}

- `Nenhum`: nada acontece.
- `Pressão prolongada`: abre o [menu de contexto](../context_menu).
- `Pesquisar`: procura páginas e ferramentas no documento.
- `Desfazer`: ativa a ferramenta [Desfazer](../tools/undo).
- `Refazer`: ativa a ferramenta [Refazer](../tools/redo).
- `Fundo`: abre a [caixa de diálogo do fundo](../background).
- `Guardar`: guarda o estado atual do documento.
- `Alterar caminho`: altera o local do documento em relação à pasta `Documents` na [pasta de dados](../storage/#data-directory).
- `Ampliar`: aumenta o zoom da tela na posição atual. Consulte [Câmara](../utilities/#camera).
- `Reduzir`: diminui o zoom da tela na posição atual. Consulte [Câmara](../utilities/#camera).
- `Rodar à esquerda`: roda a tela no sentido contrário ao dos ponteiros do relógio. Consulte [Câmara](../utilities/#camera).
- `Rodar à direita`: roda a tela no sentido dos ponteiros do relógio. Consulte [Câmara](../utilities/#camera).
- `Ecrã inteiro`: alterna o modo de [ecrã inteiro](../tools/full_screen).
- `Ocultar interface`: oculta tudo exceto a tela. Para sair desta vista, clique em `Sair` no canto inferior direito.
- `Página seguinte`: abre a [página](../pages) seguinte.
- `Página anterior`: abre a [página](../pages) anterior.
- `Selecionar tudo`: seleciona todos os elementos da tela.
- `Colar`: cola o conteúdo da área de transferência.
- `Ferramenta 1–10`: ativa a ferramenta na posição indicada da barra.

Ajuste os incrementos de rotação e zoom da tela em `Definições` → `Comportamentos`.

---

## Rato

### Definições do rato

|                      Propriedade | Padrão | Descrição                                                                          |
| -------------------------------: | :----: | :--------------------------------------------------------------------------------- |
| Ocultar cursor durante o desenho |  true  | Oculta o ponteiro do rato enquanto desenha para não tapar o traço. |

### Atalhos do rato

**Ativação de ferramentas**:

- `Esquerdo`: manter premido o botão esquerdo do rato. Predefinição: `Ferramenta ativa`
- `Central`: manter premida a roda do rato. Predefinição: `Mão`
- `Direito`: manter premido o botão direito do rato. Predefinição: `Posição 2 na barra`
- `Voltar`: clique no quarto botão, na lateral de alguns ratos.
- `Avançar`: clique no quinto botão, na lateral de alguns ratos.

**Ações do documento**:

_Por predefinição, todas as ações do documento com o rato estão definidas como `Nenhum`._

- `Duplo esquerdo`: clique duplo no botão esquerdo do rato
- `Triplo esquerdo`: clique triplo no botão esquerdo do rato
- `Duplo central`: clique duplo na roda do rato
- `Triplo central`: clique triplo na roda do rato
- `Duplo direito`: clique duplo no botão direito do rato
- `Triplo direito`: clique triplo no botão direito do rato
- `Duplo voltar`: clique duplo no quarto botão lateral do rato
- `Triplo voltar`: clique triplo no quarto botão lateral do rato
- `Duplo avançar`: clique duplo no quinto botão lateral do rato
- `Triplo avançar`: clique triplo no quinto botão lateral do rato

## Toque

### Definições de toque

|       Propriedade | Padrão | Descrição                                                                                                                   |
| ----------------: | :----: | :-------------------------------------------------------------------------------------------------------------------------- |
| Gestos de entrada |  true  | Permite mover a tela e ajustar o zoom com gestos de toque, mesmo com uma ferramenta de desenho selecionada. |
|  Mover para gesto |  true  | Permite que os gestos de vários toque movam a tela em vez de interagir com o conteúdo de notas.             |

### Atalhos de toque

**Ativação de ferramentas**:

- `Toque`: ao tocar no ecrã. Predefinição: `Ferramenta ativa`

**Ações do documento**:

_Por predefinição, todas as ações do documento por toque estão definidas como `Nenhum`._

- `Ação de toque duplo`: dois toques
- `Ação de toque triplo`: três toques
- `Toque com dois dedos`: toque simultâneo com dois dedos
- `Toque com três dedos`: toque simultâneo com três dedos

## Teclado {#keyboard}

Em **Definições → Entradas → Teclado**, use **Atalhos de pressão prolongada** para ativar ferramentas, **Geral** e **Projeto** para ações do documento e **Etiqueta** para [formatar etiquetas](#editing-a-label).

Selecione uma ação e prima a nova combinação de teclas. Se outra ação já usar essa combinação, altere primeiro o respetivo atalho. Use o botão de reposição para restaurar o atalho predefinido.
Se após uma atualização um novo atalho predefinido entrar em conflito com um atalho personalizado já guardado, o personalizado continua a funcionar. As definições do teclado mostram as duas ações em conflito.

### Atalhos ao manter uma tecla premida

_Não há configuração predefinida. Pode atribuir qualquer tecla aos **ativadores de ferramentas**._

### Geral

- `Ctrl` + `N`: Novo arquivo
- `Ctrl` + `Shift` + `N`: Novo arquivo do template
- `Ctrl` + `Shift` + `S`: Exportar
- `Ctrl` + `Shift` + `E`: Exportar como texto
- `Ctrl` + `Alt` + `Shift` + `E`: Exportar como imagem
- `Ctrl` + `Shift` + `P`: Exportar como PDF
- `Ctrl` + `Alt` + `E`: Exportar como SVG
- `Ctrl` + `Alt` + `P`: Abrir pacotes
- `Ctrl` + `Alt` + `S`: Abrir definições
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
- Mantenha premidas `Shift` + `Espaço` e arraste com o rato ou a caneta para rodar em torno do centro da tela (configurável em Definições → Entradas → Teclado → Projeto).
- `F11`: Tela cheia
- `F12`: Ocultar a IU
- `Arrow Right`: Diapositivo seguinte
- `Arrow Left`: Diapositivo anterior
- `Page Down`: Página seguinte
- `Page Up`: Página anterior
- `Ctrl` + `Space`: Pausar apresentação
- `Ctrl` + `A`: Selecionar todos
- `Ctrl` + `V`: Colar
- `Ctrl` + (`1` - `0`): Mude para a ferramenta

### Editar uma etiqueta

Estes atalhos funcionam ao editar uma etiqueta. No macOS e no iOS, também pode usar `Command` em vez de `Ctrl` nos atalhos predefinidos das etiquetas.

| Atalho                 | Texto formatado    | Markdown        |
| ---------------------- | ------------------ | --------------- |
| `Ctrl` + `B`           | Negrito            | Negrito         |
| `Ctrl` + `I`           | Itálico            | Itálico         |
| `Ctrl` + `U`           | Sublinhar          | —               |
| `Ctrl` + `Shift` + `X` | Riscado            | Riscado         |
| `Ctrl` + acento grave  | —                  | Código em linha |
| `Ctrl` + `L`           | Alinhar à esquerda | —               |
| `Ctrl` + `E`           | Centro             | —               |
| `Ctrl` + `R`           | Alinhar à direita  | —               |
| `Ctrl` + `J`           | Justificado        | —               |

Selecione o texto a formatar ou use um atalho antes de escrever. Em Markdown, o atalho envolve a seleção em marcadores ou coloca o cursor entre eles.

## Caneta digital

### Definições da caneta digital

|                                   Propriedade |                   Valores                   | Descrição                                                                                                                                      |
| --------------------------------------------: | :-----------------------------------------: | :--------------------------------------------------------------------------------------------------------------------------------------------- |
|                         Apenas caneta digital | Automático, Sempre Ligado, Sempre desligado | Evita marcas acidentais da mão ou do rato ao permitir desenhar apenas com a caneta digital.                                    |
| Mostrar o interruptor «Apenas caneta digital» |                 true, false                 | Quando o Butterfly deteta uma caneta digital, mostra um interruptor no editor para ativar o modo de escrita apenas com caneta. |
|                               Ignorar pressão |           Nunca, Primeiro, Sempre           | Controla se a pressão da caneta altera o traço e contorna leituras de pressão imprecisas de algumas canetas.                   |

### Atalhos da caneta digital

Por predefinição, a caneta digital usa os seguintes **ativadores de ferramentas**:

- `Caneta digital`: utilização normal da caneta. Predefinição: `Ferramenta ativa`
- `Caneta invertida`: uso da caneta em modo invertido. Por predefinição, usa a borracha de caminhos integrada e mantém as associações guardadas.
- `Primeiro`: ao manter premido o botão principal, se disponível. Predefinição: `Posição 3 na barra` (geralmente a borracha de caminhos)
- `Segundo`: ao manter premido o botão secundário, se disponível. Predefinição: `Posição 2 na barra`

_Por predefinição, todas as **ações do documento** com a caneta estão definidas como `Nenhum`._

- `Toque duplo – caneta`: dois toques com a caneta
- `Toque triplo – caneta`: três toques com a caneta
- `Toque duplo – caneta invertida`: dois toques com a caneta invertida
- `Toque triplo – caneta invertida`: três toques com a caneta invertida
- `Toque duplo – primeiro botão`: dois toques com a caneta e o botão principal premido
- `Toque triplo – primeiro botão`: três toques com a caneta e o botão principal premido
- `Toque duplo – segundo botão`: dois toques com a caneta e o botão secundário premido
- `Toque triplo – segundo botão`: três toques com a caneta e o botão secundário premido
