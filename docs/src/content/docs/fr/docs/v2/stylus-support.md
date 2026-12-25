---
title: Prise en charge du stylet
---

Cette page décrit le fonctionnement actuel du stylet dans Butterfly.

## Plateformes prises en charge

- **Android et appareils mobiles** – Le stylet fonctionne le mieux sur ces plateformes, qui bénéficient aujourd’hui de la prise en charge la plus complète.
- **Ordinateur (Linux)** – La gestion des entrées par Flutter limite actuellement la prise en charge du stylet.
- **Web** – La version web est souvent une bonne solution si le stylet fonctionne mal sur ordinateur.

## Réglages du stylet

Vous trouverez les options sous **Réglages → Périphériques de saisie → Stylet**.

Consultez les [réglages](../settings/#inputs-and-view) pour les autres options de saisie et d’affichage.

- **Saisie au stylet uniquement** (modifiée en version 2.5) évite les traits involontaires dus au contact des doigts lorsque vous utilisez le stylet.
- **Afficher le raccourci du mode stylet seul** – Dès qu’un stylet est détecté, un interrupteur apparaît pour passer rapidement à ce mode. Vous pouvez le désactiver dans **Réglages → Périphériques de saisie → Stylet**.
- **Ignorer la pression** est utile quand les mesures de pression sont peu fiables. Ce réglage aide notamment lorsque Firefox indique une pression incorrecte au premier contact.
- Le **test du pointeur** permet de vérifier les événements que votre appareil transmet pour le pointeur et le stylet.

## Raccourcis du stylet et test du pointeur

Butterfly gère les raccourcis du stylet, dont les boutons peuvent varier selon l’appareil et le système. Si les raccourcis ne fonctionnent pas comme prévu, ouvrez d’abord le **test du pointeur** et vérifiez les valeurs des boutons.

Vous pouvez affecter aux boutons [l’activation d’outils et les actions du document](../shortcuts/#tool-activators).

- Le **bouton principal** apparaît généralement sous la forme `10` (`2`).
- Le **bouton secondaire** apparaît généralement sous la forme `100` (`4`) ou `100000` (`32`).

Ces valeurs représentent les bits associés aux boutons du périphérique de pointage.

## Limites connues de Flutter

Certains problèmes de stylet proviennent de la gestion des entrées par Flutter.

- Suivi du S Pen sous Android – [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problème de stylet sous Linux – [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Si vous rencontrez ces problèmes, signalez-les aussi dans le suivi des anomalies de Butterfly en précisant la plateforme, le modèle de l’appareil et la version de l’application.
