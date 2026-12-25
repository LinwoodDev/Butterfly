---
title: Importálás a Microsoft OneNote-ból
---

:::note
Ez a funkció csak a Butterfly 2.6.0-beta.1 és újabb verzióiban érhető el.
:::

A Butterfly képes a Microsoft OneNote szakaszait és csomagolt jegyzetfüzeteit
Butterfly-dokumentumokká alakítani.

## Támogatott fájltípusok

A Butterfly a következő OneNote-formátumokat támogatja:

- `.one` — egyetlen OneNote-szakasz
- `.onepkg` — több szakaszt és
  szakaszcsoportot tartalmazó csomagolt OneNote-jegyzetfüzet

Teljes jegyzetfüzet átviteléhez általában a `.onepkg` a legkényelmesebb
formátum. Ha csak egyetlen szakaszt szeretne átvinni, használja a `.one` formátumot.

A Butterfly jelenleg nem importál közvetlenül önálló `.onetoc2` fájlokat vagy a
webes OneNote-ból letöltött ZIP-fájlt.

:::note
Őrizze meg az eredeti OneNote-fájlokat, amíg át nem nézte az importált dokumentumot.
Az importálás átalakítással jár, és a OneNote egyes funkciói nem adhatók vissza
pontosan a Butterflyban.
:::

## Exportálás az asztali OneNote alkalmazásból

Az alábbi utasítások a Windows rendszerű asztali OneNote alkalmazásra vonatkoznak,
amely a Microsoft 365 és a Microsoft
Office újabb asztali verzióinak része.

Exportálás előtt várja meg, amíg a OneNote befejezi a jegyzetfüzet szinkronizálását. Ez
különösen fontos a OneDrive-on vagy a SharePointon tárolt jegyzetfüzeteknél.

### Teljes jegyzetfüzet exportálása

1. Nyissa meg a jegyzetfüzetet az asztali OneNote alkalmazásban.
2. Válassza a bal felső sarokban a **Fájl** menüt.
3. Válassza ezt: **Exportálás**.
4. Az **Aktuális elem exportálása** részben válassza a **Jegyzetfüzet** lehetőséget.
5. A **Formátum kiválasztása** részben válassza a **OneNote-csomag (`*.onepkg`)** lehetőséget.
6. Válassza ezt: **Exportálás**.
7. Válasszon egy helyi mappát, és adjon nevet az exportált fájlnak.
8. Válassza ezt: **Mentés**.

Az így létrejött `.onepkg` fájlt már importálhatja a Butterflyba.

A csomag tartalmazza a jegyzetfüzet szakaszait és szakaszcsoportjait. A Butterfly
ezt a szerkezetet használja az importált oldalak elnevezéséhez és rendszerezéséhez.

:::note
Az elérhető formátumok a OneNote verziójától függően eltérhetnek. Ha a **OneNote-csomag
(`*.onepkg`)** nem jelenik meg, exportálja a szakaszokat külön `.one`
fájlokként az alábbiak szerint.
:::

### Egyetlen szakasz exportálása

1. Nyissa meg a jegyzetfüzetet az asztali OneNote alkalmazásban.

2. Válassza ki az exportálni kívánt szakaszt.

3. Válassza ezt: **Fájl**.

4. Válassza ezt: **Exportálás**.

5. Az **Aktuális elem exportálása** részben válassza a **Szakasz** lehetőséget.

6. A **Formátum kiválasztása** részben válassza a **OneNote-szakasz (`*.one`)** lehetőséget.

   A OneNote verziójától függően a lehetőség neve
   **OneNote 2010–2016-szakasz (`*.one`)** is lehet.

7. Válassza ezt: **Exportálás**.

8. Válasszon egy helyi mappát, és adjon nevet a szakasznak.

9. Válassza ezt: **Mentés**.

Ismételje meg ezeket a lépéseket minden olyan szakasznál, amelyet át szeretne vinni a Butterflyba.

A szakaszok egyenkénti exportálása nem őrzi meg egyetlen fájlban a jegyzetfüzet
teljes hierarchiáját. Minden `.one` fájlt külön kell importálni.

### OneNote-importáláshoz ne PDF-ként exportáljon

A OneNote exportálási képernyőjén PDF és XPS formátumot is választhat. Ezek a
formátumok az oldalak kirajzolt másolatát tartalmazzák, az eredeti
OneNote-szerkezet nélkül.

Ha szerkeszthető tartalmakat, például szöveget, kézírást, képeket, táblázatokat és mellékleteket
szeretne átalakítani a Butterflyban, válassza a `.one` vagy a `.onepkg` formátumot.

Csak akkor használjon PDF-importálást, ha elegendő a OneNote-oldalak
nem szerkeszthető vizuális másolata.

## Másik lehetőség – Jegyzetfüzet letöltése a webes OneNote-ból

