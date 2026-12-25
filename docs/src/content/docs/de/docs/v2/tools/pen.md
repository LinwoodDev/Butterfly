---
title: Stiftwerkzeug
---

Mit diesem Werkzeug können Sie Striche auf der unendlichen Leinwand zeichnen!

Ein Strich ist eine Linie, die Sie mit dem Stift zeichnen.

Wählen Sie in den Werkzeugeigenschaften für Strich und Füllung jeweils eine Vollfarbe, einen Farbverlauf, ein Bild oder eine SVG-Grafik. Die einzelnen Einstellungen finden Sie unter [Linien und Füllungen](../../paints/).

Über die Eigenschaften des Stifts können Sie ihn beispielsweise als Textmarker einrichten.

## Vom ~~Stift~~ zum Textmarker

So richten Sie einen Stift als Textmarker ein.

### Folgen Sie dieser Anleitung oder sehen Sie sich das Video unten an.

Fügen Sie zuerst einen neuen Stift zur Werkzeugleiste hinzu.

1. Tippen Sie in der Werkzeugleiste auf das Pluszeichen.
2. Fügen Sie einen Stift hinzu.
3. Halten Sie das neue Stiftsymbol gedrückt, um es zu verschieben.
   - Prüfen Sie nach dem Verschieben eines Werkzeugs die Einstellungen unter „Verhalten“. Passen Sie die Zuordnung an, damit jede Eingabe weiterhin das gewünschte Werkzeug aktiviert.

Bearbeiten Sie anschließend den neuen Stift.

1. Tippen Sie erneut auf den Stift, um seine Eigenschaften zu öffnen.
2. Benennen Sie den Stift um, indem Sie doppelt auf den Werkzeugnamen tippen.
3. Nachdem Sie den Stift in „Textmarker“ umbenannt haben, klicken Sie auf das Symbol und wählen Sie ein passendes Textmarkersymbol aus.

Das Aussehen des Werkzeugs ist jetzt festgelegt. Passen Sie als Nächstes die Eigenschaften an.

1. Stellen Sie eine große Strichbreite ein, zum Beispiel 50.
   Ein Textmarker zeichnet schließlich breite Striche.
2. Stellen Sie die Ausdünnung auf 0.  
   Die Strichbreite eines Textmarkers bleibt konstant.
3. Stellen Sie auch die Glättung auf 0.  
   Bei einem Textmarker ist keine Glättung nötig.
4. Stellen Sie die Strichstabilisierung auf den Höchstwert (1),  
   damit die Striche des Textmarkers möglichst gerade verlaufen.
5. Setzen Sie den [Alphawert der Farbe](../../paints/#solid-color) beispielsweise auf 50.
   So bleiben die Striche unter der Markierung sichtbar.

### Dieses Video zeigt die Schritte aus der Anleitung

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  Ihr Browser unterstützt das Video-Tag nicht.
</video>

**Glückwunsch, Sie haben jetzt einen Textmarker!**

## Konfiguration

|               Objekt |                            Standard                           | Beschreibung                                                                                                                                                |
| -------------------: | :-----------------------------------------------------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------- |
|         Zoomabhängig |                             false                             | Die Strichbreite passt sich der Zoomstufe an.                                                                                               |
|    Pfade kombinieren |                             false                             | Dadurch werden alle berührten Striche zu einem Pfad zusammengeführt.                                                                        |
|        Formerkennung | false (Verzögerung: 0,5 s) | Versucht, beim Zeichnen Formen zu erkennen. Erkennt Butterfly eine Form, ersetzt es die gezeichnete Linie durch diese Form. |
|         Strichbreite |                               5                               | Die Breite des Strichs                                                                                                                                      |
|           Ausdünnung |                      0.4                      | Bestimmt, wie stark sich der Stiftdruck auf die Strichbreite auswirkt.                                                                      |
|             Glättung |                      0.5                      | Dadurch werden die Kanten des Strichs geglättet.                                                                                            |
| Strichstabilisierung |                      0.3                      | Wie stark der Stift der Mausbewegung folgt.                                                                                                 |
|               Strich |             Einfarbig (Schwarz)            | [Linienstil](../../paints/) entlang des Stiftpfads.                                                                                         |
|              Füllung |           Einfarbig (Transparent)          | [Füllung](../../paints/) innerhalb eines geschlossenen Pfads.                                                                               |
