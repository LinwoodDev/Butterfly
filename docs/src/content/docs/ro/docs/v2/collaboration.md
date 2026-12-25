---
title: Colaborare
---

:::caution[🧪 Funcție experimentală]

Această funcție necesită activarea unei opțiuni experimentale. Află mai multe [aici](/community/nightly#experiments).
Tot ce este descris în această secțiune se poate schimba.

:::

## Introducere

Butterfly permite colaborarea începând cu versiunea 2.0 beta. Astfel, mai multe persoane pot edita același fișier în același timp. Este util când vrei să lucrezi la un document împreună cu alte persoane.

## Opțiuni de colaborare

Deschide **Opțiuni de colaborare** din **Setări → Comportamente** sau apasă butonul cu roată dințată când pornești, accesezi sau vizualizezi o sesiune de colaborare. Alege **Salvează ca implicit** pentru a păstra opțiunile în sesiunile viitoare sau **Salvează pentru această sesiune** pentru a le modifica doar pentru conexiunea curentă.

- **Sincronizează bara de instrumente** partajează modificările barei de instrumente. Opțiunea este dezactivată implicit.
- **Sincronizează pagina curentă** urmărește navigarea între pagini. Opțiunea este dezactivată implicit, pentru ca participanții să poată lucra pe pagini diferite. Modificările se aplică în continuare pe pagina unde au fost făcute.
- **Sincronizează zona curentă** urmărește navigarea între zone când este activată opțiunea **Sincronizează pagina curentă**. Opțiunea este dezactivată implicit.
- **Arată cursoarele colaboratorilor** și **Arată previzualizările în timp real** stabilesc ce indicii despre activitatea celorlalți vezi pe pagina curentă. Ambele opțiuni sunt activate implicit. Ascunderea previzualizărilor în timp real poate îmbunătăți performanța pe dispozitivele mai lente.

Pentru sincronizarea barei de instrumente, a paginii sau a zonei, atât expeditorul, cât și destinatarul trebuie să activeze opțiunea corespunzătoare. Setările specifice sesiunii expiră când închizi conexiunea.

## Swamp

Swamp este un protocol care îți permite să partajezi documentul cu alte persoane printr-un server la distanță. Este util când cealaltă persoană se află în altă rețea. Serverul doar intermediază conexiunea și nu poate citi datele, deoarece toate sunt criptate de la un capăt la altul.

### Configurarea Swamp

Creează un server Swamp pe [site-ul Swamp](https://swamp.linwood.dev).
Introdu acum adresa URL a serverului în ecranul de colaborare. Adresa URL ar trebui să arate astfel: `wss://example.com` sau `ws://example.com`. Reține că versiunea web permite doar conexiuni securizate. Asigură-te și că serverul este accesibil de pe internet.

Acum poți porni serverul apăsând `Start`. Prin linkul primit poți partaja documentul cu alte persoane. Acestea trebuie doar să introducă linkul în caseta de conectare și să apese `Connect`. Astfel, se vor conecta la server și vor putea edita documentul.

Butterfly încearcă să se conecteze ca invitat când apeși **Conectează-te** sau deschizi un link de invitație. Dacă serverul cere autentificare, Butterfly deschide o casetă de dialog pentru introducerea tokenului de acces.

Pentru găzduire este posibil să ai nevoie de un token cu permisiunea de a crea camere. Pentru a solicita un token la găzduire și a permite accesul invitaților, configurează o sursă de autentificare și setează `SWAMP_AUTH_REQUIRE_CONNECTION=false` și `SWAMP_AUTH_REQUIRE_CREATE=true`. Consultă [setările de autentificare Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Folosește **Reține tokenul pentru acest server** pentru a păstra tokenul într-un spațiu de stocare securizat după conectarea cu succes. Butterfly reține separat tokenurile pentru găzduire și pentru participare. Pentru a elimina un token memorat, debifează caseta la următoarea conectare cu acel token. Linkurile de invitație nu includ tokenuri de acces.

## WebSocket

Butterfly folosește un server WebSocket găzduit pe calculatorul tău. Serverul trebuie să fie accesibil de pe internet sau din rețeaua locală. Clientul se va conecta la acest server. Serverul sincronizează toate modificările și evenimentele cu toți clienții.

### Configurarea serverului

:::note

Funcția de server nu este disponibilă în versiunea web.

:::

Mai întâi, activează funcția experimentală de colaborare din setări. Apoi deschide documentul pe care vrei să îl partajezi. Apasă butonul de partajare din colțul din stânga sus, în dreapta titlului. Se va deschide o casetă de dialog. Apasă `Start server`.

Implicit, serverul ascultă pe portul `28005` pe toate interfețele. Poți modifica aceste valori în caseta de dialog. Asigură-te că serverul este accesibil clientului.
În rețeaua locală, conexiunea ar trebui să funcționeze fără configurări suplimentare. Pentru a accesa serverul de pe internet, trebuie să configurezi redirecționarea portului pe router. Găsești mai multe informații [aici](https://en.wikipedia.org/wiki/Port_forwarding/).

Dacă nu poți redirecționa portul, poți folosi un serviciu precum [ngrok](https://ngrok.com/). Acesta va crea un tunel către serverul tău local. Este util când vrei să partajezi documentul cu alte persoane.

Pentru ngrok, comanda ar arăta astfel:

```bash
ngrok http 28005
```

### Conectarea la server

Acum trebuie să te conectezi la server. Mergi la pagina principală și apasă butonul plus, ca atunci când creezi un document nou. În meniu vei găsi o opțiune nouă numită `Connect`.

Apasă pe ea pentru a deschide o casetă de dialog. Introdu aici adresa URL pentru conectare.
Dacă sunteți în aceeași rețea, poți folosi adresa IP locală a calculatorului pe care rulează serverul.
Adresa URL ar trebui să arate astfel: `ws://{ip}:28005`. Înlocuiește `{ip}` cu adresa IP a calculatorului. Poți afla adresa IP cu comanda `ipconfig` pe Windows sau `ifconfig` pe Linux. Pe Android, găsești adresa IP în setările Wi-Fi.

Dacă sunteți în rețele diferite, trebuie să folosești adresa IP publică a calculatorului. O poți afla căutând `what is my IP` cu motorul de căutare preferat. Adresa URL ar trebui să arate ca mai sus, dar cu adresa IP publică.

Dacă folosești ngrok, configurarea diferă puțin. Înlocuiește `https` cu `wss` și adaugă portul `:28005` la sfârșit. Adresa URL ar trebui să arate astfel: `wss://{random}:28005`. Înlocuiește partea aleatorie cu valoarea primită de la ngrok.