A Microsoft a webes OneNote-ból is lehetővé teszi a jegyzetfüzetek letöltését.

Ez a módszer jelenleg csak személyes OneDrive-fiókban
tárolt jegyzetfüzetekhez használható. Munkahelyi vagy iskolai
OneDrive-fiókban, illetve SharePointon tárolt jegyzetfüzetekhez nem érhető el.

1. Nyissa meg a webes OneNote-ot egy böngészőben.
2. Keresse meg a jegyzetfüzetet a jegyzetfüzetek listájában.
3. Kattintson a jobb gombbal a jegyzetfüzetre.
4. Válassza a **Jegyzetfüzet exportálása** lehetőséget.
5. Erősítse meg az exportálást.
6. Várja meg a jegyzetfüzet letöltését.
7. Bontsa ki a letöltött ZIP-archívumot.

A kibontott jegyzetfüzet általában különálló `.one` szakaszfájlokat és
egy `.onetoc2` tartalomjegyzékfájlt tartalmaz.

A Butterfly jelenleg nem tudja közvetlenül importálni a letöltött ZIP-archívumot vagy az
`.onetoc2` fájlt. A benne lévő `.one` szakaszfájlokat egyenként
importálja.

Ha teljes jegyzetfüzetet importálna, és a hierarchia minél nagyobb részét megőrizné, lehetőség szerint
a Windows rendszerű asztali alkalmazásból exportáljon `.onepkg`
formátumban.

## A fájl importálása a Butterflyba

1. Nyissa meg a Butterfly alkalmazást.
2. Nyisson meg egy meglévő Butterfly-dokumentumot, vagy hozzon létre egy újat.
3. Nyissa meg a **Hozzáadás** párbeszédpanelt.
4. Válassza ezt: **OneNote**.
5. Válassza ki az exportált `.one` vagy `.onepkg` fájlt.
6. Várja meg, amíg a Butterfly beolvassa és átalakítja a fájlt.
7. Kövesse a beágyazott XPS-nyomatokkal kapcsolatos párbeszédpanelek utasításait.
8. Ellenőrizze az importált oldalakat.

Egy `.one` fájlból egy szakasz importálható. Egy `.onepkg` fájl több
szakaszt és szakaszcsoportot tartalmazhat.

A Butterfly minden támogatott OneNote-oldalhoz létrehoz egy oldalt, és igyekszik
megőrizni a támogatott tartalmakat, köztük a következőket:

- Szöveg és alapvető szövegformázás
- Kézírás és tollvonások
- Képek
- Táblázatok
- Csatolt fájlok
- Nyomtatott dokumentumoldalak, ha az XPS-adataik PDF-fé alakíthatók

Az importált Butterfly-oldalak elérési útja a szakaszok és szakaszcsoportok nevét
is tartalmazza.

## Az importálás korlátai

A OneNote és a Butterfly eltérő dokumentummodelleket használ. Az importáló ezért
nem garantálhat minden oldalról képpontra pontos vagy teljesen szerkeszthető másolatot.

Importálás után különösen az alábbiakat ellenőrizze:

- A szöveg helyzete és tördelése
- Az aktuális eszközre nem telepített betűtípusok
- Összetett formázás
- Táblázatok és egymásba ágyazott tartalmak
- Egyenletek és ritkán használt OneNote-objektumok
- Beágyazott fájlok
- Oldalhátterek
- Nyomtatott dokumentumok
- OneNote-oldalak közötti belső hivatkozások
- Jelszóval védett vagy titkosított szakaszok

A nem támogatott vagy ismeretlen OneNote-objektumok kimaradhatnak. Az elemző figyelmeztetései is
mentésre kerülhetnek az importált dokumentummal vagy oldallal együtt.

A nagyméretű jegyzetfüzetek importálása eltarthat egy ideig. A sok
képet, mellékletet vagy nyomtatott dokumentumot tartalmazó jegyzetfüzetek több memóriát és
lemezterületet is igényelnek.

## Nyomtatott dokumentumok és XPS-fájlok

A OneNote a beszúrt fájlok nyomatait XPS-fájlokként tárolhatja. A Butterfly
ezeket a nyomatokat PDF-elemekként jeleníti meg, ezért előbb PDF-fé kell alakítani
az XPS-adatokat.

### Automatikus átalakítás

Natív asztali platformokon a Butterfly először a következő parancsot próbálja
futtatni:

```text
xpstopdf
```

Az automatikus átalakítás csak akkor működik, ha az `xpstopdf` telepítve van, és elérhető
a rendszer `PATH` változóján keresztül.

Ha a parancs hiányzik vagy az átalakítás sikertelen, a Butterfly megnyitja a kézi
átalakítás felületét.

A Butterfly webes verziójában nem érhető el az automatikus XPS-átalakítás.

### Kézi átalakítás

