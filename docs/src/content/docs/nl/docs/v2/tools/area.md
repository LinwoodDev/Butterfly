---
title: Gebied
---

Met het gebiedsgereedschap kun je gebieden maken, bewerken en verwijderen.

Lees [Gebieden](../../areas) om te zien hoe gebieden werken.

## acties

| Muis                                       | Aanraking                  | actie                                          |
| :----------------------------------------- | :------------------------- | :--------------------------------------------- |
| Vanaf een lege plek slepen                 | Vanaf een lege plek slepen | Maak een nieuw gebied                          |
| Binnen een gebied slepen                   | Binnen een gebied slepen   | Het gebied met de inhoud verplaatsen           |
| Op een gebied klikken                      | Op een gebied tikken       | Grepen voor het aanpassen van de grootte tonen |
| Een greep slepen                           | Een greep slepen           | De grootte van het gebied aanpassen            |
| Met de middelste muisknop ingedrukt slepen | Twee vingers               | Het canvas verplaatsen                         |
| **Ctrl** ingedrukt houden en slepen        | Lang indrukken en slepen   | Een gebied binnen een ander gebied maken       |
| Klik met rechtermuisknop                   | Lang indrukken en loslaten | Het gebied bewerken                            |

## Instellingen {#configuration}

|            Eigenschap |    Standaard   | Beschrijving                                                                                                                                                                                                                                                                                                                                                                                                             |
| --------------------: | :------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|         Vraag om naam |      false     | Of er vóór het maken om een naam wordt gevraagd.                                                                                                                                                                                                                                                                                                                                                         |
|                 Kleur | Niet ingesteld | Optionele kleur voor het weergeven van het gebied.                                                                                                                                                                                                                                                                                                                                                       |
| Voorkeursinstellingen |      geen      | Voorinstellingen voor afmetingen en verhoudingen in de grootte-instellingen van het gebied.                                                                                                                                                                                                                                                                                                              |
|               Breedte |       `0`      | De vaste breedte voor nieuwe gebieden. Bij de waarde `0` wordt deze instelling genegeerd.                                                                                                                                                                                                                                                                                                |
|                Hoogte |       `0`      | De vaste hoogte voor nieuwe gebieden. Bij de waarde `0` wordt deze instelling genegeerd.                                                                                                                                                                                                                                                                                                 |
|     Aspect verhouding |       `0`      | De vaste beeldverhouding voor nieuwe gebieden. Kies een voorinstelling met de keuzeknoppen of typ een aangepaste waarde in het invoerveld. De beeldverhouding is de breedte gedeeld door de hoogte. Bij waarden onder `1` is het gebied hoger dan breed en boven `1` breder dan hoog. Bij de waarde `0` wordt deze instelling genegeerd. |

Er zijn drie beeldverhouding voorinstellingen:

- Vierkant (1:1)
- Staande pagina (1/sqrt(2)) – de standaardverhouding van een staand A4-vel.
- Liggende pagina (sqrt(2)) – de standaardverhouding van een liggend A4-vel.
