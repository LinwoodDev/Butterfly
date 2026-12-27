# Package handwriting models for Butterfly

Run the following examples from `api/` after `dart pub get`. Each example
creates a standalone `.bfly` file for manual import in Butterfly's handwriting
recognition settings. The weights stay outside the app and your documents.

## Pen strokes

[Xournal++ Online HTR](https://huggingface.co/PellelNitram/xournalpp-htr-online-htr)
reads strokes directly in writing order. Its alphabet covers English letters,
digits and selected symbols. Use an image model below for German umlauts or
other scripts. The model card identifies the weights as MIT licensed and
notes separate terms for the IAM-OnDB training data.

```sh
base=https://huggingface.co/PellelNitram/xournalpp-htr-online-htr/resolve/8617596afc7e01f3052a28d4dd5e1583873089a8
curl -fL "$base/config.json" -o ink-config.json
curl -fL "$base/model.onnx" -o ink.onnx
curl -fL "$base/README.md" -o NOTICE-ink
curl -fL https://raw.githubusercontent.com/spdx/license-list-data/main/text/MIT.txt -o MIT.txt
sed 's/<year> <copyright holders>/2026 PellelNitram (Martin Lellep)/' MIT.txt > LICENSE-ink
dart run tool/pack_model.dart --xournal-ink ink-config.json ink.onnx Strokes.bfly LICENSE-ink NOTICE-ink
```

The preset checks the configuration and weights, then appends a blank class
to the alphabet. The package is about 3.5 MB. Its `ctc-strokes-v1` profile
expects float32 input `[steps, 1, 3]` and output `[steps, 1, classes]`.
Each input step records horizontal and vertical displacement in units of line
height and a stroke-start flag. Sampling uses 20 intervals per unit of path
length and preserves both endpoints and the jump between strokes.

## Multilingual handwriting

The [Kraken PP-OCRv6 small model](https://zenodo.org/records/21788405)
recognizes handwritten and printed lines in multiple scripts. Language coverage
and handwriting quality vary by training data. The conversion below adapts
[the Epryx ONNX export](https://huggingface.co/Magn1mf/pp-ocrv6-small-htr-onnx)
to Butterfly's single-channel input and class scores per time step.

```sh
base=https://huggingface.co/Magn1mf/pp-ocrv6-small-htr-onnx/resolve/a1407c6f95a480177421d289d9d17df4f2e44d18
curl -fL "$base/htr-small-fp32.onnx" -o htr-small-fp32.onnx
curl -fL "$base/codec.json" -o codec.json
curl -fL "$base/LICENSE" -o LICENSE-kraken
dart run tool/pack_model.dart --kraken codec.json htr-small-fp32.onnx Multilingual.bfly LICENSE-kraken
```

The preset checks both input hashes and embeds the conversion notice.
The resulting package is about 12 MB.

## German handwriting

[DE·HTR v2 by naeyn](https://huggingface.co/naeyn/de-htr-web-v2) targets
modern German handwriting. Use the FP32 release. The smaller quantized model
requires an unsupported LSTM operator.

```sh
base=https://huggingface.co/naeyn/de-htr-web-v2/resolve/6241c1ff0fd42725e0dc46fcd3217469cac851bb
curl -fL "$base/config.json" -o config.json
curl -fL "$base/model-fp32.onnx" -o model-fp32.onnx
curl -fL "$base/NOTICE-training-data.md" -o NOTICE-training-data.md
curl -fL https://www.apache.org/licenses/LICENSE-2.0.txt -o LICENSE-de
dart run tool/pack_model.dart --de-htr-v2 config.json model-fp32.onnx German.bfly LICENSE-de NOTICE-training-data.md
```

The preset checks the published SHA-256 hashes of the weights and configuration
before converting the alphabet. The resulting package is about 37 MB.

## Other CTC line recognizers

```sh
dart run tool/pack_model.dart "My recognizer" model.json model.onnx MyModel.bfly LICENSE NOTICE
```

The two trailing arguments are optional paths to license and attribution files.
The output file must be new. Packaging checks manifest fields. Test a real line
on each target platform to verify operator support and transcription quality.

Butterfly accepts unencrypted ZIP entries stored directly or compressed with
Deflate. Both the package and the sum of its uncompressed entries must fit
within 128 MiB. Keep `maxWidth × vocabulary.length` at or below 8,388,608
float32 scores (32 MiB). For stroke models, `maxWidth` counts sampled points.
Use tensor-valued ONNX constants. The app checks the graph when importing and
loading a package, so a successful packaging command alone does not establish
compatibility or safety.

Use a self-contained ONNX graph with one float32 input `[1, 1, height, width]`
and one float32 output `[1, steps, classes]`. The input is a single grayscale
line, with a dynamic width rounded to a multiple of `widthMultiple`. Black starts
at 0 and white at 1. Inversion, when requested, precedes normalization using
`(pixel - mean) / std`. List every output class in index order, including the
CTC blank. Replace the illustrative alphabet below with the model's vocabulary.

```json
{
  "task": "handwriting",
  "format": "onnx",
  "profile": "ctc-line-v1",
  "vocabulary": ["", "a", "b", " "],
  "height": 64,
  "maxWidth": 1024,
  "widthMultiple": 4,
  "blankIndex": 0,
  "invert": false,
  "mean": 0,
  "std": 1,
  "languages": ["en"],
  "license": "Apache-2.0"
}
```
