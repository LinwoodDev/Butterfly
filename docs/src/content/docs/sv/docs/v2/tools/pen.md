---
title: Penna
---

Med det här verktyget kan du rita streck på den oändliga ritytan!

Streck är de linjer du ritar med pennan.

Välj en enfärgad yta, en övertoning, en bild eller en SVG för streck och fyllning i verktygets egenskaper. Se [Färgläggning](../../paints/) för inställningarna för varje typ.

Pennverktyget har många egenskaper och du kan till och med göra en överstrykningspenna av det!

## Så använder du ~~pennan~~ överstrykningspennan

Du kan använda pennverktyget som överstrykningspenna om du vill!

### Följ dessa steg eller se videon nedan

Lägg först till ett nytt pennverktyg i verktygsfältet

1. Tryck på knappen + i verktygsfältet!
2. Lägg till en penna
3. Håll ned den nya pennikonen för att flytta den
   - Obs! När du flyttar ett verktyg bör du anpassa inställningarna på fliken Beteenden så att
     rätt verktyg aktiveras för varje inmatning

Anpassa sedan den nya pennan

1. Öppna egenskapspanelen för den nya pennan genom att trycka på den igen
2. Byt namn på pennan genom att dubbeltrycka på verktygets namn.
3. När du har döpt om pennan till överstrykningspenna trycker du på ikonen
   för att byta till en som ser ut som en överstrykningspenna

När du har ändrat verktygets utseende återstår ett sista steg. Nu är det dags att ändra egenskaperna!

1. Ange ett högt värde för streckbredden, till exempel 50.
   En överstrykningspenna gör ju breda streck
2. Ställ in avsmalningen på 0.  
   En överstrykningspenna har jämn streckbredd.
3. Ställ även in utjämningen på 0.  
   En överstrykningspenna jämnar aldrig ut strecken.
4. Ställ in streckutjämningen på maxvärdet (1)  
   för att göra överstrykningspennans streck rakare :]
5. Ändra [färgens alfavärde](../../paints/#solid-color) till ungefär 50.
   Då syns strecken under överstrykningen fortfarande.

### Videon visar stegen ovan

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  Din webbläsare stöder inte videoelementet.
</video>

**Grattis, nu har du en överstrykningspenna!**

## Konfiguration

|        Egenskap |                  Standard                  | Beskrivning                                                                                                                         |
| --------------: | :----------------------------------------: | :---------------------------------------------------------------------------------------------------------------------------------- |
|    Zoomberoende |                    false                   | Ändrar streckbredden efter zoomnivån.                                                                               |
| Kombinera banor |                    false                   | Slår ihop alla streck som vidrörs till en enda bana                                                                                 |
| Formigenkänning |  av (fördröjning 0,5 s) | Försöker känna igen former medan du ritar. Om en form känns igen ersätts teckningen med den formen. |
|     Streckbredd |                      5                     | Streckets bredd                                                                                                                     |
|      Avsmalning |             0.4            | Hur trycket påverkar streckbredden                                                                                                  |
|       Utjämning |             0.5            | Jämnar ut streckets kanter.                                                                                         |
| Streckutjämning |             0.3            | Hur nära pennan följer musens rörelser.                                                                             |
|          Streck |     Enfärgad (svart)    | [Färgläggning](../../paints/) längs pennans bana.                                                                   |
|            Fyll | Enfärgad (genomskinlig) | [Färgläggning](../../paints/) inuti en sluten bana.                                                                 |
