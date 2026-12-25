---
title: Importar do Microsoft OneNote
---

:::note
Esta funcionalidade está disponível a partir do Butterfly 2.6.0-beta.1.
:::

O Butterfly converte em documentos Butterfly as seções individuais e os blocos de notas do Microsoft OneNote salvos em pacotes.

## Tipos de arquivo compatíveis

O Butterfly aceita os seguintes formatos do OneNote.

- `.one` — uma única seção do OneNote
- `.onepkg` — um bloco de notas do OneNote em um pacote com várias seções e grupos de seções

Para transferir um bloco de notas inteiro, o formato `.onepkg` costuma ser o mais prático. Use `.one` para transferir apenas uma seção.

O Butterfly ainda não importa diretamente arquivos `.onetoc2` avulsos nem arquivos ZIP baixados do OneNote para a Web.

:::note
Conserve os arquivos originais do OneNote até verificar o documento importado.
A importação converte os dados e algumas funcionalidades do OneNote não podem ser reproduzidas com exatidão no Butterfly.
:::

## Exportar pelo aplicativo do OneNote para computador

Estas instruções valem para a versão do OneNote para Windows incluída no Microsoft 365 e nas versões recentes do Microsoft Office para computador.

Antes de exportar, aguarde até o OneNote terminar de sincronizar o bloco de notas. Isto é especialmente importante para blocos de notas salvos no OneDrive ou no SharePoint.

### Exportar um bloco de notas inteiro

1. Abra o bloco de notas no aplicativo do OneNote para computador.
2. Selecione **Arquivo** no canto superior esquerdo.
3. Selecione **Exportar**.
4. Em **Exportar atual**, selecione **Bloco de notas**.
5. Em **Selecionar formato**, escolha **Pacote do OneNote (`*.onepkg`)**.
6. Selecione **Exportar**.
7. Escolha uma pasta local e digite um nome para o arquivo exportado.
8. Selecione **Salvar**.

Agora você pode importar o arquivo `.onepkg` para o Butterfly.

O pacote contém as seções e os grupos de seções do bloco de notas. O Butterfly usa esta estrutura para dar nomes às páginas importadas e organizá-las.

:::note
Os formatos disponíveis podem variar de acordo com a versão do OneNote. Se **Pacote do OneNote (`*.onepkg`)** não aparecer, exporte as seções em arquivos `.one` separados, seguindo as instruções abaixo.
:::

### Exportar uma única seção

1. Abra o bloco de notas no aplicativo do OneNote para computador.

2. Selecione a seção que pretende exportar.

3. Selecione **Arquivo**.

4. Selecione **Exportar**.

5. Em **Exportar atual**, selecione **Seção**.

6. Em **Selecionar formato**, escolha **Seção do OneNote (`*.one`)**.

   Dependendo da versão do OneNote, essa opção pode aparecer como **Seção do OneNote 2010–2016 (`*.one`)**.

7. Selecione **Exportar**.

8. Escolha uma pasta local e digite um nome para a seção.

9. Selecione **Salvar**.

Repita estes passos para cada seção que quiser transferir para o Butterfly.

Exportar as seções separadamente não preserva toda a hierarquia do bloco de notas em um único arquivo. Cada arquivo `.one` é importado separadamente.

### Evite o PDF ao importar do OneNote

O painel de exportação do OneNote também oferece formatos como PDF e XPS. Estes formatos preservam a aparência das páginas sem a estrutura original do OneNote.

Escolha `.one` ou `.onepkg` para o Butterfly converter conteúdos editáveis, como texto, escrita à mão, imagens, tabelas e anexos.

Só importe um PDF se bastar uma representação visual das páginas do OneNote sem possibilidade de edição.

## Baixar um bloco de notas do OneNote para a Web

A Microsoft também permite baixar blocos de notas através do OneNote para a Web.

Por enquanto, este método só funciona com blocos de notas salvos em uma conta pessoal do OneDrive. Não está disponível para contas corporativas ou de estudante do OneDrive nem para o SharePoint.

1. Abra o OneNote para a Web em um navegador.
2. Localize o bloco de notas na lista.
3. Clique com o botão direito do mouse no bloco de notas.
4. Selecione **Exportar bloco de notas**.
5. Confirme a exportação.
6. Aguarde o fim do download.
7. Extraia o conteúdo do arquivo ZIP baixado.

O bloco de notas extraído costuma conter um arquivo `.one` por seção e um arquivo de índice `.onetoc2`.

O Butterfly ainda não consegue importar diretamente o ZIP baixado nem o arquivo `.onetoc2`. Importe os arquivos de seção `.one` um de cada vez.

Para importar o bloco de notas inteiro e preservar melhor a hierarquia, prefira a exportação `.onepkg` no aplicativo do OneNote para Windows, quando disponível.

## Importar o arquivo para o Butterfly

1. Abra o Butterfly.
2. Abra um documento do Butterfly ou crie um novo.
3. Abra a janela **Adicionar**.
4. Selecione **OneNote**.
5. Escolha o arquivo `.one` ou `.onepkg` exportado.
6. Aguarde enquanto o Butterfly lê e converte o arquivo.
7. Siga as instruções relativas às impressões XPS incorporadas, se aparecerem.
8. Verifique as páginas importadas.

Um arquivo `.one` corresponde a uma seção. Um arquivo `.onepkg` pode conter várias seções e grupos de seções.

O Butterfly cria uma página para cada página compatível do OneNote e tenta preservar os seguintes conteúdos.

