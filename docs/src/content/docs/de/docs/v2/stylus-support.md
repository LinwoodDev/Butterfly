---
title: Unterstützung für Eingabestifte
---

Hier erfahren Sie, wie Butterfly derzeit Eingaben mit dem Stift verarbeitet.

## Unterstützte Plattformen

- **Android und Mobilgeräte** bieten derzeit die umfassendste Unterstützung für Eingabestifte.
- **Desktop (Linux)** – Die Stifteingabe ist derzeit durch die Eingabeverarbeitung von Flutter eingeschränkt.
- **Web** – Die Webversion ist häufig eine gute Ausweichmöglichkeit, wenn die Stifteingabe in der Desktop-App unzuverlässig ist.

## Einstellungen für Eingabestifte

Die Optionen für Eingabestifte finden Sie unter **Einstellungen → Eingaben → Eingabestift**.

Weitere Optionen für Eingaben und Ansicht finden Sie unter [Einstellungen](../settings/#inputs-and-view).

- **Nur Stifteingabe** (in Version 2.5 geändert) verhindert, dass Sie beim Zeichnen mit dem Stift versehentlich auch mit dem Finger zeichnen.
- **Schalter für „Nur Stifteingabe“ anzeigen** – Sobald Butterfly einen Eingabestift erkennt, erscheint ein Schalter für den schnellen Wechsel. Unter **Einstellungen → Eingaben → Eingabestift** können Sie ihn deaktivieren.
- **Stiftdruck ignorieren** hilft bei unzuverlässigen Druckwerten. Die Einstellung hilft beispielsweise, wenn Firefox bei der ersten Berührung einen falschen Druckwert meldet.
- Mit dem **Zeigertest** prüfen Sie, welche Zeiger- und Stiftereignisse Ihr Gerät aktuell meldet.

## Kurzbefehle für Eingabestifte und Zeigertest

Butterfly unterstützt Kurzbefehle für Eingabestifte. Die Tastenbelegung kann je nach Gerät und Betriebssystem variieren. Wenn Kurzbefehle nicht wie erwartet funktionieren, öffnen Sie zunächst den **Zeigertest** und prüfen Sie die gemeldeten Tastenwerte.

Sie können die Tasten so belegen, dass sie [Werkzeuge aktivieren oder Dokumentaktionen auslösen](../shortcuts/#tool-activators).

- Die **primäre Taste** erscheint meist als `10` (`2`).
- Die **sekundäre Taste** erscheint meist als `100` (`4`) oder `100000` (`32`).

Diese Werte geben an, welche Bits für die einzelnen Tasten des Zeigegeräts gesetzt sind.

## Bekannte Einschränkungen von Flutter

Einige Probleme mit Eingabestiften gehen auf die Eingabeverarbeitung von Flutter zurück.

- Problem mit der Erfassung des S Pen unter Android – [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problem mit Eingabestiften unter Linux – [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Falls Sie betroffen sind, melden Sie das Problem bitte auch im Issue-Tracker von Butterfly und geben Sie Plattform, Gerätemodell und App-Version an.
