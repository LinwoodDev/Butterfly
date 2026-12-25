---
title: Colaboração
---

:::caution[🧪 Experiência]

Para usar esta funcionalidade, ative a opção experimental correspondente. Saiba mais [aqui](/community/nightly#experiments).
Todo o conteúdo desta secção pode mudar.

:::

## Introdução

O Butterfly permite a colaboração desde a versão 2.0 beta. Assim, várias pessoas podem editar o mesmo ficheiro ao mesmo tempo. Isto facilita a colaboração num documento.

## Opções de colaboração

Abra **Opções de colaboração** em **Definições → Comportamentos** ou use o botão de engrenagem ao iniciar, consultar ou participar numa sessão. Escolha **Guardar como predefinição** para sessões futuras ou **Guardar para esta sessão** para alterar apenas a ligação atual.

- **Sincronizar barra de ferramentas** partilha as alterações na barra. A opção está desativada por predefinição.
- **Sincronizar página atual** acompanha as mudanças de página. Está desativada por predefinição para que os participantes possam trabalhar em páginas diferentes. As alterações continuam a ser aplicadas na página onde foram feitas.
- **Sincronizar área atual** acompanha as mudanças de área quando **Sincronizar página atual** está ativa. A opção está desativada por predefinição.
- **Mostrar cursores dos colaboradores** e **Mostrar pré-visualizações em tempo real** controlam as atividades dos outros participantes visíveis na página atual. Ambas estão ativas por predefinição. Ocultar as pré-visualizações em tempo real pode melhorar o desempenho em dispositivos mais lentos.

Para sincronizar a barra, página ou área, tanto o remetente como o destinatário têm de ativar a opção correspondente. As opções da sessão deixam de se aplicar ao terminar a ligação.

## Swamp

O Swamp é um protocolo para partilhar documentos com outras pessoas através de um servidor remoto. É útil quando a outra pessoa está noutra rede. O servidor apenas intermedeia a ligação e não consegue ler os dados, pois estão protegidos por encriptação de ponta a ponta.

### Configurar o Swamp

Crie um servidor Swamp no [site do Swamp](https://swamp.linwood.dev).
Introduza o URL do servidor na vista de colaboração. O URL deve ter o formato `wss://example.com` ou `ws://example.com`. A versão web só permite ligações seguras. Verifique também se o servidor está acessível pela Internet.

Clique em `Iniciar` para iniciar o servidor. Use a ligação fornecida para partilhar o documento com outras pessoas. Basta introduzirem a ligação na caixa de diálogo de ligação e clicarem em `Ligar`. Assim, ligam-se ao servidor e podem editar o documento.

Ao clicar em **Ligar** ou abrir uma ligação de convite, o Butterfly tenta entrar como convidado. Se o servidor exigir autenticação, o Butterfly abre uma caixa de diálogo para pedir o token de acesso.

Para alojar uma sessão, pode ser necessário um token com permissão para criar salas. Para exigir um token de quem aloja a sessão e permitir a entrada de convidados, configure uma fonte de autenticação e defina `SWAMP_AUTH_REQUIRE_CONNECTION=false` e `SWAMP_AUTH_REQUIRE_CREATE=true`. Consulte as [definições de autenticação do Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Use **Memorizar token deste servidor** para guardar o token em armazenamento seguro após estabelecer a ligação. O Butterfly guarda separadamente os tokens para alojar sessões e para participar nelas. Para esquecer um token, desmarque a opção da próxima vez que o usar para se ligar. As ligações de convite não incluem tokens de acesso.

## WebSocket

O Butterfly usa um servidor WebSocket alojado no seu computador. O servidor tem de estar acessível pela Internet ou pela rede local. O cliente estabelece ligação com este servidor. O servidor sincroniza todas as alterações e eventos com todos os clientes.

### Configurar o servidor

:::note

A função de servidor não está disponível na versão web.

:::

Primeiro, ative a função experimental de colaboração nas definições. Depois, abra o documento que pretende partilhar. No canto superior esquerdo, clique no botão de partilha à direita do título. Abre-se uma caixa de diálogo. Clique em `Iniciar servidor`.

Por predefinição, o servidor usa a porta `28005` em todas as interfaces. Pode alterar este valor na caixa de diálogo. Verifique se o cliente consegue aceder ao servidor.
Na rede local, deve funcionar sem configuração adicional. Para aceder ao servidor pela Internet, configure o redirecionamento da porta no router. Saiba mais [aqui](https://en.wikipedia.org/wiki/Port_forwarding/).

Se não conseguir redirecionar a porta, use um serviço como o [ngrok](https://ngrok.com/). Será criado um túnel para o servidor local. Isto facilita a partilha do documento com outras pessoas.

No ngrok, o comando seria:

```bash
ngrok http 28005
```

### Ligar ao servidor

Agora, estabeleça ligação ao servidor. Na página inicial, clique no botão de mais, como se fosse criar um documento. Surge uma nova opção no menu, `Ligar`.

Clique nessa opção para abrir a caixa de diálogo. Introduza aqui o URL de ligação.
Na mesma rede, use o endereço IP local do computador onde o servidor está a funcionar.
O URL deve ter o formato `ws://{ip}:28005`. Substitua `{ip}` pelo endereço IP do computador. Consulte o endereço IP com o comando `ipconfig` no Windows ou `ifconfig` no Linux. No Android, o endereço IP aparece nas definições de Wi-Fi.

Se estiver noutra rede, use o endereço IP público do computador. Pesquise `qual é o meu IP` no seu motor de pesquisa preferido. Use o formato do URL acima com o endereço IP público.

Com o ngrok, a configuração é um pouco diferente. Substitua `https` por `wss` e acrescente a porta `:28005` no fim. O URL deve ter o formato `wss://{random}:28005`. Substitua a parte aleatória pelo valor fornecido pelo ngrok.
