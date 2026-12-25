---
title: Importar do Microsoft OneNote
---

:::note
Esta funcionalidade está disponível a partir do Butterfly 2.6.0-beta.1.
:::

O Butterfly converte em documentos Butterfly as secções individuais e os blocos de notas do Microsoft OneNote guardados em pacotes.

## Tipos de ficheiro suportados

O Butterfly suporta os seguintes formatos do OneNote.

- `.one` — uma única secção do OneNote
- `.onepkg` — um bloco de notas do OneNote num pacote com várias secções e grupos de secções

Para transferir um bloco de notas inteiro, o formato `.onepkg` costuma ser o mais prático. Use `.one` para transferir apenas uma secção.

O Butterfly ainda não importa diretamente ficheiros `.onetoc2` avulsos nem ficheiros ZIP transferidos do OneNote para a Web.

:::note
Conserve os ficheiros originais do OneNote até verificar o documento importado.
A importação converte os dados e algumas funcionalidades do OneNote não podem ser reproduzidas com exatidão no Butterfly.
:::

## Exportar a partir da aplicação de ambiente de trabalho do OneNote

Estas instruções aplicam-se à versão do OneNote para Windows incluída no Microsoft 365 e nas versões recentes do Microsoft Office para computador.

Antes de exportar, aguarde até o OneNote terminar de sincronizar o bloco de notas. Isto é especialmente importante para blocos de notas guardados no OneDrive ou no SharePoint.

### Exportar um bloco de notas inteiro

1. Abra o bloco de notas na aplicação do OneNote para computador.
2. Selecione **Ficheiro** no canto superior esquerdo.
3. Selecione **Exportar**.
4. Em **Exportar atual**, selecione **Bloco de notas**.
5. Em **Selecionar formato**, escolha **Pacote do OneNote (`*.onepkg`)**.
6. Selecione **Exportar**.
7. Escolha uma pasta local e introduza um nome para o ficheiro exportado.
8. Selecione **Guardar**.

Já pode importar o ficheiro `.onepkg` resultante para o Butterfly.

O pacote contém as secções e os grupos de secções do bloco de notas. O Butterfly usa esta estrutura para dar nomes às páginas importadas e organizá-las.

:::note
Os formatos disponíveis podem variar consoante a versão do OneNote. Se **Pacote do OneNote (`*.onepkg`)** não aparecer, exporte as secções em ficheiros `.one` separados, seguindo as instruções abaixo.
:::

### Exportar uma única secção

1. Abra o bloco de notas na aplicação do OneNote para computador.

2. Selecione a secção que pretende exportar.

3. Selecione **Ficheiro**.

4. Selecione **Exportar**.

5. Em **Exportar atual**, selecione **Secção**.

6. Em **Selecionar formato**, escolha **Secção do OneNote (`*.one`)**.

   Consoante a versão do OneNote, esta opção pode chamar-se **Secção do OneNote 2010–2016 (`*.one`)**.

7. Selecione **Exportar**.

8. Escolha uma pasta local e introduza um nome para a secção.

9. Selecione **Guardar**.

Repita estes passos para cada secção que quiser transferir para o Butterfly.

A exportação de secções em separado não preserva toda a hierarquia do bloco de notas num único ficheiro. Cada ficheiro `.one` é importado separadamente.

### Evite o PDF ao importar do OneNote

O ecrã de exportação do OneNote também oferece formatos como PDF e XPS. Estes formatos preservam a aparência das páginas sem a estrutura original do OneNote.

Escolha `.one` ou `.onepkg` para o Butterfly converter conteúdos editáveis, como texto, escrita manual, imagens, tabelas e anexos.

Só importe um PDF se bastar uma representação visual das páginas do OneNote sem possibilidade de edição.

## Transferir um bloco de notas do OneNote para a Web

A Microsoft também permite transferir blocos de notas através do OneNote para a Web.

Por enquanto, este método só funciona com blocos de notas guardados numa conta pessoal do OneDrive. Não está disponível para contas profissionais ou escolares do OneDrive nem para o SharePoint.

1. Abra o OneNote para a Web num navegador.
2. Localize o bloco de notas na lista.
3. Clique com o botão direito do rato no bloco de notas.
4. Selecione **Exportar bloco de notas**.
5. Confirme a exportação.
6. Aguarde a conclusão da transferência.
7. Extraia o conteúdo do ficheiro ZIP transferido.

O bloco de notas extraído costuma conter um ficheiro `.one` por secção e um ficheiro de índice `.onetoc2`.

O Butterfly ainda não consegue importar diretamente o ZIP transferido nem o ficheiro `.onetoc2`. Importe os ficheiros de secção `.one` um de cada vez.

Para importar o bloco de notas inteiro e preservar melhor a hierarquia, prefira a exportação `.onepkg` na aplicação do OneNote para Windows, quando disponível.

## Importar o ficheiro para o Butterfly

1. Abra o Butterfly.
2. Abra um documento do Butterfly ou crie um novo.
3. Abra a caixa de diálogo **Adicionar**.
4. Selecione **OneNote**.
5. Escolha o ficheiro `.one` ou `.onepkg` exportado.
6. Aguarde enquanto o Butterfly lê e converte o ficheiro.
7. Siga as instruções relativas às impressões XPS incorporadas, se aparecerem.
8. Verifique as páginas importadas.

Um ficheiro `.one` corresponde a uma secção. Um ficheiro `.onepkg` pode conter várias secções e grupos de secções.

O Butterfly cria uma página por cada página compatível do OneNote e tenta preservar os seguintes conteúdos.

