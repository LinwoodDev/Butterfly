---
title: Tárolás
sidebar_position: 2
---

A Butterflyban többféleképpen tárolhatja jegyzeteit.
Használhatja az eszköz tárhelyét vagy felhőtárhelyet (WebDAV).

## Adatmappa {#data-directory}

Az adatmappa a dokumentumok, sablonok és csomagok tárolására szolgáló könyvtár.
Számítógépen az elérési útja `~/Documents/Linwood/Butterfly`.
Mobileszközön az elérési útja `getExternalFilesDir(null)/Linwood/Butterfly`.
A [Beállítások → Adatok](../settings/#data-and-connections) részben is módosíthatja.

Ebben a könyvtárban találja a `Documents`, a `Templates` és a `Packs` mappát.

A **Beállítások → Adatok → Adatmappa** módosításával az alkalmazás meglévő adatai
átkerülnek az új mappába. Ha az adatmappa megtartása mellett további könyvtárakat szeretne böngészni,
adjon hozzá helyi kapcsolatokat.

## Helyi kapcsolatok {#local}

Natív platformokon nyissa meg a **Beállítások → Kapcsolatok → Kapcsolat hozzáadása → Helyi** menüt.
Adjon meg egy nevet és egy alapkönyvtárat, majd válassza a **Létrehozás** lehetőséget. Adjon hozzá külön kapcsolatot
minden böngészni kívánt tárhelyhez. A fájlnézet **Források** menüjében
válthat az alapértelmezett tárhely és a kapcsolatai között. A Beállításokban
alapértelmezett kapcsolatot is választhat.

Ha az alapkönyvtár `/mnt/data/notes`, akkor a kapcsolat alapértelmezés szerint a jegyzeteket a
`/mnt/data/notes/Documents`, a sablonokat a `/mnt/data/notes/Templates`, a csomagokat pedig
a `/mnt/data/notes/Packs` könyvtárban tárolja. A könyvtárak módosításához nyissa meg a **Speciális** részt:

| Dokumentumok könyvtára                                   | A jegyzetek tárolási helye                           |
| -------------------------------------------------------- | ---------------------------------------------------- |
| Üres                                                     | A dokumentumok le vannak tiltva ennél a kapcsolatnál |
| `Documents` (Alapértelmezett)         | `/mnt/data/notes/Documents`                          |
| `myfolder`                                               | `/mnt/data/notes/myfolder`                           |
| `.`                                                      | Közvetlenül itt: `/mnt/data/notes`   |
| `/mnt/other/notes` (abszolút útvonal) | `/mnt/other/notes`                                   |

Ugyanezek a szabályok érvényesek a Sablonok és a Csomagok könyvtármezőire is. Az üres mező
letiltja ezt a könyvtártípust az adott kapcsolatnál, és nem hoz létre helyettesítő
mappát. Ha közvetlenül az alapmappában szeretné tárolni a fájlokat, adjon meg egy `.` jelet.
Ha az alapkönyvtárat üresen hagyja, minden engedélyezett könyvtárhoz abszolút útvonalat kell megadnia.
A könyvtár kiválasztása hozzáférést biztosít a mappához anélkül, hogy importálná vagy áthelyezné
a benne lévő fájlokat. A meglévő kapcsolatok megtartják a beállított könyvtárszerkezetüket.

A **fájlnézeten belüli** útvonalak a kiválasztott forrás Documents
könyvtárához képest értendők. Például a `/myfolder/note.bfly` útvonal egy olyan kapcsolaton belül, amelynek Documents
könyvtára `/mnt/data/notes`, a lemezen a `/mnt/data/notes/myfolder/note.bfly` útvonalat jelenti.
A fájlnézetben vagy a sablon jegyzetmappájánál ne adja meg az eszközön érvényes teljes útvonalat.
Az eszközön érvényes útvonalakat a kapcsolat könyvtárbeállításainál adja meg.

### Kapcsolatok megnyitása és eltávolítása

A kapcsolaton keresztül megnyitott jegyzet útvonala után `@connection_name` jelenik meg
a forrás azonosítására. Az eszköz fájlkezelőjéből megnyitott `.bfly` vagy `.tbfly`
jegyzet az eszközön érvényes útvonalát használja, és ugyanabba a fájlba menti a változtatásokat. Ehhez nincs szükség
kapcsolatnévre. Más formátumok importálásakor mentéskor új Butterfly-jegyzet jön létre.

A kapcsolat eltávolítása csak a hozzá tartozó beállításokat törli a Butterflyból. Nem
törli vagy helyezi át a csatlakoztatott könyvtárakban lévő jegyzeteket, sablonokat és csomagokat. A böngészésükhöz adja hozzá
újra a kapcsolatot. Ha egy megnyitott dokumentum kapcsolatát eltávolította,
azon keresztül nem tud menteni. Csatlakozzon újra, vagy exportálja a jegyzetet másik mappába.

## Web {#web}

Az alkalmazás adatait a böngésző tárolja. Az adatok a helyi tárhelyre kerülnek.
Az adatok megtekintéséhez nyissa meg a böngésző fejlesztői eszközeit.

## Natív platformok

Az alkalmazás alapértelmezés szerint a dokumentumok mappáján belül a „Linwood/Butterfly” almappába menti az adatokat. Ez a mappa az első mentéskor jön létre. A mappát a beállítások között módosíthatja.

## Távoli tárhely {#remote}

:::note

A webes verzióban ez a funkció nem érhető el.

:::

Az alkalmazás adatait távoli szerveren is tárolhatja. Ez akkor hasznos, ha másokkal is meg szeretné osztani az adatokat, vagy több számítógépet használ. Jelenleg csak a `WebDAV` protokoll támogatott.

Távoli szerver felvételéhez nyissa meg a [Beállítások → Kapcsolatok](../settings/#data-and-connections) részt, és adjon hozzá egy kapcsolatot.
Adja meg a távoli szerver URL-címét, valamint a felhasználónevet és a jelszót. Ezután megadhatja az adatok tárolására szolgáló mappát.

A WebDAV URL-címét a dokumentáció alapján találhatja meg:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (az URL-cím például `https://nextcloud.example.com/remote.php/dav/files/username/`. A `username` és `nextcloud.example.com` helyére írja be a megfelelő értékeket)

### Útmutató a Nextcloudhoz

#### Az URL megkeresése

1. Nyissa meg a `Files` részt
  ![](@assets/img/webDAV/URLstep1.png)
2. Nyomja meg az oldalsáv alján található `Files settings` gombot
  ![](@assets/img/webDAV/URLstep2.png)
3. Görgessen a `WebDAV` részhez, majd másolja ki a teljes URL-címet
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Váltson át a Butterflyra, és illessze be a címet az URL mezőbe
  ![](@assets/img/webDAV/URLstep5.png)

#### A jelszó és a felhasználónév megkeresése

1. A sarokban lévő profilképre kattintva nyissa meg a Nextcloud-fiók adatait
2. Ezután nyomja meg a `Settings` gombot
  ![](@assets/img/webDAV/Name1.png)
3. A Biztonság lapon görgessen a `Devices & sessions` részhez
4. Írjon tetszőleges nevet az alkalmazásnév mezőbe
   - A „Butterfly-kapcsolat” jó választás, mert egyértelmű és könnyen azonosítható.
5. Nyomja meg a `Create new app password` gombot
  ![](@assets/img/webDAV/Name2.png)
6. Hitelesítés után másolja ki az oldalon az alkalmazásjelszóhoz megjelenő felhasználónevet, és illessze be a Butterfly felhasználónév mezőjébe
  ![](@assets/img/webDAV/Name3.png)
7. Végül másolja ki a jelszót, és illessze be a Butterfly jelszómezőjébe
  ![](@assets/img/webDAV/Name4.png)

#### A kapcsolat beállításának befejezése

A fenti lépések után nyomja meg a `Connect` gombot.

Ha mindent jól csinált, a felugró ablak alján új mezők jelennek meg.
![Két új beviteli mező jelenik meg a felugró ablak listájának alján](@assets/img/webDAV/Directory1.jpg)

Írja be a kapcsolat tetszőlegesen választott nevét a `Name` mezőbe.

Ezután a `Directory` mezőben adja meg, hogy a Butterfly a felhőtárhelyen belül hol tárolja az adatokat.

Például:
ha a `ButterflyDocs` értéket írja a `Directory` mezőbe, a Butterfly az összes fájlt a felhőtárhely `ButterflyDocs` mappájában tárolja.

:::note

- A biztonság kedvéért kerülje a különleges jeleket a mappanevekben
- Ha a mappa még nem létezik, a Butterfly létrehozza
:::

A jegyzetek tárolására szolgáló mappa nevének megadása után nyomja meg a `Create` gombot.

Kész is van! A felhővel való szinkronizálásnak most már működnie kell. 🎉

### Offline szinkronizálás {#offline}

Ezzel a funkcióval internetkapcsolat nélkül is szerkesztheti a távoli szervereken tárolt fájljait.
Nyissa meg egy fájl vagy mappa helyi menüjét, és kattintson a `Sync` lehetőségre. Ezzel letölti és helyben menti a fájlt vagy mappát. A teljes gyökérkönyvtár szinkronizálásához kattintson a pipára a létrehozási párbeszédpanelen, vagy válassza ki a távoli kapcsolatot a beállításokban, és kattintson a pipára a kezelési részben.

Néhány korlátozásra figyelni kell:

- Kapcsolat nélkül nem törölhet fájlokat vagy mappákat.
- Kapcsolat nélkül nem adhat hozzá, szerkeszthet vagy törölhet sablonokat.

## Egyéb tárolási módok

A natív alkalmazás könyvtárát a kívánt szolgáltatással is szinkronizálhatja.
A Google Drive-hoz Windowson [hivatalos alkalmazás](https://www.google.com/drive/download/) érhető el, a Play Áruházban pedig nem hivatalos alkalmazások találhatók.
Linuxon használhatja a rendszer saját távolitárhely-kezelését is. Áthelyezheti ide az adatmappát, vagy a Kapcsolat hozzáadása gombbal új külső tárhelyet adhat hozzá.

## Támogatott fájltípusok {#supported-file-types}

A Butterfly SVG-ket, Butterfly-jegyzeteket (.bfly) és nyers Butterfly-jegyzeteket (.tbfly) tud importálni.

A fájlok dokumentumba illesztéséről és a kimeneti fájlok létrehozásáról az [Importálás](../importing/) és az [Exportálás](../exporting/) részben olvashat.

### Butterfly-jegyzet (.bfly)

Ezt a fájlformátumot ajánljuk a jegyzetek mentéséhez.

Ez egy ZIP-archívum, amely főként JSON-fájlokban tárolja a jegyzet adatait.
A benne lévő JSON-fájlok nyers formában nehezen olvashatók.

### Nyers Butterfly-jegyzet (.tbfly)

Ezt a fájlt verziókezelő rendszerekkel, például Gittel való használatra ajánljuk.

Ez a fájl **nem** ZIP-archívum, hanem _JSON_-fájl.
A jegyzet minden adatát egyetlen, jól tagolt és könnyen olvasható JSON-fájlban tárolja. A szokásos Butterfly-jegyzetnél lassabban töltődik be.

### SVG

Ez a fájltípus nem menti a jegyzet adatait!
A Butterfly importáláskor egyetlen képként kezeli ezt a fájlt.

_CSAK_ akkor használja, ha a jegyzetet nem szeretné a Butterflyban módosítani.
