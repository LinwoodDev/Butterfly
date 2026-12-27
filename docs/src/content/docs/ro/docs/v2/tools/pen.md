---
title: Stilou
---

Cu această unealtă poți trasa linii pe pânza infinită!

Trăsăturile sunt liniile pe care le desenezi cu stiloul.

În proprietățile uneltei, alege o culoare uniformă, un gradient, o imagine sau un SVG pentru contur și umplutură. Consultă [Stiluri de colorare](../../paints/) pentru setările fiecărui tip.

Unealta Stilou are multe proprietăți. Poți chiar să o transformi într-un marker!

## Cum folosești ~~stiloul~~ markerul

Dacă vrei, poți folosi stiloul ca marker!

### Urmează pașii sau urmărește videoclipul de mai jos

Mai întâi, adaugă un stilou nou în bara de instrumente

1. Apasă butonul + din bara de instrumente!
2. Adaugă un stilou
3. Ține apăsat pe pictograma noului stilou pentru a-l muta
   - Notă: când muți o unealtă, ajustează setările din fila Comportamente pentru ca
     fiecare comandă de intrare să activeze unealta potrivită

Apoi modifică noul stilou

1. Apasă din nou pe stiloul nou pentru a-i deschide panoul de proprietăți
2. Redenumește stiloul atingând de două ori numele uneltei.
3. După ce ai redenumit stiloul „Marker”, apasă pe pictogramă pentru a o schimba cu
   cea a unui marker

Ai terminat de modificat aspectul uneltei. Acum e timpul să modifici proprietățile!

1. Alege o valoare mare pentru lățimea conturului, de exemplu 50.
   La urma urmei, markerele trasează linii groase
2. Setează subțierea la 0.  
   Lățimea trăsăturii unui marker nu variază.
3. Setează și netezirea la 0.  
   Markerele nu netezesc niciodată trăsăturile.
4. Setează stabilizarea la valoarea maximă (1)  
   pentru ca trăsăturile markerului să fie mai drepte :]
5. Setează [valoarea alfa a culorii](../../paints/#solid-color) la 50 sau la o valoare apropiată.
   astfel, trăsăturile de sub marcaj rămân vizibile.

### Videoclipul prezintă pașii de mai sus

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  Browserul tău nu acceptă eticheta video.
</video>

**Felicitări, acum ai un marker!**

## Configurare

|         Proprietate |                      Implicit                      | Descriere                                                                                                                                          |
| ------------------: | :------------------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------- |
|     Depinde de zoom |                        false                       | Aceasta va schimba lățimea conturului în funcție de nivelul de zoom.                                                               |
|     Unește traseele |                        false                       | Unește într-un singur traseu toate trăsăturile pe care le atinge                                                                                   |
| Detectarea formelor |   false (întârziere de 0,5 s)   | Încearcă să detecteze forme în timp ce desenezi. Dacă detectează o formă, înlocuiește desenul cu forma respectivă. |
|  Lățimea conturului |                          5                         | Lățimea conturului                                                                                                                                 |
|            Subțiere |                 0.4                | Influența presiunii asupra grosimii trăsăturii                                                                                                     |
|            Netezire |                 0.5                | Netezește marginile trăsăturii.                                                                                                    |
|         Stabilizare |                 0.3                | Cât de fidel urmărește stiloul mișcarea mouse-ului.                                                                                |
|           Trăsătură |     Culoare uniformă (negru)    | [Stilul de colorare](../../paints/) folosit de-a lungul traseului stiloului.                                                       |
|           Umplutură | Culoare uniformă (transparentă) | [Stilul de colorare](../../paints/) folosit în interiorul unui traseu închis.                                                      |
