---
title: Colaboração
---

:::caution[🧪 Experimento]

Para usar esta funcionalidade, ative a opção experimental correspondente. Saiba mais [aqui](/community/nightly#experiments).
Todo o conteúdo desta seção pode mudar.

:::

## Introdução

O Butterfly permite a colaboração desde a versão 2.0 beta. Assim, várias pessoas podem editar o mesmo arquivo ao mesmo tempo. Isso facilita a colaboração em um documento.

## Opções de colaboração

Abra **Opções de colaboração** em **Configurações → Comportamentos** ou use o botão de engrenagem ao iniciar, consultar ou entrar em uma sessão. Escolha **Salvar como padrão** para sessões futuras ou **Salvar para esta sessão** para alterar apenas a conexão atual.

- **Sincronizar barra de ferramentas** compartilha as alterações na barra. A opção está desativada por padrão.
- **Sincronizar página atual** acompanha as mudanças de página. Está desativada por padrão para que os participantes possam trabalhar em páginas diferentes. As alterações continuam sendo aplicadas na página em que foram feitas.
- **Sincronizar área atual** acompanha as mudanças de área quando **Sincronizar página atual** está ativa. A opção está desativada por padrão.
- **Mostrar cursores dos colaboradores** e **Mostrar pré-visualizações em tempo real** controlam as atividades dos outros participantes visíveis na página atual. Ambas estão ativas por padrão. Ocultar as pré-visualizações em tempo real pode melhorar o desempenho em dispositivos mais lentos.

Para sincronizar a barra, página ou área, tanto o remetente como o destinatário têm de ativar a opção correspondente. As opções da sessão deixam de se aplicar ao terminar a conexão.

## Swamp

O Swamp é um protocolo para compartilhar documentos com outras pessoas através de um servidor remoto. É útil quando a outra pessoa está em outra rede. O servidor apenas intermedeia a conexão e não consegue ler os dados, pois estão protegidos por criptografia de ponta a ponta.

### Configurar o Swamp

Crie um servidor Swamp no [site do Swamp](https://swamp.linwood.dev).
Insira a URL do servidor na tela de colaboração. A URL deve ter o formato `wss://example.com` ou `ws://example.com`. A versão web só permite conexões seguras. Verifique também se o servidor está acessível pela Internet.

Clique em `Iniciar` para iniciar o servidor. Use o link fornecido para compartilhar o documento com outras pessoas. Basta inserir o link na caixa de diálogo de conexão e clicar em `Conectar`. Assim, elas se conectam ao servidor e podem editar o documento.

Ao clicar em **Conectar** ou abrir um link de convite, o Butterfly tenta entrar como convidado. Se o servidor exigir autenticação, o Butterfly abre uma caixa de diálogo para pedir o token de acesso.

Para hospedar uma sessão, pode ser necessário um token com permissão para criar salas. Para exigir um token de quem hospeda a sessão e permitir a entrada de convidados, configure uma fonte de autenticação e defina `SWAMP_AUTH_REQUIRE_CONNECTION=false` e `SWAMP_AUTH_REQUIRE_CREATE=true`. Consulte as [configurações de autenticação do Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Use **Lembrar token deste servidor** para salvar o token em armazenamento seguro após estabelecer a conexão. O Butterfly salva separadamente os tokens para hospedar sessões e para participar nelas. Para esquecer um token, desmarque a opção da próxima vez que o usar para se conectar. Os links de convite não incluem tokens de acesso.

## WebSocket

O Butterfly usa um servidor WebSocket hospedado no seu computador. O servidor precisa estar acessível pela internet ou pela rede local. O cliente se conecta a este servidor. O servidor sincroniza todas as alterações e eventos com todos os clientes.

### Configurar o servidor

:::note

A função de servidor não está disponível na versão web.

:::

Primeiro, ative a função experimental de colaboração nas configurações. Depois, abra o documento que pretende compartilhar. No canto superior esquerdo, clique no botão de compartilhamento à direita do título. Abre-se uma janela de diálogo. Clique em `Iniciar servidor`.

Por padrão, o servidor usa a porta `28005` em todas as interfaces. Você pode alterar esse valor na caixa de diálogo. Verifique se o cliente consegue acessar o servidor.
Na rede local, deve funcionar sem configuração adicional. Para acessar o servidor pela Internet, configure o redirecionamento da porta no roteador. Saiba mais [aqui](https://en.wikipedia.org/wiki/Port_forwarding/).

Se não conseguir redirecionar a porta, use um serviço como o [ngrok](https://ngrok.com/). Será criado um túnel para o servidor local. Isso facilita o compartilhamento do documento com outras pessoas.

No ngrok, o comando seria:

```bash
ngrok http 28005
```

### Conectar ao servidor

Agora, conecte-se ao servidor. Na página inicial, clique no botão de mais, como se fosse criar um documento. Surge uma nova opção no menu, `Conectar`.

Clique nessa opção para abrir a caixa de diálogo. Insira aqui a URL de conexão.
Na mesma rede, use o endereço IP local do computador onde o servidor está em execução.
A URL deve ter o formato `ws://{ip}:28005`. Substitua `{ip}` pelo endereço IP do computador. Consulte o endereço IP com o comando `ipconfig` no Windows ou `ifconfig` no Linux. No Android, o endereço IP aparece nas configurações de Wi-Fi.

Se estiver em outra rede, use o endereço IP público do computador. Pesquise `qual é o meu IP` no seu buscador preferido. Use o formato da URL acima com o endereço IP público.

Com o ngrok, a configuração é um pouco diferente. Substitua `https` por `wss` e acrescente a porta `:28005` no fim. A URL deve ter o formato `wss://{random}:28005`. Substitua a parte aleatória pelo valor fornecido pelo ngrok.
