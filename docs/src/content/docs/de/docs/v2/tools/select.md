---
title: Auswahlwerkzeug
---

Markieren Sie mit dem Auswahlwerkzeug ein oder mehrere Elemente auf der Leinwand. Sie können die Auswahl anschließend verschieben, ihre Größe ändern oder ihr [Kontextmenü](../../context_menu) öffnen. Im Modus **Rechteck** ziehen Sie einen rechteckigen Auswahlrahmen auf. Mit dem **Lasso** umfahren Sie unregelmäßig geformte Inhalte.

Öffnen Sie die Eigenschaften des ausgewählten Elements, um Werte wie Position und Drehung zu ändern. Das Kontextmenü bietet Aktionen für die Zwischenablage, die Anordnung, Ebenen, Sammlungen und den Export. Halten Sie eine leere Stelle auf der Leinwand gedrückt, um den Inhalt der Zwischenablage dort einzufügen.

## Konfiguration

| Objekt                       |            Standard           | Beschreibung                                                                                                                           |
| ---------------------------- | :---------------------------: | -------------------------------------------------------------------------------------------------------------------------------------- |
| Modus                        |            Rechteck           | Auswahlmodus. Erlaubt sind Rechteck und Lasso                                                                          |
| Treffererkennung             | An beliebiger Stelle berühren | [Treffererkennung bei Formen](#hit-mode)                                                                                               |
| Proportionale Größenänderung |               —               | Klappen Sie diesen Abschnitt auf, um festzulegen, welche Teile der ausgewählten Elemente proportional skaliert werden. |

Unter **Proportionale Größenänderung** gibt es zwei voneinander unabhängige Optionen.

| Option                       | Standard | Beschreibung                                                                                                                                                                                                             |
| ---------------------------- | :------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Seitenverhältnis beibehalten |    Aus   | Behält beim Ändern der Größe die Proportionen der ausgewählten Elemente bei. Ist die Option deaktiviert, können Sie die Proportionen durch Gedrückthalten der Umschalttaste beibehalten. |
| Strichbreiten skalieren      |    Aus   | Passt die Strichbreite beim Ändern der Größe proportional an.                                                                                                                                            |

Das Schloss am Auswahlrahmen beschränkt nur die Bewegung. Es hat keinen Einfluss auf das Seitenverhältnis.

### Treffererkennung {#hit-mode}

Legt fest, welchen Teil eines Elements Sie berühren müssen, um es auszuwählen.

Die Optionen „Ränder berühren“ und „An beliebiger Stelle berühren“ gelten nur für [Formen](../shape) und [Vielecke](../polygon).

|                                        Modus | Beschreibung                                                                                    |
| -------------------------------------------: | :---------------------------------------------------------------------------------------------- |
|                         Vollständige Auswahl | Der Auswahlrahmen muss das Element vollständig umschließen.                     |
|        Nur bei Berührung des Rands auswählen | Die Form wird ausgewählt, sobald der Auswahlrahmen eine ihrer Kanten schneidet. |
| Bei Berührung an beliebiger Stelle auswählen | Die Form wird ausgewählt, sobald sich ein Teil davon im Auswahlrahmen befindet. |
