---
title: Configurações
---

Abra as **Definições** através do botão de engrenagem no ecrã inicial ou do menu do Butterfly num documento. Use o campo de pesquisa para procurar uma definição pelo nome. Muitas páginas de definições permitem repor os valores predefinidos da secção.

## Geral e personalização

**Geral** mostra a versão atual e ligações para as notas de versão, o suporte, o código-fonte e as informações do projeto. **Personalização** permite configurar o tema, o estilo, o idioma, a densidade da interface, o alto contraste e, quando disponível, a barra de título nativa.

Use **Copiar informações do sistema** para copiar a versão do Butterfly, os dados disponíveis do dispositivo e do sistema operativo e a RAM indicada. **Comunicar um erro** permite rever estes dados e decidir se os inclui no formulário do GitHub. O campo **Relevant log output** inclui informações do sistema, o erro atual e o rastreio da pilha, se disponíveis, e até três avisos ou erros dos últimos cinco minutos. As entradas longas são abreviadas. Remova os dados privados da pré-visualização antes de abrir o GitHub. A ligação envia os dados incluídos à Linwood e ao GitHub.

## Comportamentos

Escolha se o Butterfly guarda automaticamente, aguarda um intervalo, mantém o botão Guardar visível ou exige que guarde manualmente. Se optar pela gravação automática com atraso, defina também o intervalo aqui. Também pode escolher o que abrir ao iniciar e se a aplicação arranca em ecrã inteiro.

A página **Estados do documento** em Comportamentos determina as definições do editor que o Butterfly memoriza entre sessões. Pode memorizar a página atual, a posição da câmara, os bloqueios, a ferramenta selecionada e o estado do navegador, das camadas e das áreas. Estas preferências de visualização e edição são independentes do conteúdo do documento.

O **enquadramento automático das miniaturas** define a parte da última página ativa capturada pela opção **Atualizar miniatura ao fechar**. A opção predefinida, **Conteúdo da página inteira**, ajusta todo o conteúdo visível à miniatura. Escolha **Última visualização** para capturar a vista que deixou no ecrã. Os novos documentos têm as atualizações automáticas ativadas. Capturar uma miniatura manualmente desativa-as nesse documento.

As **opções de colaboração** definem o comportamento inicial da barra de ferramentas, da página, da área, dos cursores e das pré-visualizações em tempo real nas novas [sessões de colaboração](../collaboration/#collaboration-options).

Outras definições de comportamento regulam a navegação na tela, a representação e a colocação dos conteúdos importados. Por exemplo, **Distribuir por páginas** afeta as importações paginadas e **Escala de imagem** altera o tamanho das imagens importadas.

### Tamanho do cache imagem

Em **Definições → Comportamentos → Tamanho da cache de imagens**, limite a memória que o Butterfly usa na cache de imagens **por documento aberto**. Uma cache maior pode tornar o deslocamento mais fluido em notas com muitas imagens.

Por predefinição, o modo **Automático** escolhe um limite com base na RAM indicada pelo dispositivo. Este valor pode ser ligeiramente inferior à capacidade anunciada.

| RAM típica do dispositivo | RAM indicada            | Limite automático por documento |
| ------------------------- | ----------------------- | ------------------------------: |
| 4 GB ou menos             | Menos de 5 GiB          |                         128 MiB |
| 6 GB                      | De 5 a menos de 7 GiB   |                         192 MiB |
| 8 GB                      | De 7 a menos de 10 GiB  |                         256 MiB |
| 12 GB                     | De 10 a menos de 14 GiB |                         384 MiB |
| 16 GB ou mais             | 14 GiB ou mais          |                         512 MiB |

Se o Butterfly não conseguir detetar a RAM do dispositivo, usa 128 MiB.

Para definir um limite próprio, arraste o controlo de deslize ou introduza um valor exato em MiB. **Intervalo alargado** permite arrastar o controlo para valores mais altos sem alterar a seleção atual ao ativar a opção. Escolha **Automático** para repor o limite recomendado e selecione **Guardar**.

## Entrada e visualização {#inputs-and-view}

**Dispositivos de entrada** inclui páginas separadas para rato, toque, teclado e caneta digital. Configure a ativação das ferramentas e as ações do documento, ajuste a sensibilidade e verifique os eventos de entrada com o teste de ponteiro. Para mais detalhes, consulte [Atalhos](../shortcuts/) e [Suporte à caneta](../stylus-support/).

**Visualizar** permite ajustar os controlos de zoom, o painel de propriedades, a posição e o tamanho da barra de ferramentas, a barra de navegação e as pré-visualizações do navegador. A secção Início determina se as miniaturas e as extensões dos ficheiros ficam visíveis. Estas definições aplicam-se a todos os documentos. O separador [Câmara dos utilitários](../utilities/#camera) altera a vista do documento atual.

Para os **controlos da câmara**, pode escolher **Temporário no telemóvel** (predefinição), **Oculto**, **Temporário** ou **Sempre**. Os controlos temporários aparecem ao alterar o zoom ou rodar a vista e desaparecem após cinco segundos de inatividade. Permanecem visíveis enquanto interage com eles ou edita um valor. O modo Temporário no telemóvel mantém os controlos sempre visíveis em ecrãs maiores. Em Visualizar, escolha separadamente a posição, a disposição e a apresentação da rotação.

## Dados e ligações {#data-and-connections}

**Dados** inclui opções para cópias de segurança e a pasta de dados, gestão de modelos e pacotes, exportação de ficheiros e importação, exportação ou reposição das definições. Antes de alterar a pasta de dados, consulte [Armazenamento](../storage/#data-directory) para saber onde o Butterfly guarda os documentos e recursos reutilizáveis.

**Ligações** permite gerir o armazenamento externo nas plataformas nativas suportadas. Adicione uma ligação, escolha a ligação predefinida ou abra uma para a gerir. Consulte [Armazenamento remoto](../storage/#remote) para configurar o WebDAV e saber como funciona a sincronização sem ligação. As ligações não estão disponíveis na aplicação Web.

## Experiências e registos

**Experiências** inclui funcionalidades opcionais que podem mudar, como a [colaboração](../collaboration/). **Registos** fornece informações de diagnóstico para investigar problemas ou comunicar erros.
