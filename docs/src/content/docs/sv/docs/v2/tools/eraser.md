---
title: Suddgummi
---

Med det här verktyget kan du sudda bort element på papperet.

## Konfiguration

|            Egenskap |       Standard       | Beskrivning                                                                                                                                             |
| ------------------: | :------------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------ |
|                Läge |        Streck        | `Streck` tar bort berörda delar av strecken och behåller resten. `Bana` tar bort hela banan eller elementet du rör vid. |
|         Streckbredd |           5          | Streckets bredd                                                                                                                                         |
|       Radera former | Vidrör var som helst | [Läge för att radera former](#erase-shapes-mode)                                                                                                        |
| Radera alla element |         false        | Låter dig radera alla element (till exempel bilder och streckkoder) utom dem som beskrivs under Radera former.       |

### Läge för att radera former {#erase-shapes-mode}

Anger vilken del av en [form](../shape) eller [polygon](../polygon) du måste röra vid för att
radera den.

|                              Läge | Beskrivning                                                                    |
| --------------------------------: | :----------------------------------------------------------------------------- |
|                Radera inte former | Suddgummit påverkar inte former.                               |
|     Radera vid beröring av kanten | Formen raderas när suddgummit vidrör någon av kanterna.        |
| Radera vid beröring var som helst | Formen raderas när suddgummit används någonstans inuti formen. |
