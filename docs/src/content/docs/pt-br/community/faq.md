---
title: Perguntas Frequentes
---

Eis algumas perguntas que são feitas com frequência.

## Web

### Como faço para instalar a versão web?

Para instalar a versão web, clique no botão de instalação na barra de título.
Depois, você pode usar o aplicativo offline.

### O Butterfly não carrega no Brave

Se você usa o Brave e definiu a opção “Block Fingerprinting” dos Escudos como “Aggressive”, mude para “Standard” ou selecione apenas “Block Fingerprinting”.
Clique no ícone do escudo na barra de endereços para alterar a configuração.
Tente atualizar seu navegador para a versão mais recente.

## Dispositivos móveis

### A S Pen não é reconhecida

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Consulte [Suporte para canetas digitais](/docs/v2/stylus-support/) para conhecer o comportamento atual e as soluções alternativas.

Uso o sistema de entrada de dados do Flutter.
Acompanhe o progresso em [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly é lento

Butterfly é otimizado em todas as atualizações, mas algumas vezes possa ser um problema do seu dispositivo

1. Primeiro, desative a economia de bateria do seu dispositivo.
2. Então, defina a taxa de atualização de tela para a maior possível (se houver suporte)

Isso permite que o Butterfly atualize mais rapidamente e pareça mais responsivo.

Se estes passos não ajudarem, comunique o problema no Matrix (recomendado), Discord ou GitHub.

### O Butterfly reinicia em segundo plano

Desative a otimização de bateria para o Butterfly  
Otimizações de bateria impedem que apps sejam executados normalmente em segundo plano para economizar energia.

Samsung, entre outras marcas, geralmente colocam grandes restrições de bateria em apps que travam com frequência ou superaquecem o dispositivo.

Se você não souber como desativar a otimização de bateria para o Butterfly, este site pode ajudar: [Não mate meu aplicativo!](https://dontkillmyapp.com/)

### Suporte para iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

O Butterfly está disponível para iOS em versão preliminar. Clique [aqui](https://butterfly.linwood.dev/downloads/ios) para baixar o aplicativo. Veja [aqui](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878) por que o aplicativo não está disponível na App Store.

## Computadores

### A entrada com a caneta digital não é reconhecida

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Consulte [Suporte para canetas digitais](/docs/v2/stylus-support/) para conhecer o comportamento atual, as configurações e os links dos problemas.

Uso o sistema de entrada de dados do Flutter.
Já existem registros para acompanhar o problema:
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Esses problemas já foram relatados há algum tempo. A versão web deve funcionar bem por enquanto.
