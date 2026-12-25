---
title: Suporte à caneta
---

Esta página descreve o funcionamento atual da caneta digital no Butterfly.

## Plataformas compatíveis

- **Android e dispositivos móveis** – A caneta digital funciona melhor nestas plataformas, que atualmente oferecem o suporte mais completo.
- **Computador (Linux)** – O processamento de entradas do Flutter limita o suporte à caneta.
- **Web** – A versão web é uma boa alternativa se a caneta funcionar de forma irregular no computador.

## Configurações da caneta digital

Encontra as opções em **Configurações → Dispositivos de entrada → Caneta digital**.

Consulte [Configurações](../settings/#inputs-and-view) para conhecer as restantes opções de entrada e visualização.

- **Somente caneta digital** (alterado na versão 2.5) ajuda a evitar traços acidentais com os dedos ao usar a caneta.
- **Mostrar o interruptor do modo Somente caneta digital** – Quando o Butterfly detecta uma caneta, exibe um interruptor para ativar rapidamente este modo. Pode desativá-lo em **Configurações → Dispositivos de entrada → Caneta digital**.
- **Ignorar pressão** é útil quando as leituras de pressão são pouco confiáveis. Esta opção ajuda, por exemplo, quando o Firefox indica uma pressão incorreta no primeiro contato.
- O **teste de ponteiro** mostra os eventos do ponteiro e da caneta comunicados pelo dispositivo.

## Atalhos da caneta e teste de ponteiro

O Butterfly aceita atalhos da caneta. A atribuição dos botões varia de acordo com o dispositivo e o sistema operacional. Se os atalhos não funcionarem como esperado, abra primeiro o **teste de ponteiro** e verifique os valores dos botões.

Pode atribuir aos botões [a ativação de ferramentas e as ações do documento](../shortcuts/#tool-activators).

- O **botão principal** costuma aparecer como `10` (`2`).
- O **botão secundário** costuma aparecer como `100` (`4`) ou `100000` (`32`).

Estes valores representam os bits associados aos botões do dispositivo apontador.

## Limitações conhecidas do Flutter

Alguns problemas da caneta resultam da forma como o Flutter processa os dados de entrada.

- Problema de seguimento da S Pen no Android – [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problema com a caneta no Linux – [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Se tiver estes problemas, informe também no rastreador de problemas do Butterfly e indique a plataforma, o modelo do dispositivo e a versão do aplicativo.
