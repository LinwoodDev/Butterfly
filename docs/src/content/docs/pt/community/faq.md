---
title: Perguntas Frequentes
---

Eis algumas perguntas que são feitas com frequência.

## Web

### Como faço para instalar a versão web?

Para instalar a versão web, clique no botão de instalação na barra de título.
Depois, pode usar a aplicação sem ligação à Internet.

### O Butterfly não carrega no Brave

Se utiliza o Brave e definiu «Block Fingerprinting» nos Escudos como «Aggressive», altere a opção para «Standard» ou selecione apenas «Block Fingerprinting».
Clique no ícone do escudo na barra de endereços para alterar a configuração.
Tente atualizar seu navegador para a versão mais recente.

## Dispositivos móveis

### A S Pen não é reconhecida

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Consulte [Suporte para canetas digitais](/docs/v2/stylus-support/) para conhecer o comportamento atual e as soluções alternativas.

Utilizo o sistema de entrada de dados do Flutter.
Acompanhe o progresso em [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### O Butterfly está lento

O Butterfly é otimizado a cada atualização, mas por vezes o problema está no dispositivo.

1. Primeiro, desative o modo de poupança de energia do dispositivo.
2. Depois, defina a taxa de atualização do ecrã para o valor máximo, se o dispositivo o permitir.

Assim, o Butterfly atualiza a imagem mais depressa e responde mais rapidamente.

Se estes passos não ajudarem, comunique o problema no Matrix (recomendado), Discord ou GitHub.

### O Butterfly reinicia em segundo plano

Desative a otimização da bateria para o Butterfly.  
A otimização da bateria limita a atividade das aplicações em segundo plano para poupar energia.

A Samsung e outras marcas costumam impor limites rigorosos ao consumo de bateria das aplicações que falham com frequência ou sobreaquecem o dispositivo.

Para saber como desativar a otimização da bateria para o Butterfly, consulte [Don’t kill my app!](https://dontkillmyapp.com/).

### Suporte para iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

O Butterfly está disponível em versão de teste para iOS. Clique [aqui](https://butterfly.linwood.dev/downloads/ios) para descarregar a aplicação. Veja [aqui](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878) por que a aplicação não está disponível na App Store.

## Computadores

### A entrada com a caneta digital não é reconhecida

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Consulte [Suporte para canetas digitais](/docs/v2/stylus-support/) para conhecer o comportamento atual, as definições e as ligações para os problemas.

Utilizo o sistema de entrada de dados do Flutter.
Já existem pedidos para acompanhar o problema:
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Estes problemas já foram comunicados há algum tempo. A versão web deve funcionar bem por enquanto.
