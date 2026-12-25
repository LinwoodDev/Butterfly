---
title: Configuració
---

Obre **Configuració** amb el botó de l’engranatge de la vista d’inici o des del menú Butterfly d’un document. Fes servir el camp de cerca per trobar un ajust pel nom. Moltes pàgines de configuració també tenen una opció per restablir els valors predeterminats de la secció.

## General i personalització

**General** mostra la versió actual i enllaços a les notes de la versió, l’assistència, el codi font i la informació del projecte. **Personalització** controla el tema, el disseny, la llengua, la densitat de la interfície, el mode de contrast alt i la barra de títol nativa quan està disponible.

Fes servir **Copia la informació del sistema** per copiar la versió de Butterfly, les dades disponibles del dispositiu i del sistema operatiu i la memòria RAM indicada. **Informa d’un error** et permet revisar aquestes dades i triar si les vols incloure al formulari de GitHub. El camp **Registres rellevants** inclou dades del sistema, l’error actual i la traça de la pila quan estan disponibles, i fins a tres avisos o errors dels darrers cinc minuts. Les entrades llargues s’escurcen. Treu les dades privades de la previsualització abans d’obrir GitHub. L’enllaç envia les dades incloses a Linwood i GitHub.

## Comportaments

Tria si Butterfly desa automàticament, espera un temps abans de desar, manté visible el botó Desa o requereix que desis manualment. Si tries el desament automàtic amb retard, indica aquí també el temps d’espera. També pots triar què s’obre en iniciar l’aplicació i si s’inicia a pantalla completa.

La pàgina **Estats del document**, dins de Comportament, determina quins aspectes de l’estat de l’editor recorda Butterfly entre sessions. Pot recordar la pàgina actual, la posició de la càmera, els bloquejos, l’eina seleccionada, el navegador, les capes i les àrees. Aquestes preferències de visualització i edició són independents del contingut del document.

L’**enquadrament automàtic de la miniatura** determina com captura l’última pàgina activa l’opció **Actualitza la miniatura en tancar**. **Tot el contingut de la pàgina** és l’opció predeterminada i ajusta tot el contingut visible a la miniatura. Tria **Última vista** per capturar la vista que has deixat a la pantalla. Les actualitzacions automàtiques estan activades inicialment als documents nous. Si captures una miniatura manualment, es desactiven per a aquell document.

**Opcions de col·laboració** determina el comportament predeterminat de la barra d’eines, la pàgina, l’àrea, el cursor i les previsualitzacions en directe a les noves [sessions de col·laboració](../collaboration/#collaboration-options).

Altres opcions de Comportament controlen la navegació pel llenç, la renderització i la col·locació del material importat. Per exemple, **Distribueix en pàgines** afecta les importacions per pàgines i **Escala de la imatge** canvia la mida de les imatges importades.

### Mida de la memòria cau d’imatges

**Configuració → Comportament → Mida de la memòria cau d’imatges** limita la memòria que Butterfly dedica a la memòria cau d’imatges **per cada document obert**. Una memòria cau més gran pot fer més fluid el desplaçament per notes amb moltes imatges.

Per defecte, l’opció **Automàtica** tria un límit segons la memòria RAM que indica el dispositiu. Aquesta xifra pot ser lleugerament inferior a la capacitat anunciada.

| RAM habitual del dispositiu | RAM detectada           | Límit automàtic per document |
| --------------------------- | ----------------------- | ---------------------------: |
| 4 GB o menys                | Menys de 5 GiB          |                      128 MiB |
| 6 GB                        | De 5 a menys de 7 GiB   |                      192 MiB |
| 8 GB                        | De 7 a menys de 10 GiB  |                      256 MiB |
| 12 GB                       | De 10 a menys de 14 GiB |                      384 MiB |
| 16 GB o més                 | 14 GiB o més            |                      512 MiB |

Si Butterfly no pot detectar la memòria RAM del dispositiu, fa servir 128 MiB.

Per definir el teu propi límit, arrossega el control lliscant o introdueix un valor exacte en MiB. **Interval ampliat** permet arribar a valors més alts amb el control lliscant sense canviar la selecció actual. Tria **Automàtica** per restablir el límit recomanat i selecciona **Desa**.

## Entrades i visualització {#inputs-and-view}

**Entrades** té pàgines independents per a Ratolí, Tacte, Teclat i Llapis digital. Assigna activadors d’eines i accions del document, ajusta la sensibilitat de les entrades i fes servir la prova del punter per examinar els esdeveniments d’entrada. Consulta [Dreceres](../shortcuts/) i [Compatibilitat amb llapis digitals](../stylus-support/) per conèixer els controls en detall.

**Visualització** canvia la disposició de l’editor: els controls de zoom, el tauler de propietats, la posició i la mida de la barra d’eines, la barra lateral de navegació i les previsualitzacions del navegador. La secció Inici controla les miniatures dels fitxers i si se’n mostren les extensions. Aquests ajustos afecten la interfície de tots els documents. La [pestanya Càmera d’Utilitats](../utilities/#camera) canvia la vista del document actual.

Les opcions dels **controls de la càmera** són **Temporals al mòbil** (predeterminada), **Ocults**, **Temporals** i **Sempre**. Els controls temporals apareixen quan canvies el zoom o gires la vista i s’esvaeixen al cap de cinc segons d’inactivitat. Es mantenen visibles mentre els fas servir o edites un valor. Amb l’opció Temporals al mòbil, els controls sempre són visibles a les pantalles més grans. A Visualització pots triar per separat la posició, la disposició i la manera de mostrar la rotació.

## Dades i connexions {#data-and-connections}

**Dades** inclou les opcions de còpia de seguretat i del directori de dades, la gestió de plantilles i paquets, l’exportació de fitxers i la importació, exportació o reinicialització de la configuració. Abans de canviar el directori de dades, consulta [Emmagatzematge](../storage/#data-directory) per saber on desa Butterfly els documents i els recursos reutilitzables.

**Connexions** gestiona l’emmagatzematge extern a les plataformes natives compatibles. Afegeix una connexió, tria la predeterminada o obre’n una per gestionar-la. Consulta [Emmagatzematge remot](../storage/#remote) per saber com configurar WebDAV i com funciona la sincronització sense connexió. Les connexions no estan disponibles a l’aplicació web.

## Experiments i registres

**Experiments** inclou funcions opcionals que poden canviar, com ara la [col·laboració](../collaboration/). **Registres** proporciona informació de diagnòstic per investigar problemes o comunicar errors.
