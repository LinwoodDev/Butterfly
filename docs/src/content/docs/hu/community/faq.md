---
title: Gyakori kérdések
---

Íme néhány gyakran ismételt kérdés.

## Web

### Hogyan telepíthetem a webes verziót?

A webes verziót a címsorban lévő telepítés gombra kattintva telepítheti.
Ezután internetkapcsolat nélkül is használhatja az alkalmazást.

### A Butterfly nem töltődik be a Brave böngészőben

Ha a Brave Shields „Block Fingerprinting” beállításánál az „Aggressive” lehetőséget választotta, váltson „Standard” vagy egyszerűen „Block Fingerprinting” módra.
A beállítás módosításához kattintson a címsorban lévő pajzs ikonra.
Próbálja meg frissíteni a böngészőt a legújabb verzióra.

## Mobil

### A rendszer nem ismeri fel az S Pent

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

A jelenlegi működésről és az áthidaló megoldásokról az [Érintőtoll támogatása](/docs/v2/stylus-support/) oldalon olvashat.

A Flutter keretrendszer beviteli megoldását használom.
A probléma itt követhető nyomon: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### A Butterfly lassú

A Butterfly működését minden frissítéssel javítjuk, de néha maga az eszköz okozhatja a problémát.

1. Először kapcsolja ki az eszköz energiatakarékos módját.
2. Ezután állítsa a képernyő frissítési gyakoriságát a legmagasabb elérhető értékre, ha az eszköz támogatja.

Így a Butterfly gyakrabban frissíti a képet, és gyorsabban reagál.

Ha ezek a lépések nem segítenek, jelezze a problémát a Matrixon (ajánlott), a Discordon vagy a GitHubon.

### A Butterfly újraindul a háttérben

Kapcsolja ki a Butterfly akkumulátorhasználatának optimalizálását.  
Az akkumulátor kímélése érdekében az optimalizálás korlátozza az alkalmazások háttérbeli működését.

Több gyártó, köztük a Samsung, általában szigorúan korlátozza a gyakran összeomló vagy az eszközt túlmelegítő alkalmazások energiafogyasztását.

Ha nem tudja, hogyan kapcsolja ki a Butterfly akkumulátorhasználatának optimalizálását, ez a webhely segíthet: [Don’t kill my app!](https://dontkillmyapp.com/)

### iOS-támogatás

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

A Butterfly előzetes verziója iOS-en is elérhető. A letöltéshez kattintson [ide](https://butterfly.linwood.dev/downloads/ios). [Innen](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878) megtudhatja, miért nem érhető el az App Store-ban.

## Asztali

### A rendszer nem érzékeli az érintőtollat

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

A jelenlegi működést, a beállításokat és a hibajegyek hivatkozásait az [Érintőtoll támogatása](/docs/v2/stylus-support/) oldalon találja.

A Flutter keretrendszer beviteli megoldását használom.
A probléma már követhető a következő hibajegyekben:
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Ezek a problémák valamivel régebbiek. A webes verziónak jelenleg megfelelően kell működnie.
