---
title: Compatibilidad con lápices ópticos
---

Esta página describe el funcionamiento actual del lápiz óptico en Butterfly.

## Plataformas compatibles

- **Android y dispositivos móviles** – El lápiz óptico funciona mejor en estas plataformas, que cuentan con la compatibilidad más completa.
- **Escritorio (Linux)** – La gestión de entradas de Flutter limita por ahora el uso del lápiz óptico.
- **Web** – La versión web suele ser una buena alternativa si el lápiz óptico falla en el escritorio.

## Ajustes del lápiz óptico

Encontrarás las opciones en **Ajustes → Dispositivos de entrada → Lápiz óptico**.

Consulta [Ajustes](../settings/#inputs-and-view) para conocer las demás opciones de entrada y visualización.

- **Solo lápiz óptico** (modificado en la versión 2.5) evita los trazos involuntarios con los dedos mientras usas el lápiz.
- **Mostrar el interruptor de solo lápiz óptico** – Al detectar el lápiz aparece un interruptor para activar este modo rápidamente. Puedes desactivarlo en **Ajustes → Dispositivos de entrada → Lápiz óptico**.
- **Ignorar presión** es útil cuando las lecturas de presión son poco fiables. Por ejemplo, este ajuste ayuda cuando Firefox indica una presión incorrecta en el primer contacto.
- La **prueba de puntero** permite ver qué eventos del puntero o del lápiz comunica tu dispositivo.

## Atajos del lápiz óptico y prueba de puntero

Butterfly admite atajos del lápiz óptico. La asignación de botones depende del dispositivo y del sistema operativo. Si los atajos no funcionan como esperas, abre primero la **prueba de puntero** y comprueba los valores de los botones.

Puedes asignar los botones a la [activación de herramientas y las acciones del documento](../shortcuts/#tool-activators).

- El **botón principal** suele aparecer como `10` (`2`).
- El **botón secundario** suele aparecer como `100` (`4`) o `100000` (`32`).

Estos valores representan los bits asignados a cada botón del dispositivo apuntador.

## Limitaciones conocidas de Flutter

Algunos problemas con el lápiz óptico se deben al modo en que Flutter procesa las entradas.

- Problema de seguimiento del S Pen en Android – [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problema con el lápiz óptico en Linux – [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Si te afecta, informa también del problema en el registro de incidencias de Butterfly e indica la plataforma, el modelo de dispositivo y la versión de la aplicación.
