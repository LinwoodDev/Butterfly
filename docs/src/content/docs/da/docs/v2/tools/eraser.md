---
title: Viskelæder
---

Med dette værktøj kan du viske elementer på papiret ud.

## Konfiguration

|            Egenskab |       Standard       | Beskrivelse                                                                                                                                                  |
| ------------------: | :------------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------- |
|            Tilstand |         Streg        | `Streg` fjerner de dele af stregerne, du rører, og bevarer resten. `Bane` fjerner hele den bane eller det element, du rører. |
|         Stregbredde |           5          | Bredden af stregen                                                                                                                                           |
|        Slet figurer | Berør hvor som helst | [Tilstand for sletning af former](#erase-shapes-mode)                                                                                                        |
| Slet alle elementer |         false        | Tillader sletning af alle elementer, f.eks. billeder og stregkoder, undtagen dem under Slet former.          |

### Tilstand for sletning af figurer {#erase-shapes-mode}

Bestemmer, hvilken del af en [form](../shape) eller [polygon](../polygon) du skal røre for at slette den.

|                    Tilstand | Varebeskrivelse                                                                           |
| --------------------------: | :---------------------------------------------------------------------------------------- |
|         Ikke slette figurer | Viskelæderet ignorerer former.                                            |
| Slet ved berøring af kanter | Formen slettes, når viskelæderet rører en kant.                           |
|   Slet ved berøring overalt | Formen slettes, når du bruger viskelæderet et vilkårligt sted inde i den. |
