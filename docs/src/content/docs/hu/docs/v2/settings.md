---
title: Beállítások
---

A **Beállításokat** a kezdőképernyő fogaskerék gombjával vagy egy dokumentum Butterfly menüjéből nyithatja meg. A keresőmezőben név szerint kereshet beállításokat. Számos beállítási oldalon az adott szakasz alapértékeit is visszaállíthatja.

## Általános beállítások és személyre szabás

Az **Általános** rész megjeleníti az aktuális verziót, valamint a kiadási megjegyzésekre, támogatásra, forráskódra és projektinformációkra mutató hivatkozásokat. A **Személyre szabás** részben állíthatja be az alkalmazás témáját, megjelenését, nyelvét, felületének sűrűségét, a kontrasztos módot és ahol elérhető, a natív címsort.

A **Rendszerinformációk másolása** a Butterfly verzióját, az eszköz és az operációs rendszer elérhető adatait, valamint a jelentett RAM-méretet másolja. A **Hiba jelentése** lehetőséggel áttekintheti ezeket az adatokat, és eldöntheti, hogy szerepeljenek-e a GitHub-űrlapon. A **Kapcsolódó naplóbejegyzések** mező a rendszeradatokat, az aktuális hibát és a hívásvermet (ha elérhetők), valamint az elmúlt öt perc legfeljebb három figyelmeztetését vagy hibáját tartalmazza. A hosszú bejegyzések rövidítve jelennek meg. A GitHub megnyitása előtt távolítsa el a személyes adatokat az előnézetből. A hivatkozás elküldi a benne szereplő adatokat a Linwoodnak és a GitHubnak.

## Viselkedés

Válassza ki, hogy a Butterfly automatikusan, késleltetve, látható Mentés gomb mellett vagy kizárólag kézzel mentsen. Ha késleltetett automatikus mentést választ, itt állítsa be a késleltetést is. Azt is beállíthatja, hogy indításkor mi nyíljon meg, és hogy az alkalmazás teljes képernyőn induljon-e.

A Viselkedés rész **Dokumentumállapotok** oldalán szabályozhatja, hogy a Butterfly a szerkesztő mely állapotait jegyezze meg a munkamenetek között. Megjegyezheti az aktuális oldalt, a kamerahelyzetet, a zárolásokat, a kiválasztott eszközt, a navigátort, a rétegeket és a területeket. Ezek a nézet- és szerkesztési beállítások elkülönülnek a dokumentum tartalmától.

Az **Automatikus bélyegképkivágás** határozza meg, hogyan rögzíti a **Bélyegkép frissítése bezáráskor** funkció az utoljára aktív oldalt. Az alapértelmezett **Teljes oldaltartalom** minden látható tartalmat a bélyegképbe illeszt. A képernyőn hagyott nézet rögzítéséhez válassza a **Legutóbbi nézet** lehetőséget. Új dokumentumoknál az automatikus frissítés kezdetben engedélyezett. Bélyegkép kézi készítésekor az adott dokumentumban kikapcsol.

