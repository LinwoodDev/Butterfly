---
title: Herramienta de borrador
---

Con esta herramienta puedes borrar los elementos en el papel.

## Configuración

|                  Propiedad |        Por defecto       | Descripción                                                                                                                                                            |
| -------------------------: | :----------------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|                       Modo |           Trazo          | `Trazo` elimina las partes tocadas del trazo y conserva los fragmentos restantes. `Trazado` elimina todo el trazado o elemento tocado. |
|            Ancho del trazo |             5            | El ancho del trazo                                                                                                                                                     |
|              Borrar formas | Tocar en cualquier lugar | [Modo de borrado de formas](#erase-shapes-mode)                                                                                                                        |
| Borrar todos los elementos |           false          | Permite borrar todos los elementos, como imágenes y códigos de barras, salvo los que se controlan en Borrar formas.                                    |

### Modo de borrado de formas {#erase-shapes-mode}

Define qué parte de una [forma](../shape) o un [polígono](../polygon) hay que tocar para borrarlos.

|                               Modo | Descripción                                                                            |
| ---------------------------------: | :------------------------------------------------------------------------------------- |
|                   No borrar formas | El borrador no afecta a las formas.                                    |
|             Borrar al tocar bordes | La forma se borra al tocar cualquiera de sus bordes con el borrador.   |
| Borrar al tocar en cualquier lugar | La forma se borra al usar el borrador en cualquier punto del interior. |
