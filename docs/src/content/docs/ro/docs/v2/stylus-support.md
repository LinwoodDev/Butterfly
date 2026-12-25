---
title: Suport pentru creionul digital
---

Această pagină descrie cum funcționează în prezent creionul digital în Butterfly.

## Platforme acceptate

- **Android / mobil:** Creionul digital funcționează cel mai bine aici și beneficiază în prezent de cel mai bun suport.
- **Desktop (Linux):** Funcționarea creionului digital este limitată în prezent de modul în care Flutter gestionează intrările.
- **Web:** Adesea o alternativă bună când creionul digital are un comportament imprevizibil pe desktop.

## Setări pentru creionul digital

Găsești opțiunile pentru creionul digital în **Setări → Intrare → Creion digital**:

Consultă [Setări](../settings/#inputs-and-view) pentru celelalte comenzi de intrare și vizualizare.

- **Doar creion digital** (modificată în 2.5): ajută la evitarea desenării accidentale cu degetul când folosești creionul digital.
- **Comutator pentru modul Doar creion digital la detectarea creionului:** când aplicația detectează un creion digital, activează un comutator rapid pentru acest mod. Îl poți dezactiva din **Setări → Intrare → Creion digital**.
- **Ignoră presiunea:** utilă când datele despre presiune sunt imprecise. Această setare ajută când Firefox raportează o presiune incorectă la prima atingere.
- **Test de intrare:** îți permite să verifici ce evenimente ale indicatorului sau creionului digital raportează în prezent dispozitivul.

## Scurtături pentru creionul digital și testarea indicatorului

Butterfly acceptă scurtături pentru creionul digital. Asocierile butoanelor pot varia în funcție de dispozitiv și de sistemul de operare. Dacă scurtăturile nu funcționează cum te aștepți, deschide mai întâi **Test de intrare** și verifică valorile butoanelor:

Poți asocia butoanele cu [comenzi de activare a uneltelor și acțiuni asupra documentului](../shortcuts/#tool-activators).

- **Butonul principal** apare de obicei ca `10` (`2`)
- **Butonul secundar** apare de obicei ca `100` (`4`) sau `100000` (`32`)

Aceste valori reprezintă biții corespunzători marcajelor butoanelor indicatorului.

## Limitări cunoscute ale cadrului de dezvoltare

Unele probleme ale creionului digital provin din modul în care Flutter gestionează intrările, independent de Butterfly.

- Problema de urmărire a S Pen pe Android: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problema creionului digital pe Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Dacă întâmpini această problemă, te rugăm să o raportezi și în lista de probleme Butterfly, indicând platforma, modelul dispozitivului și versiunea aplicației.