Az **Együttműködési beállítások** határozzák meg az eszköztár, az oldal, a terület, a kurzor és az élő előnézet alapértelmezett működését az új [együttműködési munkamenetekben](../collaboration/#collaboration-options).

A Viselkedés további beállításai a vásznon való navigációt, a kirajzolást és az importált tartalom elhelyezését szabályozzák. Az **Elosztás oldalakra** például az oldalalapú importálást, a **Kép méretaránya** pedig az importált képek méretét befolyásolja.

### Képgyorsítótár mérete

A **Beállítások → Viselkedés → Képgyorsítótár mérete** korlátozza, mennyi memóriát használhat a Butterfly a képek gyorsítótárazására **megnyitott dokumentumonként**. A nagyobb gyorsítótár gördülékenyebbé teheti a sok képet tartalmazó jegyzetek görgetését.

Az alapértelmezett **Automatikus** beállítás az eszköz által jelentett RAM mérete alapján választ korlátot. Ez valamivel kisebb lehet a névleges kapacitásnál.

| A készülék jellemző RAM-mérete | Jelzett RAM                          | Automatikus korlát dokumentumonként |
| ------------------------------ | ------------------------------------ | ----------------------------------: |
| 4 GB vagy kevesebb             | 5 GiB alatt                          |                             128 MiB |
| 6 GB                           | Legalább 5, de kevesebb mint 7 GiB   |                             192 MiB |
| 8 GB                           | Legalább 7, de kevesebb mint 10 GiB  |                             256 MiB |
| 12 GB                          | Legalább 10, de kevesebb mint 14 GiB |                             384 MiB |
| 16 GB vagy több                | 14 GiB vagy több                     |                             512 MiB |

Ha a Butterfly nem tudja megállapítani a RAM méretét, 128 MiB-ot használ.

Saját korlát beállításához húzza a csúszkát, vagy írja be a pontos értéket MiB-ban. A **Kibővített tartomány** az aktuális érték megváltoztatása nélkül teszi elérhetővé a nagyobb értékeket a csúszkán. Az ajánlott korlát visszaállításához válassza az **Automatikus** lehetőséget, majd a **Mentés** gombot.

## Bemenetek és nézet {#inputs-and-view}

A **Bemenetek** részben külön lap tartozik az egérhez, az érintéshez, a billentyűzethez és az érintőtollhoz. Rendeljen hozzá eszközaktiválókat és dokumentumműveleteket, állítsa be a beviteli érzékenységet, és vizsgálja meg a beviteli eseményeket a mutatóteszttel. A vezérlés részleteit a [Gyorsparancsok](../shortcuts/) és az [Érintőtoll támogatása](../stylus-support/) részben találja.

A **Nézet** a szerkesztő elrendezését szabályozza, beleértve a nagyításvezérlőket, a tulajdonságpanelt, az eszköztár helyét és méretét, a navigációs sávot és a navigátor előnézeteit. A Kezdőlap szakaszban a fájlok bélyegképeit és a fájlkiterjesztések megjelenítését állíthatja be. Ezek a beállítások minden dokumentum felületére vonatkoznak. A [Segédeszközök Kamera lapján](../utilities/#camera) az aktuális dokumentum nézetét módosíthatja.

A **Kameravezérlők** lehetséges beállításai: **Mobilon ideiglenes** (alapértelmezett), **Rejtett**, **Ideiglenes** és **Mindig**. Az ideiglenes vezérlők nagyításkor vagy elforgatáskor jelennek meg, és öt másodperc tétlenség után elhalványulnak. A vezérlők használata vagy egy érték szerkesztése közben végig láthatók maradnak. A Mobilon ideiglenes beállítással nagyobb képernyőkön mindig láthatók a vezérlők. Helyüket, elrendezésüket és az elforgatás megjelenítését külön állíthatja be a Nézet részben.

## Adatok és kapcsolatok {#data-and-connections}

Az **Adatok** részben kezelheti a biztonsági mentéseket, az adatmappát, a sablonokat és a csomagokat, exportálhat fájlokat, valamint importálhatja, exportálhatja vagy visszaállíthatja a beállításokat. Az adatmappa módosítása előtt nézze meg a [Tárolás](../storage/#data-directory) részben, hol tárolja a Butterfly a dokumentumokat és az újra felhasználható erőforrásokat.

A **Kapcsolatok** részben a támogatott natív platformok külső tárhelyeit kezelheti. Adjon hozzá kapcsolatot, válassza ki az alapértelmezett kapcsolatot, vagy nyisson meg egyet a kezeléséhez. A WebDAV beállításának lépéseit és az offline szinkronizálás működését a [Távoli tárhely](../storage/#remote) rész ismerteti. A webalkalmazásban nem érhetők el kapcsolatok.

## Kísérletek és naplók

A **Kísérletek** részben választható, még változó funkciók találhatók, például az [Együttműködés](../collaboration/). A **Naplók** rész diagnosztikai adatokat nyújt a problémák feltárásához és a hibák bejelentéséhez.
