---
title: Alue
---

Alue-työkalulla voit luoda, muokata ja poistaa alueita.

Alueiden toiminta esitellään sivulla [Alueet](../../areas).

## Toiminnot

| Hiiri                                          | Kosketus                     | Toiminto                       |
| :--------------------------------------------- | :--------------------------- | :----------------------------- |
| Vedä tyhjästä kohdasta                         | Vedä tyhjästä kohdasta       | Luo uusi alue                  |
| Vedä alueen sisällä                            | Vedä alueen sisällä          | Siirrä aluetta ja sen sisältöä |
| Napsauta aluetta                               | Napauta aluetta              | Näytä koonmuuttokahvat         |
| Vedä kahvasta                                  | Vedä kahvasta                | Muuta alueen kokoa             |
| Pidä hiiren keskipainiketta painettuna ja vedä | Kaksi sormea                 | Siirrä piirtoaluetta           |
| **Ctrl** + veto                                | Paina pitkään ja vedä        | Luo alue toisen alueen sisälle |
| Napsauta hiiren oikeaa painiketta              | Paina pitkään ja nosta sormi | Muokkaa aluetta                |

## Asetukset {#configuration}

|   Ominaisuus |    Oletus   | Kuvaus                                                                                                                                                                                                                                                                                                                                                                                                             |
| -----------: | :---------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|  Pyydä nimeä |    false    | Kysytäänkö nimeä ennen luomista.                                                                                                                                                                                                                                                                                                                                                                   |
|         Väri | Ei asetettu | Valinnainen väri, jolla alue näytetään.                                                                                                                                                                                                                                                                                                                                                            |
| Esiasetukset |  ei mitään  | Koon ja kuvasuhteen esiasetukset alueen kokovalinnoissa.                                                                                                                                                                                                                                                                                                                                           |
|       Leveys |     `0`     | Uusien alueiden kiinteä leveys. Arvolla `0` asetus ohitetaan.                                                                                                                                                                                                                                                                                                                      |
|      Korkeus |     `0`     | Uusien alueiden kiinteä korkeus. Arvolla `0` asetus ohitetaan.                                                                                                                                                                                                                                                                                                                     |
|    Kuvasuhde |     `0`     | Uusien alueiden kiinteä kuvasuhde. Valitse esiasetus valintapalkista tai kirjoita oma arvo syöttökenttään. Kuvasuhde saadaan jakamalla leveys korkeudella. Jos arvo on pienempi kuin `1`, alue on leveyttään korkeampi. Jos arvo on suurempi kuin `1`, alue on korkeuttaan leveämpi. Arvolla `0` asetus ohitetaan. |

Kuvasuhteelle on kolme esiasetusta:

- Neliö (1:1)
- Pystysivu (1/sqrt(2)) – Pystysuuntaisen A4-sivun oletuskuvasuhde.
- Vaakasivu (sqrt(2)) – Vaakasuuntaisen A4-sivun oletuskuvasuhde.
