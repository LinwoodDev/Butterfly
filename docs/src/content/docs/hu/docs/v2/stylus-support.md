---
title: Érintőtoll támogatása
---

Ez az oldal összefoglalja, hogyan működik jelenleg az érintőtollas bevitel a Butterflyban.

## Támogatott platformok

- **Android / mobil:** Az érintőtoll jelenleg itt működik a legjobban, és ezt a használati módot támogatjuk elsősorban.
- **Asztali gép (Linux):** Az érintőtollas bevitel lehetőségeit jelenleg a Flutter beviteli támogatása korlátozza.
- **Web:** Gyakran jó alternatíva, ha az asztali alkalmazásban az érintőtoll kiszámíthatatlanul működik.

## Az érintőtoll beállításai

Az érintőtoll beállításait a **Beállítások → Beviteli mód → Érintőtoll** menüben találja:

A többi beviteli és nézetvezérlőről a [Beállítások](../settings/#inputs-and-view) részben olvashat.

- **Csak érintőtoll** (a 2.5-ös verzióban változott): segít megelőzni, hogy az érintőtoll használata közben véletlenül az ujjával is rajzoljon.
- **Csak érintőtoll kapcsoló toll észlelésekor:** érintőtoll észlelésekor elérhetővé válik a Csak érintőtoll gyorskapcsoló. A **Beállítások → Beviteli mód → Érintőtoll** menüben kikapcsolhatja.
- **Nyomás figyelmen kívül hagyása:** pontatlan nyomásadatok esetén hasznos. Ez a beállítás akkor segít, ha a Firefox az első érintéskor hibás nyomásértéket jelez.
- **Bevitel tesztelése:** ellenőrizheti, milyen mutató- és érintőtoll-eseményeket jelez éppen az eszköz.

## Érintőtollas gyorsparancsok és mutatóteszt

A Butterfly támogatja az érintőtollas gyorsparancsokat. A gombok hozzárendelése eszközönként és operációs rendszerenként eltérhet. Ha a gyorsparancsok nem a várt módon működnek, először nyissa meg a **Bevitel tesztelése** részt, és ellenőrizze a gombok értékeit:

A gombokhoz [eszközaktiválókat és dokumentumműveleteket](../shortcuts/#tool-activators) rendelhet.

- Az **elsődleges gomb** általában `10` (`2`) értékkel jelenik meg
- A **másodlagos gomb** általában `100` (`4`) vagy `100000` (`32`) értékkel jelenik meg

Ezek az értékek a mutató gombjait jelző biteknek felelnek meg.

## A keretrendszer ismert korlátai

Egyes érintőtollas problémákat a Flutter beviteli eseménykezelése okoz, a Butterflytól függetlenül.

- Az S Pen követési hibája Androidon: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Érintőtollhiba Linuxon: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Ha Önnél is jelentkezik a probléma, kérjük, a Butterfly hibajegyei között is jelezze a platform, az eszköz típusa és az alkalmazás verziója megadásával.
