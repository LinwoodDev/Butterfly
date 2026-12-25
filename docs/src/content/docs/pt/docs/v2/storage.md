---
title: Armazenamento
sidebar_position: 2
---

Há várias formas de guardar notas no Butterfly.
Use o armazenamento do dispositivo ou a nuvem (WebDAV).

## Diretório de dados {#data-directory}

A pasta de dados contém os documentos, modelos e pacotes.
No computador, encontra-se em `
/Documents/Linwood/Butterfly`.
No dispositivo móvel está em `getExternalFilesDir(null)/Linwood/Butterfly`.
Também pode alterar esta opção em [Definições → Dados](../settings/#data-and-connections).

Neste diretório você encontrará uma pasta `Documents`, `Templates` e `Packs`.

Alterar **Definições → Dados → Pasta de dados** move os dados existentes da aplicação para a nova pasta. Para explorar outras pastas sem alterar esta, adicione ligações locais.

## Ligações locais {#local}

Na aplicação nativa, abra **Definições → Ligações → Adicionar ligação → Local**.
Escolha um nome e uma pasta base e selecione **Criar**. Adicione uma ligação para cada local de armazenamento que quiser explorar. Use **Origens** na vista de ficheiros para alternar entre o armazenamento predefinido e as ligações. Também pode escolher uma ligação predefinida nas definições.

Por predefinição, uma ligação com a pasta base `/mnt/data/notes` guarda notas em `/mnt/data/notes/Documents`, modelos em `/mnt/data/notes/Templates` e pacotes em `/mnt/data/notes/Packs`. Abra **Avançado** para alterar estas pastas:

| Diretório de documentos                                  | Onde as notas são guardadas              |
| -------------------------------------------------------- | ---------------------------------------- |
| Vazio                                                    | Documentos desativados para esta ligação |
| `Documents` (Predefinição)            | `/mnt/data/notes/Documents`              |
| `myfolder`                                               | `/mnt/data/notes/myfolder`               |
| `.`                                                      | Diretamente em `/mnt/data/notes`         |
| `/mnt/other/notes` (caminho absoluto) | `/mnt/other/notes`                       |

As mesmas regras aplicam-se aos campos das pastas de modelos e pacotes. Um campo vazio desativa esse tipo de pasta para a ligação sem criar uma pasta de substituição. Use `.` para guardar ficheiros diretamente na pasta base.
Se deixar a pasta base vazia, indique um caminho absoluto para cada pasta ativa.
Escolher uma pasta permite aceder ao seu conteúdo sem importar nem mover os ficheiros existentes. As ligações existentes mantêm a estrutura de pastas configurada.

Os caminhos **na vista de ficheiros** são relativos à pasta Documentos da origem selecionada. Por exemplo, `/myfolder/note.bfly` numa ligação em que a pasta Documentos é `/mnt/data/notes` corresponde a `/mnt/data/notes/myfolder/note.bfly` no disco.
Não introduza o caminho completo do dispositivo na vista de ficheiros nem na pasta de notas de um modelo.
Indique os caminhos do dispositivo nas definições de pastas da ligação.

### Abrir e remover ligações

Uma nota aberta a partir de uma ligação mostra `@connection_name` após o caminho para identificar a origem. Uma nota `.bfly` ou `.tbfly` aberta no gestor de ficheiros do dispositivo usa o caminho local e é guardada no mesmo ficheiro. Não é necessário um nome de ligação. Ao importar outros formatos, é criada uma nova nota do Butterfly ao guardar.

Remover uma ligação elimina apenas a respetiva configuração do Butterfly. As notas, os modelos e os pacotes nas pastas ligadas não são apagados nem movidos. Adicione novamente a ligação para lhes aceder. Se remover a ligação, já não poderá guardar um documento aberto através dela. Restabeleça a ligação ou exporte a nota para outra pasta.

## Web {#web}

Os dados do aplicativo são armazenados no seu navegador. Ele é armazenado em um armazenamento local.
Abra as ferramentas de desenvolvedor no seu navegador e você verá os dados.

## Plataformas nativas

Por predefinição, a aplicação guarda os dados na subpasta “Linwood/Butterfly” da pasta de documentos. A pasta é criada ao guardar dados pela primeira vez. Esta pasta pode ser alterada nas configurações.

## Armazenamento remoto {#remote}

:::note

Este recurso não está disponível na web.

:::

Os dados da aplicação podem ser guardados num servidor remoto. Isso é útil se você quiser compartilhar os dados com outras pessoas ou se você tiver vários computadores. Atualmente, apenas o protocolo `WebDAV` é suportado.

Para adicionar um servidor remoto, abra [Definições → Ligações](../settings/#data-and-connections) e adicione uma ligação.
Adicione a URL do servidor remoto e o nome de usuário e senha. Depois disso, você pode especificar a pasta onde os dados são armazenados.

Para obter o URL do WebDAV, consulte a documentação:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (exemplo: `https://nextcloud.example.com/remote.php/dav/files/username/`, substitua `username` e `nextcloud.example.com` pelos valores corretos)

### Instruções para o Nextcloud

#### Como obter o URL

1. Abra `Ficheiros`
  ![](@assets/img/webDAV/URLstep1.png)
2. Clique em `Definições de ficheiros` na parte inferior da barra lateral
  ![](@assets/img/webDAV/URLstep2.png)
3. Desloque-se até à secção `WebDAV` e copie o URL completo
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Volte ao Butterfly e cole o URL no campo correspondente
  ![](@assets/img/webDAV/URLstep5.png)

#### Como obter a palavra-passe e o nome de utilizador

1. Clique na foto de perfil no canto para ver os dados da conta Nextcloud.
2. Clique em `Definições`
  ![](@assets/img/webDAV/Name1.png)
3. No separador Segurança, desloque-se até `Dispositivos e sessões`.
4. Introduza um nome à sua escolha para a aplicação.
   - “Ligação Butterfly” é um nome claro e fácil de reconhecer.
5. Clique em `Criar nova palavra-passe de aplicação`
  ![](@assets/img/webDAV/Name2.png)
6. Após a autenticação, copie o nome de utilizador associado à palavra-passe da aplicação e cole-o no campo correspondente no Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Por fim, copie a palavra-passe e cole-a no campo correspondente no Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Concluir a configuração da ligação

Depois, clique em `Ligar`.

Se tudo estiver correto, aparecem novos campos na parte inferior da janela.
![Dois novos campos aparecem na parte inferior da janela](@assets/img/webDAV/Directory1.jpg)

No campo `Nome`, introduza um nome à sua escolha para esta ligação.

No campo `Pasta`, indique onde o Butterfly deve guardar os dados na nuvem.

Por exemplo, se introduzir `ButterflyDocs` em `Pasta`, o Butterfly guarda todos os ficheiros na pasta `ButterflyDocs` na nuvem.

:::note

- Por segurança, evite símbolos nos nomes das pastas.
- O Butterfly cria a pasta se ainda não existir.
:::

Depois de indicar o nome da pasta onde o Butterfly deve guardar as notas, clique em `Criar`.

Já está! A sincronização com a nuvem já deve funcionar. 🎉

### Sincronização off-line {#offline}

Este recurso permite que você edite seus arquivos em servidores remotos enquanto estiver offline.
Abra o menu pop-up em um arquivo ou pasta e clique em `Sincronizar`. Isto irá baixar o arquivo ou pasta e salvá-lo localmente. Para sincronizar todo o diretório raiz, clique na marca de seleção na caixa de diálogo Criar ou clique no controle remoto na configuração e clique na marca de seleção na seção Gerenciar.

Existem algumas limitações:

- Não é possível excluir um arquivo ou pasta enquanto você está offline.
- Você não pode adicionar, editar ou excluir modelos enquanto estiver offline.

## Outros métodos de armazenamento

Se você está em um dispositivo nativo, também pode sincronizar o diretório do aplicativo com a sua plataforma favorita.
O Google Drive tem uma aplicação oficial para Windows disponível [aqui](https://www.google.com/drive/download/) e versões não oficiais na Play Store.
No Linux, também pode usar o armazenamento remoto nativo. Mude a pasta de dados para esse local ou adicione armazenamento externo em Adicionar ligação.

## Tipos de ficheiro suportados {#supported-file-types}

O Butterfly permite importar SVG, notas do Butterfly (.bfly) e notas do Butterfly em formato bruto (.tbfly).

Para inserir ficheiros no documento ou criar ficheiros de saída, consulte [Importação](../importing/) e [Exportação](../exporting/).

### Nota do Butterfly (.bfly)

Este é o formato recomendado para guardar notas.

É um ficheiro ZIP com os dados da nota, sobretudo em ficheiros JSON.
Os ficheiros JSON incluídos não estão formatados para facilitar a leitura humana.

### Nota do Butterfly em bruto (.tbfly)

Este formato é recomendado para sistemas de controlo de versões como o Git.

Este ficheiro **não** é um ZIP. Está no formato _JSON_.
Contém todos os dados da nota num único ficheiro JSON formatado para facilitar a leitura. Demora mais a carregar do que uma nota normal do Butterfly.

### SVG

Este formato não guarda informações sobre a nota!
O Butterfly importa este ficheiro como uma única imagem.

Use este formato _APENAS_ se a nota não puder ser alterada no Butterfly.
