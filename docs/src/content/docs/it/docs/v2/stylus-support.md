---
title: Supporto per la penna digitale
---

Questa pagina descrive il funzionamento attuale della penna digitale in Butterfly.

## Piattaforme supportate

- **Android e dispositivi mobili** – La penna digitale offre i risultati migliori su queste piattaforme, che oggi godono del supporto più completo.
- **Desktop (Linux)** – La gestione degli input di Flutter limita per ora il supporto per la penna digitale.
- **Web** – La versione web è spesso una buona alternativa quando la penna funziona in modo irregolare sul desktop.

## Impostazioni della penna digitale

Trovi le opzioni in **Impostazioni → Dispositivi di input → Penna digitale**.

Consulta [Impostazioni](../settings/#inputs-and-view) per le altre opzioni di input e visualizzazione.

- **Solo penna digitale** (modificata nella versione 2.5) evita i tratti involontari causati dal tocco delle dita mentre usi la penna.
- **Mostra l’interruttore Solo penna digitale** – Quando Butterfly rileva una penna, compare un interruttore per passare rapidamente a questa modalità. Puoi disattivarlo in **Impostazioni → Dispositivi di input → Penna digitale**.
- **Ignora pressione** è utile quando le misurazioni della pressione sono poco affidabili. Per esempio, questa opzione aiuta quando Firefox segnala una pressione errata al primo contatto.
- Il **test del puntatore** mostra gli eventi del puntatore e della penna segnalati dal dispositivo.

## Scorciatoie della penna e test del puntatore

Butterfly supporta le scorciatoie della penna. L’assegnazione dei pulsanti varia in base al dispositivo e al sistema operativo. Se le scorciatoie non funzionano come previsto, apri prima il **test del puntatore** e controlla i valori dei pulsanti.

Puoi assegnare ai pulsanti [l’attivazione degli strumenti e le azioni del documento](../shortcuts/#tool-activators).

- Il **pulsante principale** di solito appare come `10` (`2`).
- Il **pulsante secondario** di solito appare come `100` (`4`) o `100000` (`32`).

Questi valori rappresentano i bit associati ai pulsanti del dispositivo di puntamento.

## Limiti noti di Flutter

Alcuni problemi della penna dipendono dalla gestione degli input di Flutter.

- Problema di tracciamento della S Pen su Android – [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problema con la penna digitale su Linux – [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Se il problema riguarda il tuo dispositivo, segnalalo anche nel registro dei problemi di Butterfly indicando piattaforma, modello e versione dell’app.
