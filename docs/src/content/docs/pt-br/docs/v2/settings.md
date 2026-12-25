---
title: Configurações
---

Abra as **Configurações** através do botão de engrenagem na tela inicial ou do menu do Butterfly em um documento. Use o campo de pesquisa para procurar uma configuração pelo nome. Muitas páginas de configurações permitem restaurar os valores padrão da seção.

## Geral e personalização

**Geral** mostra a versão atual e links para as notas de versão, o suporte, o código-fonte e as informações do projeto. **Personalização** permite configurar o tema, o estilo, o idioma, a densidade da interface, o alto contraste e, quando disponível, a barra de título nativa.

Use **Copiar informações do sistema** para copiar a versão do Butterfly, os dados disponíveis do dispositivo e do sistema operacional e a RAM informada. **Reportar um erro** permite rever estes dados e decidir se os inclui no formulário do GitHub. O campo **Relevant log output** inclui informações do sistema, o erro atual e o rastreamento da pilha, se disponíveis, e até três avisos ou erros dos últimos cinco minutos. As entradas longas são abreviadas. Remova os dados privados da prévia antes de abrir o GitHub. O link envia os dados incluídos para a Linwood e o GitHub.

## Comportamentos

Escolha se o Butterfly salva automaticamente, aguarda um intervalo, mantém o botão Salvar visível ou exige salvamento manual. Se optar pelo salvamento automático com atraso, defina também o intervalo aqui. Também pode escolher o que abrir na inicialização e se o aplicativo abre em tela cheia.

A página **Estados do documento** em Comportamentos determina as configurações do editor que o Butterfly memoriza entre sessões. Pode memorizar a página atual, a posição da câmera, os bloqueios, a ferramenta selecionada e o estado do navegador, das camadas e das áreas. Estas preferências de visualização e edição são independentes do conteúdo do documento.

O **enquadramento automático das miniaturas** define a parte da última página ativa capturada pela opção **Atualizar miniatura ao fechar**. A opção padrão, **Conteúdo da página inteira**, ajusta todo o conteúdo visível à miniatura. Escolha **Última visualização** para capturar a vista que deixou na tela. Os novos documentos têm as atualizações automáticas ativadas. Capturar uma miniatura manualmente desativa as atualizações nesse documento.

As **opções de colaboração** definem o comportamento inicial da barra de ferramentas, da página, da área, dos cursores e das prévias em tempo real nas novas [sessões de colaboração](../collaboration/#collaboration-options).

Outras configurações de comportamento regulam a navegação na tela, a renderização e a colocação dos conteúdos importados. Por exemplo, **Distribuir por páginas** afeta as importações paginadas e **Escala de imagem** altera o tamanho das imagens importadas.

### Tamanho do cache imagem

Em **Configurações → Comportamentos → Tamanho do cache de imagens**, limite a memória que o Butterfly usa no cache de imagens **por documento aberto**. Um cache maior pode tornar a rolagem mais fluida em notas com muitas imagens.

Por padrão, o modo **Automático** escolhe um limite com base na RAM informada pelo dispositivo. Este valor pode ser ligeiramente inferior à capacidade anunciada.

| RAM típica do dispositivo | RAM informada           | Limite automático por documento |
| ------------------------- | ----------------------- | ------------------------------: |
| 4 GB ou menos             | Menos de 5 GiB          |                         128 MiB |
| 6 GB                      | De 5 a menos de 7 GiB   |                         192 MiB |
| 8 GB                      | De 7 a menos de 10 GiB  |                         256 MiB |
| 12 GB                     | De 10 a menos de 14 GiB |                         384 MiB |
| 16 GB ou mais             | 14 GiB ou mais          |                         512 MiB |

Se o Butterfly não conseguir detectar a RAM do dispositivo, usa 128 MiB.

Para definir um limite próprio, arraste o controle deslizante ou digite um valor exato em MiB. **Intervalo estendido** permite arrastar o controle para valores mais altos sem alterar a seleção atual ao ativar a opção. Escolha **Automático** para restaurar o limite recomendado e selecione **Salvar**.

## Entrada e visualização {#inputs-and-view}

**Dispositivos de entrada** inclui páginas separadas para mouse, toque, teclado e caneta digital. Configure a ativação das ferramentas e as ações do documento, ajuste a sensibilidade e verifique os eventos de entrada com o teste de ponteiro. Para mais detalhes, consulte [Atalhos](../shortcuts/) e [Suporte à caneta](../stylus-support/).

**Visualizar** permite ajustar os controles de zoom, o painel de propriedades, a posição e o tamanho da barra de ferramentas, a barra de navegação e as prévias do navegador. A seção Página inicial determina se as miniaturas e as extensões dos arquivos ficam visíveis. Estas configurações se aplicam a todos os documentos. A guia [Câmera dos utilitários](../utilities/#camera) altera a vista do documento atual.

Para os **controles da câmera**, pode escolher **Temporário no celular** (padrão), **Oculto**, **Temporário** ou **Sempre**. Os controles temporários aparecem ao alterar o zoom ou rodar a vista e desaparecem após cinco segundos de inatividade. Permanecem visíveis enquanto você os usa ou edita um valor. O modo Temporário no celular mantém os controles sempre visíveis em telas maiores. Em Visualizar, escolha separadamente a posição, a disposição e a apresentação da rotação.

## Dados e conexões {#data-and-connections}

**Dados** inclui opções para cópias de segurança e a pasta de dados, gerenciamento de modelos e pacotes, exportação de arquivos e importação, exportação ou restauração das configurações. Antes de alterar a pasta de dados, consulte [Armazenamento](../storage/#data-directory) para saber onde o Butterfly salva os documentos e recursos reutilizáveis.

**Conexões** permite gerenciar o armazenamento externo nas plataformas nativas compatíveis. Adicione uma conexão, escolha a conexão padrão ou abra uma para gerenciá-la. Consulte [Armazenamento remoto](../storage/#remote) para configurar o WebDAV e saber como funciona a sincronização offline. As conexões não estão disponíveis no aplicativo web.

## Experiências e registros

**Experiências** inclui funcionalidades opcionais que podem mudar, como a [colaboração](../collaboration/). **Registros** fornece informações de diagnóstico para investigar problemas ou comunicar erros.
