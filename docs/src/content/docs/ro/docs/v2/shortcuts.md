---
title: Scurtături
---

Scurtăturile îți permit să asociezi unei comenzi de intrare o acțiune în editor.

## Configurarea comenzilor rapide {#configure}

Pentru început, mergi la `Settings` → `Inputs` și selectează metoda de introducere pe care vrei să o configurezi, de exemplu
`Mouse`, `Touch`, `Keyboard` sau `Stylus`. Vei vedea lista comenzilor pe care le poți configura
și acțiunile asociate în prezent fiecăreia.

Acțiunile se împart în [comenzi de activare a uneltelor](#tool-activators)
și [acțiuni asupra documentului](#document-actions).

**Notă:** Dacă asociezi o scurtătură unei atingeri duble sau triple, aplicația reține temporar comenzile obișnuite
ale butonului de mouse, ecranului tactil sau creionului digital corespunzător. O singură atingere
scurtă este transmisă după 500 ms de la ridicarea degetului sau eliberarea butonului. Dacă te deplasezi cu peste 18 pixeli
logici față de poziția inițială, comanda este transmisă imediat, așa că
poți desena fără să aștepți expirarea intervalului. Setează ambele scurtături pentru acea
comandă la `None` pentru a elimina întârzierea. Scurtăturile prin menținerea tastelor apăsate sau prin atingerea cu două ori
trei degete nu activează această întârziere.

## Activarea instrumentelor {#tool-activators}

Poți personaliza comenzile schimbând uneltele asociate fiecărui tip de intrare.

**Notă:** Comenzile de activare a uneltelor sunt ignorate când sunt selectate anumite unelte, cum ar fi Selectare,
Etichetă și Zonă.

- `None` – Comanda nu va avea niciun efect.
- `Active Tool` – Folosește unealta selectată în bara de instrumente.
- `Hand Tool` – Comanda va folosi unealta Mână ca [unealtă temporară](../tools#temporary-tools),
  permițându-ți să te deplasezi pe pânză.
- `Presets` – Alege o presetare dintr-un pachet de bază sau al utilizatorului pentru a o folosi ca
  [unealtă temporară](../tools#temporary-tools), independent de bara de instrumente. Etichetele scurtăturilor afișează numele uneltei urmat de numele pachetului. În setări
  se salvează doar calea către pachet și presetare, astfel încât actualizările presetării se aplică și comenzii asociate.
- `Specific Tool on Toolbar` – Comanda va folosi ca
  [unealtă temporară](../tools#temporary-tools) unealta din poziția indicată în bara de instrumente. Pozițiile se
  numără
  de la stânga, așa că dacă indici poziția `1`, va fi selectată
  prima unealtă din stânga. Captura de ecran de mai jos arată cum se numără pozițiile. Pentru
  detalii despre schimbarea ordinii uneltelor,
  consultă [Personalizarea barei de instrumente](../intro/#customizing-the-toolbar).

![toolbar numerotat](toolbar_numbered.png)

## Acțiuni pentru document {#document-actions}

- `None` – Fără efect
- `Long press` – Deschide [meniul contextual](../context_menu)
- `Search` – Caută pagini și unelte în document
- `Undo` – Activează [unealta Anulează](../tools/undo)
- `Redo` – Activează [unealta Refă](../tools/redo)
- `Background` – Deschide [caseta de dialog Fundal](../background)
- `Save` – Salvează starea documentului
- `Change path` – Schimbă locația documentului în raport cu dosarul `Documents`
  din [directorul de date](../storage/#data-directory).
- `Zoom in` – Mărește pânza în poziția curentă. Consultă [Camera](../utilities/#camera).
- `Zoom out` – Micșorează pânza în poziția curentă. Consultă [Camera](../utilities/#camera).
- `Rotate left` – Rotește pânza în sens invers acelor de ceasornic. Consultă [Camera](../utilities/#camera).
- `Rotate right` – Rotește pânza în sensul acelor de ceasornic. Consultă [Camera](../utilities/#camera).
- `Full screen` – Comută [modul ecran complet](../tools/full_screen)
- `Hide UI` – Ascunde totul, în afară de pânză. Pentru a ieși din această vizualizare, apasă butonul `Exit` din
  dreapta jos.
- `Next page` – Trece la [pagina](../pages) următoare
- `Previous page` – Trece la [pagina](../pages) precedentă
- `Select all` – Selectează toate elementele de pe pânză
- `Paste` – Lipește conținutul din clipboard
- `Tool 1-10` – Activează unealta din poziția indicată în bara de instrumente

Poți schimba pasul de rotație și cel de zoom ale pânzei din `Settings` → `Behaviours`.

---

## Mouse

### Setările mouse-ului

|                          Proprietate | Implicit | Descriere                                                                                      |
| -----------------------------------: | :------: | :--------------------------------------------------------------------------------------------- |
| Ascunde cursorul în timpul desenării |   true   | Ascunde cursorul mouse-ului în timp ce desenezi pentru a nu acoperi trăsătura. |

### Comenzi rapide pentru mouse

**Activarea instrumentelor**:

- `Left` – Când ții apăsat butonul din stânga al mouse-ului. Implicit, `Active Tool`
- `Middle` – Când ții apăsată rotița mouse-ului. Implicit, `Hand Tool`
- `Right` – Când ții apăsat butonul din dreapta al mouse-ului. Implicit, `Toolbar Position 2`
- `Back` – Când apeși al patrulea buton, aflat pe lateral la unele modele de mouse.
- `Forward` – Când apeși al cincilea buton, aflat pe lateral la unele modele de mouse.

**Acțiuni pentru document**:

_Implicit, toate acțiunile asupra documentului efectuate cu mouse-ul sunt setate la `None`._

- `2× Stânga`: Faceți clic de două ori pe butonul stâng al mouse-ului
- `3× Stânga`: Faceți clic de trei ori pe butonul stâng al mouse-ului
- `2× Mijloc`: Faceți clic de două ori pe rotița mouse-ului
- `3× Mijloc`: Faceți clic de trei ori pe rotița mouse-ului
- `2× Dreapta`: Faceți clic de două ori pe butonul drept al mouse-ului
- `3× Dreapta`: Faceți clic de trei ori pe butonul drept al mouse-ului
- `2× Înapoi`: Faceți clic de două ori pe al patrulea buton lateral, dacă mouse-ul îl are
- `3× Înapoi`: Faceți clic de trei ori pe al patrulea buton lateral, dacă mouse-ul îl are
- `2× Înainte`: Faceți clic de două ori pe al cincilea buton lateral, dacă mouse-ul îl are
- `3× Înainte`: Faceți clic de trei ori pe al cincilea buton lateral, dacă mouse-ul îl are

## Atingere

### Setări tactile

|            Proprietate | Implicit | Descriere                                                                                                                                  |
| ---------------------: | :------: | :----------------------------------------------------------------------------------------------------------------------------------------- |
| Gesturi de introducere |   true   | Îți permite să deplasezi pânza și să schimbi zoomul prin gesturi tactile, chiar și când este selectată o unealtă de desen. |
|           Mută la gest |   true   | Lasă gesturi multi-touch să mute pânza în loc să interacționeze cu conținutul notei.                                       |

### Comenzi rapide tactile

**Activarea instrumentelor**:

- `Touch` – Când atingi ecranul. Implicit, `Active Tool`

**Acțiuni pentru document**:

_Implicit, toate acțiunile tactile asupra documentului sunt setate la `None`._

- `Acțiune la apăsare dublă`: Atingeți de două ori
- `Acțiune apăsare triplă`: Atingeți de trei ori
- `Atingere în două degete`: Atingeți simultan cu două degete
- `Atingere cu trei degete`: Atingeți simultan cu trei degete

## Tastatură {#keyboard}

În **Setări → Intrări → Tastatură**, folosește **Scurtături prin apăsare prelungită** pentru activarea uneltelor,
**General** și **Proiect** pentru acțiuni asupra documentului și **Etichetă** pentru
[formatarea etichetelor](#editing-a-label).

Selectează o acțiune și apasă noua combinație de taste. Dacă o altă acțiune o
folosește deja, schimbă mai întâi asocierea respectivă. Folosește butonul de resetare pentru a restabili valoarea implicită.
Dacă după o actualizare o nouă scurtătură implicită intră în conflict cu una personalizată salvată,
scurtătura personalizată continuă să funcționeze. Setările tastaturii afișează ambele acțiuni aflate în conflict.

### Comenzi rapide prin apăsare lungă

_Nu există o configurație implicită. Poți asocia orice taste
cu **comenzile de activare a uneltelor**._

### Generalități

- `Ctrl` + `N`: Fișier nou
- `Ctrl` + `Shift` + `N`: Fișier nou din șablon
- `Ctrl` + `Shift` + `S`: Exportă
- `Ctrl` + `Shift` + `E`: Exportă ca text
- `Ctrl` + `Alt` + `Shift` + `E`: Exportă ca imagine
- `Ctrl` + `Shift` + `P`: Exportă ca PDF
- `Ctrl` + `Alt` + `E`: Exportă ca SVG
- `Ctrl` + `Alt` + `P`: Deschideți pachetele
- `Ctrl` + `Alt` + `S`: Deschideți setările
- `Escape` – Ieșire

### Proiect

- `Ctrl` + `K`: Deschideți căutarea
- `Ctrl` + `Z`: Anulează
- `Ctrl` + `Y`: Refă
- `Ctrl` + `Shift` + `B`: Deschideți dialogul pentru fundal
- `Ctrl` + `S`: Salvează
- `Alt` + `S`: Schimbă calea
- `Ctrl` + `+`: Mărire
- `Ctrl` + `-`: Micșorare
- `Ctrl` + `Shift` + `Left`: Rotire la stânga
- `Ctrl` + `Shift` + `Right`: Rotire la dreapta
- Ține apăsate `Shift` + `Space` și trage cu mouse-ul sau cu creionul digital pentru a roti pânza în jurul centrului ei (configurabil din Setări → Intrări → Tastatură → Proiect)
- `F11`: Ecran complet
- `F12`: Ascunde UI
- `Arrow Right`: Următorul diapozitiv
- `Arrow Left`: Diapozitivul anterior
- `Page Down`: Pagina următoare
- `Page Up`: Pagina precedentă
- `Ctrl` + `Space`: Întrerupeți prezentarea
- `Ctrl` + `A`: Selectează tot
- `Ctrl` + `V`: Lipește
- `Ctrl` + (`1` - `0`): Comută la unealtă

### Editarea unei etichete

Aceste scurtături funcționează în timpul editării unei etichete. Pe macOS și iOS poți
folosi și `Command` în loc de `Ctrl` pentru scurtăturile implicite ale etichetelor.

| Comandă rapidă         | Text formatat       | Markdown     |
| ---------------------- | ------------------- | ------------ |
| `Ctrl` + `B`           | Aldin               | Aldin        |
| `Ctrl` + `I`           | Cursiv              | Cursiv       |
| `Ctrl` + `U`           | Subliniere          | —            |
| `Ctrl` + `Shift` + `X` | Tăiat               | Tăiat        |
| `Ctrl` + accent grav   | —                   | Cod în linie |
| `Ctrl` + `L`           | Aliniere la stânga  | —            |
| `Ctrl` + `E`           | Centru              | —            |
| `Ctrl` + `R`           | Aliniere la dreapta | —            |
| `Ctrl` + `J`           | Aliniere            | —            |

Selectează textul pentru a-l formata sau folosește o scurtătură înainte de a scrie. În Markdown,
scurtătura încadrează selecția între marcaje sau plasează cursorul între ele.

## Creion digital

### Setările stiloului digital

|                             Proprietate |                  Valori                 | Descriere                                                                                                                                               |
| --------------------------------------: | :-------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------ |
|                     Doar creion digital | Automat, Mereu activ, Întotdeauna oprit | Permițând desenarea doar cu creionul digital, eviți urmele accidentale lăsate de mână sau de mouse.                                     |
| Arată comutatorul „Doar creion digital” |               true, false               | Afișează în editor un comutator rapid pentru modul „Doar creion digital” după ce Butterfly detectează un creion digital.                |
|                        Ignoră presiunea |      Niciodată, Primul, Întotdeauna     | Stabilește dacă presiunea creionului digital modifică trăsătura și permite evitarea erorilor de măsurare a presiunii la unele creioane. |

### Comenzi rapide pentru stiloul digital

Implicit, creionul digital este configurat să folosească
următoarele **comenzi de activare a uneltelor**:

- `Stylus` – Când folosești creionul digital în mod obișnuit. Implicit, `Active Tool`
- `Inverted Stylus` – Când folosești creionul digital întors. Implicit se folosește presetarea de bază a radierei de trasee (asocierile deja salvate se păstrează)
- `First` – Când ții apăsat butonul principal, dacă este acceptat. Implicit, `Toolbar Position 3` (adesea
  radiera de trasee)
- `Second` – Când ții apăsat al doilea buton, dacă este acceptat. Implicit, `Toolbar Position 2`

_Implicit, toate **acțiunile asupra documentului** efectuate cu creionul digital sunt setate la `None`._

- `2× Creion digital`: Atingeți de două ori cu creionul digital
- `3× Creion digital`: Atingeți de trei ori cu creionul digital
- `2× Creion digital inversat`: Atingeți de două ori cu creionul digital întors
- `3× Creion digital inversat`: Atingeți de trei ori cu creionul digital întors
- `2× Primul`: Atingeți de două ori cu creionul digital ținând apăsat primul buton
- `3× Primul`: Atingeți de trei ori cu creionul digital ținând apăsat primul buton
- `2× Al doilea`: Atingeți de două ori cu creionul digital ținând apăsat al doilea buton
- `3× Al doilea`: Atingeți de trei ori cu creionul digital ținând apăsat al doilea buton
