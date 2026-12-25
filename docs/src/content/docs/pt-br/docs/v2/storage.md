---
title: Armazenamento
sidebar_position: 2
---

Há várias formas de salvar notas no Butterfly.
Use o armazenamento do dispositivo ou a nuvem (WebDAV).

## Diretório de dados {#data-directory}

A pasta de dados contém os documentos, modelos e pacotes.
No computador, fica em `
/Documents/Linwood/Butterfly`.
No dispositivo móvel está em `getExternalFilesDir(null)/Linwood/Butterfly`.
Você também pode alterar essa opção em [Configurações → Dados](../settings/#data-and-connections).

Neste diretório você encontrará uma pasta `Documents`, `Templates` e `Packs`.

Alterar **Configurações → Dados → Diretório de dados** move os dados existentes do aplicativo para o novo diretório. Para explorar outras pastas sem alterar esta, adicione conexões locais.

## Conexões locais {#local}

No aplicativo nativo, abra **Configurações → Conexões → Adicionar conexão → Local**.
Escolha um nome e um diretório base e selecione **Criar**. Adicione uma conexão para cada local de armazenamento que quiser explorar. Use **Origens** na tela de arquivos para alternar entre o armazenamento padrão e as conexões. Você também pode escolher uma conexão padrão nas configurações.

Por padrão, uma conexão com o diretório base `/mnt/data/notes` salva notas em `/mnt/data/notes/Documents`, modelos em `/mnt/data/notes/Templates` e pacotes em `/mnt/data/notes/Packs`. Abra **Avançado** para alterar esses diretórios:

| Diretório de documentos                                  | Onde as notas são salvas                 |
| -------------------------------------------------------- | ---------------------------------------- |
| Vazio                                                    | Documentos desativados para esta conexão |
| `Documents` (Padrão)                  | `/mnt/data/notes/Documents`              |
| `myfolder`                                               | `/mnt/data/notes/myfolder`               |
| `.`                                                      | Diretamente em `/mnt/data/notes`         |
| `/mnt/other/notes` (caminho absoluto) | `/mnt/other/notes`                       |

As mesmas regras se aplicam aos campos dos diretórios de modelos e pacotes. Um campo vazio desativa esse tipo de pasta para a conexão sem criar uma pasta de substituição. Use `.` para salvar arquivos diretamente na pasta base.
Se deixar o diretório base vazio, indique um caminho absoluto para cada diretório ativo.
Escolher uma pasta permite acessar seu conteúdo sem importar nem mover os arquivos existentes. As conexões existentes mantêm a estrutura de pastas configurada.

Os caminhos **na tela de arquivos** são relativos ao diretório Documentos da origem selecionada. Por exemplo, `/myfolder/note.bfly` em uma conexão em que o diretório Documentos é `/mnt/data/notes` corresponde a `/mnt/data/notes/myfolder/note.bfly` no disco.
Não digite o caminho completo do dispositivo na tela de arquivos nem no diretório de notas de um modelo.
Indique os caminhos do dispositivo nas configurações de diretórios da conexão.

### Abrir e remover conexões

Uma nota aberta a partir de uma conexão mostra `@connection_name` após o caminho para identificar a origem. Uma nota `.bfly` ou `.tbfly` aberta no gerenciador de arquivos do dispositivo usa o caminho local e é salva no mesmo arquivo. Não é necessário um nome de conexão. Ao importar outros formatos, é criada uma nova nota do Butterfly ao salvar.

Remover uma conexão exclui apenas sua configuração do Butterfly. As notas, os modelos e os pacotes nas pastas conectadas não são apagados nem movidos. Adicione novamente a conexão para acessá-los. Se remover a conexão, já não poderá salvar um documento aberto através dela. Reconecte-se ou exporte a nota para outra pasta.

## Web {#web}

Os dados do aplicativo são armazenados no seu navegador. Ele é armazenado em um armazenamento local.
Abra as ferramentas de desenvolvedor no seu navegador e você verá os dados.

## Plataformas nativas

Por padrão, o aplicativo salva os dados na subpasta “Linwood/Butterfly” da pasta de documentos. A pasta é criada ao salvar dados pela primeira vez. Esta pasta pode ser alterada nas configurações.

## Armazenamento remoto {#remote}

:::note

Este recurso não está disponível na web.

:::

Os dados do aplicativo podem ser salvos em um servidor remoto. Isso é útil se você quiser compartilhar os dados com outras pessoas ou se você tiver vários computadores. Atualmente, apenas o protocolo `WebDAV` é suportado.

Para adicionar um servidor remoto, abra [Configurações → Conexões](../settings/#data-and-connections) e adicione uma conexão.
Adicione a URL do servidor remoto e o nome de usuário e senha. Depois disso, você pode especificar a pasta onde os dados são armazenados.

Para obter a URL do WebDAV, consulte a documentação:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (exemplo: `https://nextcloud.example.com/remote.php/dav/files/username/`, substitua `username` e `nextcloud.example.com` pelos valores corretos)

### Instruções para o Nextcloud

#### Como obter a URL

1. Abra `Arquivos`
  ![](@assets/img/webDAV/URLstep1.png)
2. Clique em `Configurações de arquivos` na parte inferior da barra lateral
  ![](@assets/img/webDAV/URLstep2.png)
3. Role até a seção `WebDAV` e copie a URL completa
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Volte ao Butterfly e cole a URL no campo correspondente
  ![](@assets/img/webDAV/URLstep5.png)

#### Como obter a senha e o nome de usuário

1. Clique na foto de perfil no canto para ver os dados da conta Nextcloud.
2. Clique em `Configurações`
  ![](@assets/img/webDAV/Name1.png)
3. Na aba Segurança, role até `Dispositivos e sessões`.
4. Digite um nome de sua escolha para o aplicativo.
   - “Conexão Butterfly” é um nome claro e fácil de reconhecer.
5. Clique em `Criar nova senha de aplicativo`
  ![](@assets/img/webDAV/Name2.png)
6. Após a autenticação, copie o nome de usuário associado à senha do aplicativo e cole-o no campo correspondente no Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Por fim, copie a senha e cole-a no campo correspondente no Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Concluir a configuração da conexão

Depois, clique em `Conectar`.

Se tudo estiver correto, aparecem novos campos na parte inferior da janela.
![Dois novos campos aparecem na parte inferior da janela](@assets/img/webDAV/Directory1.jpg)

No campo `Nome`, digite um nome à sua escolha para esta conexão.

No campo `Diretório`, indique onde o Butterfly deve salvar os dados na nuvem.

Por exemplo, se digitar `ButterflyDocs` em `Diretório`, o Butterfly salva todos os arquivos na pasta `ButterflyDocs` na nuvem.

:::note

- Por segurança, evite símbolos nos nomes das pastas.
- O Butterfly cria a pasta se ainda não existir.
:::

Depois de indicar o nome da pasta onde o Butterfly deve salvar as notas, clique em `Criar`.

Pronto! A sincronização com a nuvem já deve funcionar. 🎉

### Sincronização off-line {#offline}

Este recurso permite que você edite seus arquivos em servidores remotos enquanto estiver offline.
Abra o menu pop-up em um arquivo ou pasta e clique em `Sincronizar`. Isto irá baixar o arquivo ou pasta e salvá-lo localmente. Para sincronizar todo o diretório raiz, clique na marca de seleção na caixa de diálogo Criar ou clique no controle remoto na configuração e clique na marca de seleção na seção Gerenciar.

Existem algumas limitações:

- Não é possível excluir um arquivo ou pasta enquanto você está offline.
- Você não pode adicionar, editar ou excluir modelos enquanto estiver offline.

## Outros métodos de armazenamento

Se você está em um dispositivo nativo, também pode sincronizar o diretório do aplicativo com a sua plataforma favorita.
O Google Drive tem um aplicativo oficial para Windows disponível [aqui](https://www.google.com/drive/download/) e versões não oficiais na Play Store.
No Linux, você também pode usar o armazenamento remoto nativo. Mude a pasta de dados para esse local ou adicione armazenamento externo em Adicionar conexão.

## Tipos de arquivo compatíveis {#supported-file-types}

O Butterfly permite importar SVG, notas do Butterfly (.bfly) e notas do Butterfly em formato bruto (.tbfly).

Para inserir arquivos no documento ou criar arquivos de saída, consulte [Importação](../importing/) e [Exportação](../exporting/).

### Nota do Butterfly (.bfly)

Este é o formato recomendado para salvar notas.

É um arquivo ZIP com os dados da nota, sobretudo em arquivos JSON.
Os arquivos JSON incluídos não estão formatados para facilitar a leitura humana.

### Nota bruta do Butterfly (.tbfly)

Este formato é recomendado para sistemas de controle de versões como o Git.

Este arquivo **não** é um ZIP. Está no formato _JSON_.
Contém todos os dados da nota em um único arquivo JSON formatado para facilitar a leitura. Leva mais tempo para carregar do que uma nota normal do Butterfly.

### Svg

Este formato não salva informações sobre a nota!
O Butterfly importa este arquivo como uma única imagem.

Use este formato _APENAS_ se a nota não puder ser alterada no Butterfly.
