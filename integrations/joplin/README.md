# Butterfly for Joplin

> **Status:** Integrations have moved to the dedicated
> [ButterflyIntegrations](https://github.com/LinwoodDev/ButterflyIntegrations)
> repository, where the canonical Joplin implementation is being developed in
> [LinwoodDev/ButterflyIntegrations#4](https://github.com/LinwoodDev/ButterflyIntegrations/pull/4).
> This copy is kept for reference — in particular its view-state persistence
> and unit tests — pending porting there, per maintainer feedback on
> [Butterfly#1401](https://github.com/LinwoodDev/Butterfly/pull/1401).

Draw on an endless canvas inside [Joplin](https://joplinapp.org/) using the
[Butterfly embed](https://docs.butterfly.linwood.dev/embed). Drawings belong
to notes: open a note, open the Butterfly editor, draw, and save. The drawing
is stored in the note as a portable `.bfly` file (a Joplin resource) together
with a rendered PNG preview that is linked from the note body, so the drawing
is visible in Joplin even without this plugin. Re-opening the note in the
editor loads the same document, including the saved camera view.

## Usage

1. Open a note in Joplin.
2. Run "Open Butterfly editor" from the note editor toolbar or the Note menu.
   A panel opens with the Butterfly embed.
3. Draw, then press "Save to note" (or the embed's own save/exit buttons).
   The note gains a section like this:

   ```markdown
   ## Butterfly drawing

   ![Butterfly drawing](:/<png-resource-id>)
   [Butterfly drawing (.bfly)](:/<bfly-resource-id>)
   ```

4. "New blank" starts over with an empty canvas for the current note.
   "Export PNG" downloads a PNG of the current view.

Switching to another note while the panel is open loads that note's drawing.
Unsaved changes to the previous note's drawing are saved automatically first.

## Settings

Under Joplin's plugin settings ("Butterfly") you can point the plugin at a
self-hosted Butterfly web app by changing "Butterfly embed URL". The default
is `https://web.butterfly.linwood.dev/embed`. The plugin adds the embed
options `save=true`, `editable=true`, `fullScreen=layoutOnly` and
`language=user` (unless already present in your URL) plus a display-only
`fileName` taken from the note title.

## How it works

- `src/index.ts` (plugin process) registers the panel, the "Open Butterfly
  editor" command, a toolbar button, a Note menu item and the settings. It
  owns notes and resources: when the panel asks it to save, it creates or
  updates the `.bfly` and PNG resources, remembers them (and the camera
  view) in the note's synced user data under `butterfly.drawing`, and links
  them from the note body.
- `src/panel.ts` (panel webview script) hosts the embed iframe and bridges
  the two message channels: Joplin's `webviewApi` on one side and the
  embed's `postMessage` protocol on the other. It only accepts embed
  messages from the iframe and from the configured embed origin.
- `src/butterfly.ts` contains the shared, Joplin-independent helpers
  (embed URL building, Base64 conversion, embed payload decoding and the
  note-body section handling). It is covered by unit tests in `test/`.

An internet connection is needed while the editor is open, because the
Butterfly app itself is loaded from the embed URL. The saved `.bfly` file
and its PNG preview are ordinary Joplin resources and sync with the note.

## Development

Requires Node.js. From this directory:

```bash
npm install
npm test     # unit tests for src/butterfly.ts
npm run dist # builds dist/ and publish/dev.linwood.butterfly.joplin.jpl
```

`npm install` also runs the build once because the generated
`package.json` uses a `prepare` script, like other Joplin plugins scaffolded
with `generator-joplin`.

To try the plugin, point Joplin's development plugin setting at this
directory (Configuration > Plugins > Development plugins), or install the
`.jpl` file from `publish/` manually. This project was scaffolded with the
files from Joplin's `generator-joplin` template (`api/`, `webpack.config.js`,
`script/publish/`); run `npm run update` to refresh them.

## Limitations

- One drawing per note. Saving again replaces the previous `.bfly`/PNG
  resources (keeping their resource IDs).
- Editing requires the desktop app (the panel webview and filesystem access
  for resources). The saved PNG preview and `.bfly` attachment are visible
  on every platform.
- Document bytes travel between the panel and the plugin process as Base64
  text, which is fine for typical drawings but adds overhead for very large
  documents.