Ha a Butterfly egy XPS-nyomat kézi átalakítását kéri:

1. Válassza a **Kézi átalakítás** lehetőséget.
2. Válassza az **XPS exportálása** lehetőséget.
3. Mentse az exportált `.xps` fájlt könnyen megtalálható helyre.
4. Külső alkalmazással alakítsa át az XPS-fájlt PDF-fé.
5. Térjen vissza a Butterflyba.
6. Válassza az **Átalakított PDF kiválasztása** lehetőséget.
7. Válassza ki a megfelelő PDF-fájlt.

Az importálás folytatása előtt a Butterfly ellenőrzi, hogy a kiválasztott fájl
érvényes PDF-nek tűnik-e.

Ha megszakítja a fájlválasztást, visszatér az átalakítási párbeszédpanelhez, és a teljes
OneNote-importálás nem szakad meg.

Az alábbi lehetőségek közül is választhat:

- **Fájl kihagyása** — csak az aktuális nyomat kihagyása
- **Összes XPS-fájl kihagyása** — az összes hátralévő XPS-nyomat kihagyása, a jegyzetfüzet
  többi részének importálásával
- **XPS ismételt exportálása** — az aktuális XPS-fájl újabb példányának mentése

XPS-nyomat kihagyásakor a OneNote-oldal megmarad, és a jegyzetfüzet többi részének
importálása folytatódik. Csak az érintett nyomtatott dokumentum marad ki.

:::caution[MuPDF és OneNote XPS-fájlok]
A MuPDF nem tudja megfelelően kezelni a OneNote által létrehozott vagy beágyazott XPS-fájlokat.

Ne használjon MuPDF-alapú eszközöket, például a `mutool` programot ezeknek a fájloknak az átalakításához.
Válasszon másik XPS–PDF-átalakítót.
:::

Ha több OneNote-nyomatoldal is ugyanarra az XPS-dokumentumra hivatkozik, a Butterfly
újra felhasználja az átalakított PDF-et, így az átalakítást csak egyszer kell elvégeznie.

## Hibaelhárítás

### Hiányzik a OneNote lehetőség a Butterflyból

Győződjön meg róla, hogy a Butterfly olyan verzióját használja, amely
támogatja a OneNote-importálást. Az importáló `.one` és `.onepkg` kiterjesztésű fájlokat fogad el.

### A OneNote nem kínál `.onepkg` formátumot

Az elérhető exportformátumok a OneNote kiadásától és a fiók
beállításaitól függenek.

Ilyenkor minden szakaszt külön `.one` fájlként exportáljon. Személyes OneDrive-jegyzetfüzetek esetén
a webes OneNote-ból is letöltheti a jegyzetfüzetet, majd kibonthatja az
archívumot, és külön-külön importálhatja a `.one` fájlokat.

### A Butterfly az `xpstopdf` programot kéri

A jegyzetfüzet legalább egy XPS-ként tárolt nyomtatott dokumentumot tartalmaz.

Telepítse az `xpstopdf` programot, és ellenőrizze, hogy elérhető-e a `PATH` változón keresztül, vagy válassza a
kézi átalakítást.

### Az alkalmazás elutasítja az átalakított PDF-et

Ellenőrizze, hogy valóban az átalakított PDF-et választotta-e ki, nem az eredeti XPS-fájlt
vagy egy átnevezett fájlt.

A kiterjesztés átírása `.xps` értékről `.pdf` értékre nem alakítja át a dokumentumot.

### Importálás után hiányzik egy nyomat

Lehet, hogy az XPS átalakítása sikertelen volt, vagy a fájl kimaradt. Importálja
újra a jegyzetfüzetet, és adja meg az átalakított PDF-et, amikor a Butterfly megjeleníti az
átalakítási párbeszédpanelt.

### Egyes tartalmak hiányoznak vagy más a formázásuk

Előfordulhat, hogy a OneNote-elemző vagy a Butterfly
dokumentummodellje még nem támogatja az adott objektumot. Őrizze meg az eredeti OneNote-jegyzetfüzetet, és hasonlítsa össze az
importálás eredményével.

## Köszönetnyilvánítás

A Butterfly OneNote-importálója az
[onenote.rs](https://github.com/msiemens/onenote.rs) nyílt forráskódú, Rustban írt Microsoft
OneNote-fájlelemzőre épülő Dart- és Flutter-illesztéseket használ.

Külön köszönet Matthias Siemensnek és az `onenote.rs` összes közreműködőjének a
OneNote-fájlformátumok feltárásáért és megvalósításáért.
A projektjük nélkül nem lenne lehetséges a OneNote-fájlok natív importálása a
Butterflyban.

Az `onenote.rs` független, nyílt forráskódú projekt, amely nem áll kapcsolatban
a Microsofttal, és nem élvezi annak támogatását.
