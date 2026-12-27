---
title: Strumento «Penna»
---

Con questo strumento puoi disegnare tratti sulla tela infinita.

I tratti sono le linee che disegni con la penna.

Nelle proprietà dello strumento scegli un colore uniforme, una sfumatura, un’immagine o un SVG per il contorno e il riempimento. Consulta [Pitture](../../paints/) per le impostazioni di ciascun tipo.

Le numerose impostazioni della penna permettono persino di trasformarla in un evidenziatore.

## Come usare la ~~penna~~ come evidenziatore

Puoi usare la penna come evidenziatore.

### Segui questi passaggi o guarda il video qui sotto

Per prima cosa aggiungi una penna alla barra degli strumenti.

1. Premi il pulsante + nella barra degli strumenti.
2. Aggiungi una penna.
3. Tieni premuta l’icona della nuova penna per spostarla.
   - Dopo aver spostato uno strumento, controlla le impostazioni di comportamento affinché ogni input attivi lo strumento giusto.

Poi modifica la nuova penna.

1. Premi di nuovo la penna per aprire il pannello delle proprietà.
2. Tocca due volte il nome dello strumento per rinominare la penna.
3. Dopo aver rinominato la penna «Evidenziatore», premi l’icona e scegli quella di un evidenziatore.

Hai finito di modificare l’aspetto dello strumento. Ora modifica le proprietà.

1. Imposta uno spessore elevato per il tratto, ad esempio 50.
   Gli evidenziatori lasciano tratti spessi.
2. Imposta l’assottigliamento su 0.  
   Il tratto di un evidenziatore ha uno spessore costante.
3. Imposta anche la levigatura su 0.  
   Gli evidenziatori non smussano i tratti.
4. Imposta la stabilizzazione al massimo (1) per ottenere tratti più rettilinei.
5. Imposta il [valore alfa della pittura](../../paints/#solid-color) a circa 50.
   In questo modo i tratti sotto l’evidenziazione restano visibili.

### Il video mostra i passaggi descritti sopra

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  Il browser non supporta il tag video.
</video>

**Complimenti, il tuo evidenziatore è pronto!**

## Configurazione

|                  Proprietà |                        Predefinito                        | Descrizione                                                                                                                                                 |
| -------------------------: | :-------------------------------------------------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------- |
|      Dipendente dallo zoom |                           false                           | Regola lo spessore del tratto in base al livello di zoom.                                                                                   |
|           Combina percorsi |                           false                           | Unisce tutti i tratti toccati in un unico tracciato.                                                                                        |
|          Rilevamento Forme | false (ritardo: 0,5 s) | Tenta di riconoscere le forme mentre disegni. Se viene riconosciuta una forma, il tratto viene sostituito con quella forma. |
|            Spessore tratto |                             5                             | Lo spessore del tratto                                                                                                                                      |
|               Sottigliezza |                    0.4                    | Effetto della pressione sullo spessore del tratto                                                                                                           |
|                 Smussatura |                    0.5                    | Smussa i bordi del tratto.                                                                                                                  |
| Stabilizzazione del tratto |                    0.3                    | Quanto fedelmente la penna segue il movimento del mouse.                                                                                    |
|                     Tratto |         Colore uniforme (nero)         | [Pittura](../../paints/) applicata al tracciato della penna.                                                                                |
|                     Riempi |      Colore uniforme (trasparente)     | [Pittura](../../paints/) applicata all’interno di un tracciato chiuso.                                                                      |