- Texto e formatação básica
- Escrita à mão e traços de tinta
- Imagens
- Tabelas
- Arquivos anexos
- Páginas de documentos impressos cujos dados XPS possam ser convertidos em PDF

Os nomes das seções e dos grupos de seções fazem parte dos caminhos das páginas importadas no Butterfly.

## Limitações da importação

O OneNote e o Butterfly usam modelos de documento diferentes. Por isso, a importação não garante uma cópia de cada página idêntica ao pixel ou completamente editável.

Após a importação, verifique em especial os pontos seguintes.

- Posição do texto e quebras de linha
- Fontes não instaladas no dispositivo atual
- Formatação complexa
- Tabelas e conteúdos aninhados
- Equações e objetos pouco comuns do OneNote
- Arquivos incorporados
- Planos de fundo das páginas
- Documentos impressos
- Links internos entre páginas do OneNote
- Seções protegidas por senha ou criptografadas

Os objetos desconhecidos ou não compatíveis do OneNote podem ser omitidos. O documento ou a página importada também pode conter avisos do analisador.

A importação de blocos de notas grandes pode demorar. Os blocos com muitas imagens, anexos ou impressões também exigem mais memória e espaço em disco.

## Documentos impressos e arquivos XPS

O OneNote pode salvar as impressões inseridas como arquivos XPS. O Butterfly exibe essas impressões como elementos PDF e por isso precisa converter os dados XPS em PDF primeiro.

### Conversão automática

No aplicativo para computador, o Butterfly primeiro tenta executar o seguinte comando.

```text
xpstopdf
```

A conversão automática só funciona se `xpstopdf` estiver instalado e acessível através da variável `PATH` do sistema.

Se o comando não estiver disponível ou a conversão falhar, o Butterfly abre a janela de conversão manual.

A versão web do Butterfly não oferece conversão automática de XPS.

### Conversão manual

Se o Butterfly pedir para converter manualmente uma impressão XPS, siga estes passos.

1. Selecione **Convert manually** (Converter manualmente).
2. Selecione **Export XPS** (Exportar XPS).
3. Salve o arquivo `.xps` exportado em um local fácil de encontrar.
4. Converta o arquivo XPS em PDF com um aplicativo externo.
5. Volte ao Butterfly.
6. Selecione **Select converted PDF** (Selecionar PDF convertido).
7. Escolha o arquivo PDF correspondente.

O Butterfly verifica se o arquivo selecionado parece ser um PDF válido antes de continuar a importação.

Se você cancelar a seleção do arquivo, voltará à janela de conversão sem cancelar toda a importação do OneNote.

Também pode escolher uma das seguintes opções.

- **Skip this file** — ignorar apenas a impressão atual
- **Skip all XPS files** — ignorar todas as impressões XPS restantes e importar o resto do bloco de notas
- **Export XPS again** — salvar outra cópia do arquivo XPS atual

Se ignorar uma impressão XPS, o Butterfly continua a importar a página correspondente do OneNote e o resto do bloco de notas. Só a impressão selecionada será ignorada.

:::caution[MuPDF e arquivos XPS do OneNote]
O MuPDF não processa corretamente os arquivos XPS gerados ou incorporados pelo OneNote.

Não use ferramentas baseadas no MuPDF, incluindo `mutool`, para converter estes arquivos.
Use outro conversor de XPS para PDF.
:::

Quando várias páginas impressas do OneNote usam o mesmo documento XPS, o Butterfly reutiliza o PDF convertido sem pedir uma nova conversão.

## Solução de problemas

### A opção OneNote não aparece no Butterfly

Verifique se a sua versão do Butterfly permite importar do OneNote. O importador aceita arquivos com as extensões `.one` e `.onepkg`.

### O OneNote não oferece o formato `.onepkg`

Os formatos de exportação dependem da edição do OneNote e da configuração da conta.

Exporte cada seção como arquivo `.one`. Se o bloco de notas estiver em uma conta pessoal do OneDrive, também pode baixá-lo pelo OneNote para a Web, extrair o conteúdo do ZIP e importar os arquivos `.one` separadamente.

### O Butterfly pede `xpstopdf`

O bloco de notas contém uma ou mais impressões salvas como XPS.

Instale `xpstopdf` e confirme que está acessível através de `PATH` ou use a conversão manual.

### O PDF convertido é rejeitado

Verifique se selecionou o PDF convertido e não o XPS original ou um arquivo cujo nome foi alterado.

Mudar a extensão de `.xps` para `.pdf` não converte o documento.

### Falta uma impressão após a importação

A conversão de XPS pode ter falhado ou o arquivo pode ter sido ignorado. Importe novamente o bloco de notas e escolha o PDF convertido quando o Butterfly abrir a janela de conversão.

### Faltam conteúdos ou a formatação mudou

O analisador do OneNote ou o modelo de documento do Butterfly pode ainda não reconhecer o objeto. Conserve o bloco de notas original do OneNote e compare-o com o resultado da importação.

## Reconhecimentos

Para importar do OneNote, o Butterfly usa interfaces Dart e Flutter baseadas em [onenote.rs](https://github.com/msiemens/onenote.rs), um analisador de código aberto para arquivos do Microsoft OneNote escrito em Rust.

Agradecemos em especial a Matthias Siemens e a todas as pessoas que contribuíram para `onenote.rs` pelo trabalho de análise e implementação dos formatos de arquivo do OneNote.
Graças a este projeto, o Butterfly pode importar arquivos do OneNote nativamente.

`onenote.rs` é um projeto independente de código aberto, sem vínculo ou apoio oficial da Microsoft.