- Texto e formatação básica
- Escrita à mão e traços de tinta
- Imagens
- Tabelas
- Ficheiros anexos
- Páginas de documentos impressos cujos dados XPS possam ser convertidos em PDF

Os nomes das secções e dos grupos de secções fazem parte dos caminhos das páginas importadas no Butterfly.

## Limitações da importação

O OneNote e o Butterfly usam modelos de documento diferentes. Por isso, a importação não garante uma cópia de cada página idêntica ao píxel ou completamente editável.

Após a importação, verifique em especial os pontos seguintes.

- Posição do texto e quebras de linha
- Tipos de letra que não estão instalados no dispositivo atual
- Formatação complexa
- Tabelas e conteúdos aninhados
- Equações e objetos pouco comuns do OneNote
- Ficheiros incorporados
- Fundos das páginas
- Documentos impressos
- Ligações internas entre páginas do OneNote
- Secções protegidas por palavra-passe ou encriptadas

Os objetos desconhecidos ou não suportados do OneNote podem ser omitidos. O documento ou a página importada também pode conter avisos do analisador.

A importação de blocos de notas grandes pode demorar. Os blocos com muitas imagens, anexos ou impressões também exigem mais memória e espaço em disco.

## Documentos impressos e ficheiros XPS

O OneNote pode guardar as impressões inseridas como ficheiros XPS. O Butterfly apresenta estas impressões como elementos PDF e precisa primeiro de converter os dados XPS em PDF.

### Conversão automática

Na aplicação de ambiente de trabalho, o Butterfly começa por tentar executar o seguinte comando.

```text
xpstopdf
```

A conversão automática só funciona se `xpstopdf` estiver instalado e acessível através da variável `PATH` do sistema.

Se o comando não estiver disponível ou a conversão falhar, o Butterfly abre a janela de conversão manual.

A versão Web do Butterfly não oferece conversão automática de XPS.

### Conversão manual

Se o Butterfly pedir para converter manualmente uma impressão XPS, siga estes passos.

1. Selecione **Convert manually** (Converter manualmente).
2. Selecione **Export XPS** (Exportar XPS).
3. Guarde o ficheiro `.xps` exportado num local fácil de encontrar.
4. Converta o ficheiro XPS em PDF com uma aplicação externa.
5. Volte ao Butterfly.
6. Selecione **Select converted PDF** (Selecionar PDF convertido).
7. Escolha o ficheiro PDF correspondente.

O Butterfly verifica se o ficheiro selecionado parece ser um PDF válido antes de continuar a importação.

Se cancelar a seleção do ficheiro, volta à janela de conversão sem cancelar toda a importação do OneNote.

Também pode escolher uma das seguintes opções.

- **Skip this file** — ignorar apenas a impressão atual
- **Skip all XPS files** — ignorar todas as impressões XPS restantes e importar o resto do bloco de notas
- **Export XPS again** — guardar outra cópia do ficheiro XPS atual

Se ignorar uma impressão XPS, o Butterfly continua a importar a página correspondente do OneNote e o resto do bloco de notas. Só a impressão em causa é omitida.

:::caution[MuPDF e ficheiros XPS do OneNote]
O MuPDF não processa corretamente os ficheiros XPS gerados ou incorporados pelo OneNote.

Não use ferramentas baseadas no MuPDF, incluindo `mutool`, para converter estes ficheiros.
Use outro conversor de XPS para PDF.
:::

Quando várias páginas impressas do OneNote remetem para o mesmo documento XPS, o Butterfly reutiliza o PDF convertido sem voltar a pedir a conversão.

## Resolução de problemas

### A opção OneNote não aparece no Butterfly

Verifique se a sua versão do Butterfly permite importar do OneNote. O importador aceita ficheiros com as extensões `.one` e `.onepkg`.

### O OneNote não oferece o formato `.onepkg`

Os formatos de exportação dependem da edição do OneNote e da configuração da conta.

Exporte cada secção como ficheiro `.one`. Se o bloco de notas estiver numa conta pessoal do OneDrive, também pode transferi-lo pelo OneNote para a Web, extrair o conteúdo do ZIP e importar os ficheiros `.one` separadamente.

### O Butterfly pede `xpstopdf`

O bloco de notas contém uma ou mais impressões guardadas como XPS.

Instale `xpstopdf` e confirme que está acessível através de `PATH` ou use a conversão manual.

### O PDF convertido é rejeitado

Verifique se selecionou o PDF convertido e não o XPS original ou um ficheiro cujo nome foi alterado.

Mudar a extensão de `.xps` para `.pdf` não converte o documento.

### Falta uma impressão após a importação

A conversão de XPS pode ter falhado ou o ficheiro pode ter sido ignorado. Volte a importar o bloco de notas e escolha o PDF convertido quando o Butterfly abrir a janela de conversão.

### Faltam conteúdos ou a formatação mudou

O analisador do OneNote ou o modelo de documento do Butterfly pode ainda não reconhecer o objeto. Conserve o bloco de notas original do OneNote e compare-o com o resultado da importação.

## Reconhecimentos

Para importar do OneNote, o Butterfly usa interfaces Dart e Flutter baseadas em [onenote.rs](https://github.com/msiemens/onenote.rs), um analisador de código aberto para ficheiros do Microsoft OneNote escrito em Rust.

Agradecemos em especial a Matthias Siemens e a todas as pessoas que contribuíram para `onenote.rs` pelo trabalho de análise e implementação dos formatos de ficheiro do OneNote.
Graças a este projeto, o Butterfly pode importar ficheiros do OneNote de forma nativa.

`onenote.rs` é um projeto independente de código aberto, sem vínculo ou apoio oficial da Microsoft.
