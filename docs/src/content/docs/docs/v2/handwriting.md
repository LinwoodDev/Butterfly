---
title: Handwriting
description: Choose a local handwriting model, search your pen strokes and compare recognition results across languages.
---

Butterfly can search handwritten notes while keeping the original ink. You can
also [convert a selection to text](/docs/v2/tools/select/#recognize-handwriting)
or [convert new strokes as you write](/docs/v2/tools/pen/#convert-handwriting-to-text).
Recognition runs offline on your device. You download models separately.

## Choose a model

Start with a model that covers the characters you write. The
[packaging instructions](https://github.com/LinwoodDev/Butterfly/blob/develop/api/tool/README.md)
explain how to turn the original weights into a Butterfly model file.

- **Xournal++ Strokes** reads the path of your pen in writing order. At 3.5 MB,
  it's a good starting point for English. Its alphabet lacks accented letters and `ß`.
- **DE·HTR v2** reads an image of your strokes and supports German umlauts and `ß`.
- **PaddleOCR v6 Medium** had the lowest average error rate on individual words
  in our four-language test. Try **Small** for a smaller download or **Tiny**
  if you have limited storage.
- **Kraken Multilingual** reads images of handwriting in several scripts. Try it
  on a few complete lines in the languages you use.

Get a Butterfly model file (`.bfly`) from a source you trust. Open **Settings →
Data → Handwriting models**, choose **Import model** and confirm the import.
Select the model you want search to use by default. You can choose a different
model for a pen or selection. Models stay on this device, so install them
separately on each device where you want to recognize handwriting.

## Search your notes

Open **Search** with **Ctrl + K**. Under **Search options**, enable **Search
handwriting**. The first search starts indexing the document. Results appear as
Butterfly recognizes each line.

- Search for `hello world` to find both words on the same page, even across
  separate lines of handwriting and typed text. Phrases rank ahead of scattered words.
- Search for `"hello world"` to require that exact phrase.
- Enable **Match similar spellings** to find recognition errors such as `Stra.e`
  when searching for `Straße`. Raising **Error tolerance** can also bring in
  unrelated matches. **Include typed text in fuzzy search** extends this option
  to typed text.

Zooming the view leaves the index unchanged. Butterfly straightens strokes with
the same saved rotation for recognition. For a line written at a slant by hand,
try selecting it separately and checking the preview.

Butterfly saves the search cache locally. Encrypted documents use memory only.
Under [Settings → Data](/docs/v2/settings/#handwriting), choose **Automatic**
to start indexing when a document opens or **Clear handwriting search cache**
to remove saved results.

## Model ranking

All six models received the same **400 handwritten words**, 100 per language.
Xournal++ used the recorded pen strokes. The other models received images
rendered from those strokes at a standard pen width. Your pen settings and
the way Butterfly renders the strokes can change the results.

The **character error rate** counts insertions, deletions and substitutions
relative to the number of characters in the original text. Lower is better.
The mean gives each language equal weight. **Found** counts how many of the 400
samples appeared in the first 20 results when searching for the original word
with the default fuzzy matcher.

| Model | Size | German | English | French | Spanish | Mean | Found |
|---|---:|---:|---:|---:|---:|---:|---:|
| [PaddleOCR Medium](https://huggingface.co/PaddlePaddle/PP-OCRv6_medium_rec_onnx) | 67.4 MB | 8.2% | 6.5% | **18.9%** | **5.7%** | **9.8%** | 350 |
| [PaddleOCR Small](https://huggingface.co/PaddlePaddle/PP-OCRv6_small_rec_onnx) | 18.6 MB | 8.7% | 9.5% | 25.5% | 9.7% | 13.3% | 334 |
| [Xournal++ Strokes](https://huggingface.co/PellelNitram/xournalpp-htr-online-htr) | 3.5 MB | 10.3% | **2.2%** | 26.4% | 14.8% | 13.4% | 320 |
| [DE·HTR v2](https://huggingface.co/naeyn/de-htr-web-v2) | 37 MB | **4.6%** | 17.4% | 32.2% | 27.4% | 20.4% | 279 |
| [Kraken Multilingual](https://zenodo.org/records/21788405) | 12 MB | 11.1% | 20.1% | 33.9% | 18.8% | 21.0% | 276 |
| [PaddleOCR Tiny](https://huggingface.co/PaddlePaddle/PP-OCRv6_tiny_rec_onnx) | 4.1 MB | 16.3% | 19.6% | 35.7% | 23.5% | 23.8% | 266 |

Sizes refer to the downloadable `.bfly` packages and exclude the shared runtime.

The test used [German S-Pen words](https://huggingface.co/datasets/finnbusse/handwriting-v1),
[English IAM-OnDB handwriting](https://aibex.ch/datasets/) from 68 writers,
and manually transcribed [French](https://github.com/dalinac/Comm_num_M2/blob/f745204604f0ebf369eb6baa516af426a6ec1191/CM/2026-09-07-Note.xopp)
and [Spanish](https://github.com/Valentino-Rao/seguridad-higiene-y-medio-ambiente/blob/18bfd6b51982b24aa3d05e713bb5faca57a7c4ba/teorico/shma_notas_clases_2026.xopp)
class notes from one writer per language. Xournal++ trained on IAM-OnDB, so
some English samples may overlap with its training data.

Each word was isolated before recognition. Full lines can give different
results. In a separate test on 100 complete English IAM-OnDB lines, Xournal++
had a 4.9% character error rate and PaddleOCR Medium had 15.7%.

### Finding words on separate lines

We tested 100 two-word searches on 20 English IAM-OnDB pages, using five lines
per page. Each query paired words from different lines on the same page. Across
the six models, Butterfly found the target page in **504 of 600 searches** and
ranked it first 497 times. Searching each line for the entire query found the
target page 28 times. The broader search also returned 31 page matches where
the original text lacked one or both words.
