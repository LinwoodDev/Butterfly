---
title: Ferramenta «Área»
---

A ferramenta Área permite criar, editar e remover áreas.

Para entender como funcionam as áreas, consulte [Áreas](../../areas).

## Ações

| Rato                                 | Toque                                     | Acão                                  |
| :----------------------------------- | :---------------------------------------- | :------------------------------------ |
| Arrastar a partir de um espaço vazio | Arrastar a partir de um espaço vazio      | Criar uma nova área                   |
| Arrastar dentro de uma área          | Arrastar dentro de uma área               | Mover a área e o seu conteúdo         |
| Clicar numa área                     | Tocar numa área                           | Mostrar as alças de redimensionamento |
| Arrastar uma alça                    | Arrastar uma alça                         | Redimensionar a área                  |
| Arrastar com o botão do meio premido | Dois dedos                                | Mover a tela                          |
| **Ctrl** + arrastar                  | Tocar sem soltar e arrastar               | Criar uma área dentro de outra        |
| Clique direito                       | Tocar sem soltar e depois levantar o dedo | Editar a área                         |

## Configurações {#configuration}

|         Propriedade |    Padrão    | Descrição                                                                                                                                                                                                                                                                                                                                                                                            |
| ------------------: | :----------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|     Pergunte o nome |     false    | Indica se é pedido um nome antes da criação.                                                                                                                                                                                                                                                                                                                                         |
|                 Cor | Não definido | Cor opcional para mostrar a área.                                                                                                                                                                                                                                                                                                                                                    |
|       Predefinições |    nenhum    | Predefinições de tamanho e proporção nos controlos de tamanho da área.                                                                                                                                                                                                                                                                                                               |
|             Largura |      `0`     | Largura fixa das novas áreas. O valor `0` desativa esta opção.                                                                                                                                                                                                                                                                                                       |
|              Altura |      `0`     | Altura fixa das novas áreas. O valor `0` desativa esta opção.                                                                                                                                                                                                                                                                                                        |
| Proporção da imagem |      `0`     | Proporção fixa das novas áreas. Escolha uma predefinição no controlo segmentado ou introduza um valor personalizado no campo. A proporção é a largura dividida pela altura. Abaixo de `1`, a área é mais alta do que larga. Acima de `1`, é mais larga do que alta. O valor `0` desativa esta opção. |

Existem três predefinições da relação de aspectos:

- Quadrado (1:1)
- Página vertical (1/sqrt(2)) – proporção predefinida de uma página A4 na vertical.
- Página horizontal (sqrt(2)) – proporção predefinida de uma página A4 na horizontal.
