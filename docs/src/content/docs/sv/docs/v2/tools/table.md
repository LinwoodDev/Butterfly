---
title: Tabell
---

Använd tabellverktyget för att lägga till ett rutnät av celler på ritytan. Lägg till verktyget via **Lägg till → Ytor**, välj det och tryck eller klicka på en tom plats för att skapa en tabell. Standardtabellen har tre rader och tre kolumner. Den ursprungliga storleken bestäms av antalet rader och kolumner om du inte anger en fast bredd eller höjd i verktygets egenskaper.

## Konfigurera verktyget

Välj tabellverktyget igen för att öppna dess egenskaper. Du kan ställa in antalet rader och kolumner, bredd och höjd, kantlinjernas färg, streckbredd och stil, fyllningsfärg och om utseendet ska bero på zoomnivån. Använd [färgväljaren](../../colors/) för kantlinjer och fyllningar. Inställningarna gäller tabeller som du skapar med verktyget.

## Redigera en befintlig tabell

- Välj en cell med tabellverktyget. Dra över celler för att markera ett intervall.
- Öppna cellens kontextmeny för att infoga en rad ovanför eller nedanför, infoga en kolumn före eller efter eller ta bort cellens rad eller kolumn. En tabell måste ha minst en rad och en kolumn kvar.
- Öppna **Egenskaper** i kontextmenyn för att ändra den valda cellens fyllning, kantlinjer, radhöjd eller kolumnbredd. Ändringar av radhöjd och kolumnbredd påverkar hela den berörda raden eller kolumnen.
- Välj en kantlinje för att redigera hela linjen. Välj samma linje igen för att redigera ett enskilt segment. Öppna **Egenskaper** för att ändra färg, bredd eller streckstil.
- Dra i en inre kantlinje för att ändra storleken på angränsande rader eller kolumner.

Om du vill ändra hela tabellen markerar du tabellelementet och ändrar antalet rader och kolumner, kantlinjerna och fyllningen i dess egenskaper. Använd [markeringsverktyget](../select/) för att flytta eller ordna tabellen tillsammans med andra element på ritytan.

Tabellverktyget skapar ett visuellt rutnät. Det stöder varken kalkylbladsformler eller textredigering i celler. Lägg till [etiketter](../label/) separat om du behöver text ovanpå en tabell.

## Konfiguration

Inställningarna gäller nya tabeller. Markera en befintlig tabell för att redigera dess egenskaper.

| Egenskap     | Standard                  | Beskrivning                                                                                                                                                                  |
| ------------ | ------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Rader        | 3                         | Ursprungligt antal rader.                                                                                                                                    |
| Kolumner     | 3                         | Ursprungligt antal kolumner.                                                                                                                                 |
| Bredd        | 0                         | Fast tabellbredd. Med `0` används standardbredden baserad på kolumnerna.                                                                     |
| Höjd         | 0                         | Fast tabellhöjd. Med `0` används standardhöjden baserad på raderna.                                                                          |
| Kantlinje    | Svart, heldragen, bredd 1 | Färg, bredd och streckstil för tabellens kantlinjer. För linjer som inte är heldragna kan du även ställa in längden på streck och mellanrum. |
| Fyll         | Genomskinlig              | Tabellens bakgrundsfärg och alfavärde.                                                                                                                       |
| Zoomberoende | Av                        | Ändrar storleken på tabellen när den skapas utifrån zoomnivån.                                                                                               |
