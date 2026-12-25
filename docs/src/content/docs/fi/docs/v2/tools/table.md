---
title: Taulukko
---

Lisää piirtoalueelle soluruudukko Taulukko-työkalulla. Lisää työkalu kohdasta **Lisää → Pinnat**, valitse se ja luo taulukko napauttamalla tai napsauttamalla tyhjää kohtaa. Oletustaulukossa on kolme riviä ja kolme saraketta. Taulukon alkukoko määräytyy rivien ja sarakkeiden määrän mukaan, ellet aseta työkalun ominaisuuksissa kiinteää leveyttä tai korkeutta.

## Työkalun asetukset

Avaa Taulukko-työkalun ominaisuudet valitsemalla työkalu uudelleen. Voit määrittää rivien ja sarakkeiden määrän, leveyden ja korkeuden, reunuksen värin, viivan leveyden ja tyylin, täyttövärin sekä sen, riippuuko ulkoasu zoomauksesta. Valitse reunus- ja täyttövärit [värivalitsimella](../../colors/). Asetukset koskevat tällä työkalulla luotavia taulukoita.

## Muokkaa olemassa olevaa taulukkoa

- Valitse solu Taulukko-työkalulla. Valitse solualue vetämällä solujen yli.
- Avaa solun kontekstivalikko, jos haluat lisätä rivin sen ylä- tai alapuolelle, lisätä sarakkeen sen eteen tai jälkeen tai poistaa sen rivin tai sarakkeen. Taulukkoon on jäätävä vähintään yksi rivi ja yksi sarake.
- Avaa kontekstivalikosta **Ominaisuudet**, jos haluat muuttaa valitun solun täyttöä, reunoja, rivin korkeutta tai sarakkeen leveyttä. Rivin korkeuden ja sarakkeen leveyden muutokset vaikuttavat koko kyseiseen riviin tai sarakkeeseen.
- Valitse reunaviiva muokataksesi koko viivaa. Kohdista muokkaus yhteen reunaviivan osaan valitsemalla sama viiva uudelleen. Avaa **Ominaisuudet** muuttaaksesi sen väriä, leveyttä tai viivan tyyliä.
- Muuta vierekkäisten rivien tai sarakkeiden kokoa vetämällä sisäreunaa.

Muokkaa koko taulukkoa valitsemalla taulukkoelementti ja muuttamalla sen ominaisuuksissa rivien ja sarakkeiden määrää, reunusta ja täyttöä. Siirrä taulukkoa tai järjestä se muiden piirtoalueen elementtien kanssa [Valitse-työkalulla](../select/).

Taulukko-työkalu luo visuaalisen ruudukon. Se ei tue taulukkolaskentakaavoja eikä tekstin muokkausta soluissa. Jos tarvitset tekstiä taulukon päälle, lisää [tunnisteet](../label/) erikseen.

## Asetukset

Nämä asetukset koskevat uusia taulukoita. Valitse olemassa oleva taulukko muokataksesi sen ominaisuuksia.

| Ominaisuus           | Oletus                      | Kuvaus                                                                                                                                                             |
| -------------------- | --------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Rivit                | 3                           | Rivien määrä aluksi.                                                                                                                               |
| Sarakkeet            | 3                           | Sarakkeiden määrä aluksi.                                                                                                                          |
| Leveys               | 0                           | Taulukon kiinteä leveys. Arvolla `0` käytetään sarakkeisiin perustuvaa oletusleveyttä.                                             |
| Korkeus              | 0                           | Taulukon kiinteä korkeus. Arvolla `0` käytetään riveihin perustuvaa oletuskorkeutta.                                               |
| Reunus               | Musta, yhtenäinen, leveys 1 | Taulukon reunusten väri, leveys ja viivan tyyli. Kun viiva ei ole yhtenäinen, voit määrittää myös viivan osien ja välien pituudet. |
| Täytä                | Läpinäkyvä                  | Taulukon taustaväri ja alfa-arvo.                                                                                                                  |
| Riippuu zoomauksesta | Pois                        | Muuttaa luotavan taulukon kokoa zoomaustason mukaan.                                                                                               |
