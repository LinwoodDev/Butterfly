---
title: Zusammenarbeit
---

:::caution[🧪 Experiment]

Dieses Feature befindet sich hinter einer experimentellen Flag. Mehr erfahren Sie [hier](/community/nightly#experiments).
Alles in diesem Abschnitt kann geändert werden.

:::

## Einführung

Seit der Betaversion 2.0 unterstützt Butterfly Zusammenarbeit. Dies bedeutet, dass Sie die gleiche Datei mit mehreren Personen gleichzeitig bearbeiten können. Dies ist nützlich, wenn Sie an einem Dokument zusammenarbeiten möchten.

## Optionen für die Zusammenarbeit

Öffnen Sie die **Optionen für die Zusammenarbeit** unter **Einstellungen → Verhalten** oder nutzen Sie das Zahnradsymbol, wenn Sie eine gemeinsame Sitzung starten, ihr beitreten oder sie ansehen. Mit **Als Standard speichern** gelten Ihre Einstellungen auch für künftige Sitzungen. Mit **Für diese Sitzung speichern** gelten sie nur für die aktuelle Verbindung.

- **Werkzeugleiste synchronisieren** überträgt Änderungen an der Werkzeugleiste. Die Option ist standardmäßig deaktiviert.
- **Aktuelle Seite synchronisieren** sorgt dafür, dass alle dem Seitenwechsel folgen. Die Option ist standardmäßig deaktiviert, damit die Beteiligten auf verschiedenen Seiten arbeiten können. Änderungen werden weiterhin auf der Seite übernommen, auf der sie vorgenommen wurden.
- **Aktuellen Bereich synchronisieren** überträgt Bereichswechsel, wenn **Aktuelle Seite synchronisieren** aktiviert ist. Die Option ist standardmäßig deaktiviert.
- **Mauszeiger der anderen anzeigen** und **Live-Vorschau anzeigen** legen fest, welche Aktivitäten der anderen Sie auf der aktuellen Seite sehen. Beide Optionen sind standardmäßig aktiviert. Auf langsameren Geräten kann es helfen, die Live-Vorschau auszublenden.

Damit Werkzeugleiste, Seite oder Bereich synchronisiert werden, müssen beide Seiten die jeweilige Option aktiviert haben. Die Einstellungen für eine einzelne Sitzung verfallen, wenn Sie die Verbindung trennen.

## Swamp

Swamp ist ein Protokoll, mit dem Sie Ihr Dokument über einen Remote-Server mit anderen Personen teilen können. Das ist nützlich, wenn sich die andere Person nicht im selben Netzwerk befindet wie Sie. Der Server dient nur als Proxy für die Verbindung und kann die Daten nicht lesen, da alles Ende-zu-Ende verschlüsselt ist.

### Swamp einrichten

Erstellen Sie einen Swamp-Server, indem Sie die [Swamp-Website](https://swamp.linwood.dev) besuchst.
Geben Sie nun in der Ansicht „Zusammenarbeit“ die URL des Servers ein. Die URL sollte so aussehen: `wss://example.com` oder `ws://example.com`. Bitte beachte, dass im Web nur sichere Verbindungen erlaubt sind. Stellen Sie außerdem sicher, dass der Server aus dem Internet erreichbar ist.

Nun können Sie einfach auf `Start` klicken, um den Server zu starten. Mit dem angegebenen Link können Sie das Dokument mit anderen Personen teilen. Sie können den Link einfach in den Verbindungsdialog eingeben und auf `Verbinden` klicken. Dadurch werden sie mit dem Server verbunden und können das Dokument bearbeiten.

Wenn Sie auf **Verbinden** klicken oder einen Einladungslink öffnen, versucht Butterfly, der Sitzung als Gast beizutreten. Verlangt der Server eine Anmeldung, öffnet Butterfly einen Dialog zur Eingabe Ihres Zugriffstokens.

Zum Erstellen einer Sitzung benötigen Sie gegebenenfalls ein Token mit der Berechtigung, Räume anzulegen. Wenn Sie nur für das Erstellen einer Sitzung ein Token verlangen und Gästen den Beitritt erlauben möchten, konfigurieren Sie eine Authentifizierungsquelle und setzen Sie `SWAMP_AUTH_REQUIRE_CONNECTION=false` sowie `SWAMP_AUTH_REQUIRE_CREATE=true`. Weitere Informationen finden Sie in den [Authentifizierungseinstellungen von Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Aktivieren Sie **Token für diesen Server merken**, um das Token nach erfolgreichem Verbindungsaufbau sicher zu speichern. Butterfly speichert die Token zum Erstellen und zum Beitreten getrennt. Um ein gespeichertes Token zu entfernen, deaktivieren Sie das Kontrollkästchen, wenn Sie sich das nächste Mal mit diesem Token verbinden. Einladungslinks enthalten keine Zugriffstoken.

## WebSocket

Butterfly verwendet einen WebSocket-Server, der auf Ihrem Computer gehostet wird. Dieser Server muss aus dem Internet oder Ihrem lokalen Netzwerk erreichbar sein. Der Client verbindet sich mit diesem Server. Der Server synchronisiert alle Änderungen und Ereignisse mit allen Clients.

### Server einrichten

:::note

Diese Serverfunktion ist im Web nicht verfügbar.

:::

Aktiviere zuerst das Zusammenarbeitsexperiment in den Einstellungen. Öffnen Sie danach das Dokument, das Sie teilen möchten. Klicken Sie dann oben links rechts neben dem Titel auf die Teilen-Schaltfläche. Dadurch wird ein Dialog geöffnet. Klicken Sie auf `Server starten`.

Standardmäßig wird der Server auf allen Schnittstellen über Port `28005` gehostet. Sie können dies im Dialog ändern. Sie müssen sicherstellen, dass dieser Server für den Client erreichbar ist.
Im lokalen Netzwerk sollte dies ohne weitere Einrichtung funktionieren. Wenn Sie vom Internet aus auf den Server zugreifen möchten, müssen Sie den Port in Ihrem Router weiterleiten. Weitere Informationen dazu finden Sie [hier](https://de.wikipedia.org/wiki/Portweiterleitung).

Wenn Sie den Port nicht weiterleiten können, können Sie einen Dienst wie [ngrok](https://ngrok.com/) verwenden. Dadurch wird ein Tunnel zu Ihrem lokalen Server erstellt. Das ist nützlich, wenn Sie das Dokument mit anderen Personen teilen möchten.

Für ngrok würde der Befehl so aussehen:

```bash
ngrok http 28005
```

### Mit dem Server verbinden

Verbinden Sie sich nun mit dem Server. Gehen Sie dazu zur Startseite und klicken Sie auf die Plus-Schaltfläche, als würden Sie ein neues Dokument erstellen. Dort sehen Sie einen neuen Menüpunkt namens `Verbinden`.

Klicken Sie darauf, dann wird ein Dialog angezeigt. Geben Sie hier die Verbindungs-URL ein.
Wenn Sie sich im selben Netzwerk befinden, können Sie die lokale IP-Adresse des Computers verwenden, auf dem der Server läuft.
Die URL sollte so aussehen: `ws://{ip}:28005`. Ersetzen Sie `{ip}` durch die IP-Adresse des Computers. Sie finden die IP-Adresse unter Windows mit dem Befehl `ipconfig` oder unter Linux mit `ifconfig`. Unter Android finden Sie die IP-Adresse in den WLAN-Einstellungen.

Wenn Sie sich nicht im selben Netzwerk befinden, müssen Sie die öffentliche IP-Adresse des Computers verwenden. Suchen Sie dazu in Ihrer bevorzugten Suchmaschine nach `what is my IP`. Die URL sollte wie oben aussehen, aber mit der öffentlichen IP-Adresse.

Wenn Sie ngrok verwenden, ist die Einrichtung etwas anders. Ersetzen Sie `https` durch `wss` und fügen Sie am Ende den Port `:28005` hinzu. Die URL sollte so aussehen: `wss://{random}:28005`. Ersetzen Sie den zufälligen Teil durch den Teil, den ngrok Ihnen gibt.
