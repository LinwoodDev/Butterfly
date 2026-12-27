---
title: Settings
---

Open **Settings** with the gear button on the Home view or from the Butterfly menu in a document. Use the search field to find a setting by name. Many settings pages also have a reset action for returning that section to its defaults.

## General and Personalization

**General** shows the current version and links to release notes, support, source code, and project information. **Personalization** controls the app's theme, design, language, interface density, high contrast mode, and the native title bar where available.

Use **Copy system information** to copy the Butterfly version, available device and operating system details, and reported RAM. **Report a bug** lets you review these details and choose whether to include them in the GitHub form. The **Relevant log output** field includes system details, the current error and stack trace when available, and up to three warnings or errors from the last five minutes. Long entries are shortened. Remove private details from the preview before opening GitHub. The link sends the included details to Linwood and GitHub.

## Behaviors

Choose whether Butterfly saves automatically, saves after a delay, keeps a visible Save button, or requires manual saving. If you choose delayed autosave, set the delay here too. You can also choose what opens at startup and whether the app starts in full screen.

The **Document states** page under Behaviors controls which editor state Butterfly remembers between sessions. It can remember the current page, camera position, locks, selected tool, navigator, layers, and areas. These are view and editing preferences; they are separate from the document content itself.

**Automatic thumbnail framing** chooses how **Update thumbnail on close** captures the last active page. **Whole page content** is the default and fits all visible content into the thumbnail. Choose **Last viewport** to capture the view you left on screen. Automatic updates start enabled for newly created documents; manually capturing a thumbnail disables them for that document.

**Collaboration options** sets the default toolbar, page, area, cursor, and live preview behavior for new [collaboration sessions](../collaboration/#collaboration-options).

Other Behavior settings control canvas navigation, rendering, and how imported material is placed. For example, **Spread to pages** affects page based imports, while **Image scale** changes the size used for imported images.

### Image cache size

**Settings → Behaviors → Image cache size** limits how much memory Butterfly uses to cache images **per open document**. A larger cache can make scrolling through image-heavy notes smoother.

By default, **Automatic** chooses a limit based on the RAM your device reports. This can be slightly less than the advertised capacity.

| Typical device RAM | Reported RAM | Automatic limit per document |
| --- | --- | ---: |
| 4 GB or less | Below 5 GiB | 128 MiB |
| 6 GB | 5 to under 7 GiB | 192 MiB |
| 8 GB | 7 to under 10 GiB | 256 MiB |
| 12 GB | 10 to under 14 GiB | 384 MiB |
| 16 GB or more | 14 GiB or more | 512 MiB |

If Butterfly can't detect the device's RAM, it uses 128 MiB.

To set your own limit, drag the slider or enter an exact value in MiB. **Extended range** lets you drag to higher values without changing the current selection. Choose **Automatic** to restore the recommended limit, then select **Save**.

## Inputs and View {#inputs-and-view}

**Inputs** has separate Mouse, Touch, Keyboard, and Stylus pages. Assign tool activators and document actions, adjust input sensitivity, and use the pointer test to inspect input events. See [Shortcuts](../shortcuts/) and [Stylus support](../stylus-support/) for detailed controls.

**View** changes the layout of the editor: zoom controls, properties panel, toolbar position and size, navigation rail, and navigator previews. Its Home section controls file thumbnails and whether file extensions are shown. These settings affect the interface across documents; the [Utilities camera tab](../utilities/#camera) changes the view of the current document.

**Camera controls** can be **Temporary on mobile** (the default), **Hidden**, **Temporary**, or **Always**. Temporary controls appear when you zoom or rotate and fade out after five seconds of inactivity. They stay visible while you interact with the controls or edit a value. Temporary on mobile keeps the controls always visible on larger screens. Choose their position, layout, and rotation display separately in View.

## Data and Connections {#data-and-connections}

**Data** contains backup and data directory options, template and pack management, file export, and settings import, export, or reset. Before changing the data directory, see [Storage](../storage/#data-directory) for where Butterfly keeps documents and reusable assets.

**Connections** manages external storage on supported native platforms. Add a connection, choose the default connection, or open one to manage it. See [Remote storage](../storage/#remote) for the WebDAV setup steps and offline sync behavior. Connections are unavailable in the web app.

### Handwriting

Under **Data → Handwriting models**, import a Butterfly model (`.bfly`) from a
source you trust. [Compare handwriting models](/docs/v2/handwriting/#model-ranking)
to see how they performed in different languages. Models run locally and stay on
this device. Choose a default model for search or select a different model when
[recognizing a selection](../tools/select/#recognize-handwriting).

**Handwriting indexing** starts on demand when you first search handwriting in
a document. Choose **Automatic** to start when opening a document, or disable
indexing to skip handwriting in search.

Use the search options to control which differences count as spelling errors.

- Spelling variants match **cœur** with **coeur** and **Straße** with **Strasse**.
- **Ignore accents** matches **ano** with **año** even when fuzzy matching is off.
  This option is off by default.
- **Match similar spellings** can find **Stra.e** when searching for **Straße**.
  The percentage shows how closely the spellings match.

Butterfly caches recognized text locally for faster searches. Encrypted documents
use memory only. Disabling indexing stops recognition. To delete saved results,
choose **Clear handwriting search cache**.

## Experiments and Logs

**Experiments** contains optional features that may change, including [Collaboration](../collaboration/). **Logs** provides diagnostic information when you need to investigate a problem or report a bug.
