# Historical Butterfly fixtures

The files below were written by the Dart models and serializers from the indicated revisions of this repository. The tests keep their original bytes so changes to the current writer cannot silently change the migration inputs.

| File | API source revision | Writer |
| --- | --- | --- |
| `document_v7.bfly`, `template_v7.bfly`, `pack_v7.bfly` | `65115dd13` | `NoteData.save()` as JSON |
| `document_v8.bfly` | `44a0c4dc5` | `NoteData.save()` as ZIP |
| `document_v9.bfly` | `v2.0.0-beta.7` | `NoteData.save()` as ZIP |
| `document_v10.bfly` | `v2.0.3` | `NoteData.save()` as ZIP |
| `document_v11.bfly` | `v2.3.4` | `NoteData.exportAsBytes()` |
| `document_v12.bfly` | `v2.4.4` | `NoteData.exportAsBytes()` |
| `document_v13.bfly` | `v2.6.5` | `NoteData.exportAsBytes()` |

Each document contains a text element, a two-point stroke, label and pen tools, and a Print export preset. From v8 onward the page also contains Markdown. The v11 document embeds the Core pack with its Material style and uses a filled stroke.

The v7 generated JSON writer omits `fileVersion` despite the API declaring version 7. The template wraps the same document under the Archive directory. The pack contains the Material style.

For password tests, `historical_test.dart` encrypts the original ZIP entries before opening them. The v7 JSON writer had no ZIP container, so its test adds a password when saving the migrated document.

The older fixture named `document_v1.bfly` declares file version 6. Its filename predates this series.
