---
title: Preguntas frecuentes
---

He aquí algunas preguntas frecuentes.

## Web

### ¿Cómo instalo la versión web?

Para instalar la versión web, haz clic en el botón de instalación de la barra de título.
Después puedes usar esta aplicación sin conexión.

### Butterfly no carga en Brave

Si usas Brave y has configurado la opción «Block Fingerprinting» de los escudos como «Aggressive», cámbiala a «Standard» o selecciona solo «Block Fingerprinting».
Haz clic en el icono del escudo de la barra de direcciones para cambiar el ajuste.
Intenta actualizar tu navegador a la última versión.

## Móvil

### No se reconoce el S Pen

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Consulta [Compatibilidad con lápices digitales](/docs/v2/stylus-support/) para conocer el funcionamiento actual y las soluciones alternativas.

Uso el sistema de entrada de Flutter.
Puedes seguir la incidencia en [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly funciona lentamente

Butterfly se optimiza en cada actualización, pero a veces el problema está en el dispositivo.

1. Primero, desactiva el modo de ahorro de energía del dispositivo.
2. Después, si tu dispositivo lo permite, ajusta la frecuencia de actualización de la pantalla al máximo.

Así Butterfly puede actualizar la pantalla con más frecuencia y responder más rápido.

Si el problema persiste, comunícalo en Matrix (recomendado), Discord o GitHub.

### Butterfly se reinicia en segundo plano

Desactiva la optimización de batería para Butterfly.  
Para ahorrar energía, estas optimizaciones limitan el funcionamiento de las aplicaciones en segundo plano.

Samsung y otros fabricantes suelen restringir mucho el consumo de las aplicaciones que fallan a menudo o sobrecalientan el dispositivo.

Si no sabes cómo desactivar la optimización de batería para Butterfly, consulta [Don’t Kill My App!](https://dontkillmyapp.com/).

### Compatibilidad con iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Hay una versión preliminar de Butterfly para iOS. Haz clic [aquí](https://butterfly.linwood.dev/downloads/ios) para descargarla. Consulta [aquí](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878) por qué no está disponible en el App Store.

## Escritorio

### No se reconoce la entrada del lápiz digital

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Consulta [Compatibilidad con lápices digitales](/docs/v2/stylus-support/) para ver el funcionamiento actual, los ajustes y los enlaces a incidencias.

Uso el sistema de entrada de Flutter.
Puedes seguir la incidencia en Linux aquí:
[flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Estos problemas se notificaron hace tiempo. La versión web debería funcionar bien por ahora.
