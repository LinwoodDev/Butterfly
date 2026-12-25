---
title: Setări
---

Deschide **Setări** cu butonul cu roată dințată de pe ecranul principal sau din meniul Butterfly al unui document. Folosește câmpul de căutare pentru a găsi o setare după nume. Multe pagini de setări oferă și o opțiune de resetare a secțiunii la valorile implicite.

## General și Personalizare

**General** afișează versiunea curentă și linkuri către notele de lansare, asistență, codul sursă și informațiile despre proiect. **Personalizare** controlează tema, designul, limba aplicației, densitatea interfeței, modul de contrast ridicat și bara de titlu nativă, unde este disponibilă.

Folosește **Copiază informațiile de sistem** pentru a copia versiunea Butterfly, detaliile disponibile despre dispozitiv și sistemul de operare și memoria RAM raportată. **Raportează o eroare** îți permite să verifici aceste detalii și să alegi dacă le incluzi în formularul GitHub. Câmpul **Intrări relevante din jurnal** include detalii despre sistem, eroarea curentă și traseul apelurilor, dacă sunt disponibile, precum și până la trei avertismente sau erori din ultimele cinci minute. Intrările lungi sunt scurtate. Elimină informațiile private din previzualizare înainte de a deschide GitHub. Linkul trimite detaliile incluse către Linwood și GitHub.

## Comportamente

Alege dacă Butterfly salvează automat, salvează cu întârziere, păstrează vizibil butonul Salvează sau necesită salvare manuală. Dacă alegi salvarea automată cu întârziere, setează aici și durata întârzierii. Poți alege și ce se deschide la pornire și dacă aplicația pornește pe tot ecranul.

Pagina **Stări ale documentului** din Comportamente stabilește ce informații despre starea editorului reține Butterfly între sesiuni. Poate reține pagina curentă, poziția camerei, blocările, unealta selectată, navigatorul, straturile și zonele. Aceste preferințe de vizualizare și editare sunt separate de conținutul documentului.

**Încadrarea automată a miniaturii** stabilește cum capturează **Actualizează miniatura la închidere** ultima pagină activă. Opțiunea implicită **Întregul conținut al paginii** încadrează în miniatură tot conținutul vizibil. Alege **Ultima zonă vizibilă** pentru a captura vizualizarea rămasă pe ecran. Actualizările automate sunt activate inițial pentru documentele noi. Capturarea manuală a unei miniaturi le dezactivează pentru documentul respectiv.

**Opțiuni de colaborare** stabilește comportamentul implicit al barei de instrumente, paginii, zonei, cursoarelor și previzualizărilor în timp real în noile [sesiuni de colaborare](../collaboration/#collaboration-options).

Alte setări din Comportamente controlează navigarea pe pânză, redarea și modul de plasare a materialelor importate. De exemplu, **Distribuie pe pagini** se aplică importurilor structurate pe pagini, iar **Scara imaginilor** modifică dimensiunea imaginilor importate.

### Dimensiunea memoriei cache pentru imagini

**Setări → Comportamente → Dimensiunea memoriei cache pentru imagini** limitează memoria folosită de Butterfly pentru stocarea temporară a imaginilor **pentru fiecare document deschis**. Un cache mai mare poate face derularea mai fluidă în notele cu multe imagini.

Implicit, opțiunea **Automat** alege o limită pe baza memoriei RAM raportate de dispozitiv. Aceasta poate fi puțin mai mică decât capacitatea declarată de producător.

| Memoria RAM tipică a dispozitivului | Memoria RAM raportată                | Limită automată per document |
| ----------------------------------- | ------------------------------------ | ---------------------------: |
| 4 GB sau mai puțin                  | Sub 5 GiB                            |                      128 MiB |
| 6 GB                                | De la 5 până la mai puțin de 7 GiB   |                      192 MiB |
| 8 GB                                | De la 7 până la mai puțin de 10 GiB  |                      256 MiB |
| 12 GB                               | De la 10 până la mai puțin de 14 GiB |                      384 MiB |
| 16 GB sau mai mult                  | 14 GiB sau mai mult                  |                      512 MiB |

Dacă Butterfly nu poate detecta memoria RAM a dispozitivului, folosește 128 MiB.

Pentru a seta propria limită, trage glisorul sau introdu o valoare exactă în MiB. **Interval extins** îți permite să tragi glisorul la valori mai mari fără a modifica selecția curentă la activare. Alege **Automat** pentru a restabili limita recomandată, apoi selectează **Salvează**.

## Intrări și Vizualizare {#inputs-and-view}

**Intrări** conține pagini separate pentru Mouse, Atingere, Tastatură și Creion digital. Asociază comenzi de activare a uneltelor și acțiuni asupra documentului, reglează sensibilitatea la intrare și folosește testul indicatorului pentru a inspecta evenimentele de intrare. Pentru detalii despre comenzi, consultă [Scurtături](../shortcuts/) și [Compatibilitatea cu creioanele digitale](../stylus-support/).

**Vizualizare** modifică aspectul editorului, inclusiv comenzile de zoom, panoul de proprietăți, poziția și dimensiunea barei de instrumente, bara de navigare și previzualizările din navigator. Secțiunea Acasă controlează miniaturile fișierelor și afișarea extensiilor. Aceste setări se aplică interfeței în toate documentele. [Fila Cameră din Utilitare](../utilities/#camera) schimbă vizualizarea documentului curent.

Pentru **Comenzile camerei** poți alege **Temporar pe mobil** (implicit), **Ascuns**, **Temporar** sau **Întotdeauna**. Comenzile temporare apar când schimbi zoomul sau rotești vizualizarea și dispar treptat după cinci secunde de inactivitate. Rămân vizibile cât timp le folosești sau editezi o valoare. Opțiunea Temporar pe mobil menține comenzile permanent vizibile pe ecranele mai mari. Alege separat poziția, dispunerea comenzilor și afișarea rotației în Vizualizare.

## Date și Conexiuni {#data-and-connections}

**Date** oferă opțiuni pentru copiile de rezervă și directorul de date, gestionarea șabloanelor și pachetelor, exportul fișierelor și importul, exportul sau resetarea setărilor. Înainte de a schimba directorul de date, consultă [Stocare](../storage/#data-directory) pentru a afla unde păstrează Butterfly documentele și resursele reutilizabile.

Din **Conexiuni** gestionezi stocarea externă pe platformele native compatibile. Adaugă o conexiune, alege conexiunea implicită sau deschide o conexiune pentru a o gestiona. Consultă [Stocare la distanță](../storage/#remote) pentru pașii de configurare WebDAV și modul de sincronizare offline. Conexiunile nu sunt disponibile în aplicația web.

## Experimente și Jurnale

**Experimente** conține funcții opționale care se pot schimba, inclusiv [Colaborare](../collaboration/). **Jurnale** oferă informații de diagnosticare când trebuie să investighezi o problemă sau să raportezi o eroare.
