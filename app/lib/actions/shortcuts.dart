import 'package:butterfly/actions/label.dart';
import 'package:butterfly/actions/next_page.dart';
import 'package:butterfly/actions/previous_page.dart';
import 'package:keybinder/keybinder.dart';
import 'package:butterfly/actions/background.dart';
import 'package:butterfly/actions/change_path.dart';
import 'package:butterfly/actions/change_tool.dart';
import 'package:butterfly/actions/context_menu.dart';
import 'package:butterfly/actions/exit.dart';
import 'package:butterfly/actions/export.dart';
import 'package:butterfly/actions/full_screen.dart';
import 'package:butterfly/actions/hide_ui.dart';
import 'package:butterfly/actions/image_export.dart';
import 'package:butterfly/actions/new.dart';
import 'package:butterfly/actions/next.dart';
import 'package:butterfly/actions/packs.dart';
import 'package:butterfly/actions/paste.dart';
import 'package:butterfly/actions/pdf_export.dart';
import 'package:butterfly/actions/previous.dart';
import 'package:butterfly/actions/redo.dart';
import 'package:butterfly/actions/rotate.dart';
import 'package:butterfly/actions/save.dart';
import 'package:butterfly/actions/select.dart';
import 'package:butterfly/actions/settings.dart';
import 'package:butterfly/actions/svg_export.dart';
import 'package:butterfly/actions/toggle_presentation.dart';
import 'package:butterfly/actions/undo.dart';
import 'package:butterfly/actions/zoom.dart';
import 'package:butterfly/widgets/search.dart';
import 'package:butterfly/services/keybinder_store.dart';

export 'package:butterfly/actions/background.dart';
export 'package:butterfly/actions/change_path.dart';
export 'package:butterfly/actions/change_tool.dart';
export 'package:butterfly/actions/context_menu.dart';
export 'package:butterfly/actions/exit.dart';
export 'package:butterfly/actions/export.dart';
export 'package:butterfly/actions/full_screen.dart';
export 'package:butterfly/actions/hide_ui.dart';
export 'package:butterfly/actions/image_export.dart';
export 'package:butterfly/actions/label.dart';
export 'package:butterfly/actions/new.dart';
export 'package:butterfly/actions/next.dart';
export 'package:butterfly/actions/next_page.dart';
export 'package:butterfly/actions/packs.dart';
export 'package:butterfly/actions/paste.dart';
export 'package:butterfly/actions/pdf_export.dart';
export 'package:butterfly/actions/previous.dart';
export 'package:butterfly/actions/previous_page.dart';
export 'package:butterfly/actions/redo.dart';
export 'package:butterfly/actions/rotate.dart';
export 'package:butterfly/actions/save.dart';
export 'package:butterfly/actions/select.dart';
export 'package:butterfly/actions/settings.dart';
export 'package:butterfly/actions/svg_export.dart';
export 'package:butterfly/actions/toggle_presentation.dart';
export 'package:butterfly/actions/undo.dart';
export 'package:butterfly/actions/zoom.dart';
export 'package:butterfly/widgets/search.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';

extension ShortcutDefinitionLocalization on ShortcutDefinition {
  String getLocalizedName(BuildContext context) {
    if (id.startsWith('tool_')) {
      final num = int.tryParse(id.split('_').last);
      if (num != null) {
        return AppLocalizations.of(context).toolNumber(num + 1);
      }
    }
    final loc = AppLocalizations.of(context);

    if (intent case LabelIntent(:final command)) {
      return switch (command) {
        .bold => loc.bold,
        .italic => loc.italic,
        .underline => loc.underline,
        .strikethrough => loc.strikethrough,
        .code => loc.code,
        .left => loc.left,
        .center => loc.center,
        .right => loc.right,
        .justify => loc.justify,
      };
    }
    return switch (this) {
      newShortcut => loc.newNote,
      newFromTemplateShortcut => loc.newFromTemplateShortcut,
      exportShortcut => loc.export,
      exportTextShortcut => loc.exportAsTextShortcut,
      imageExportShortcut => loc.exportAsImageShortcut,
      pdfExportShortcut => loc.exportAsPdfShortcut,
      svgExportShortcut => loc.exportAsSvgShortcut,
      packsShortcut => loc.packs,
      settingsShortcut => loc.settings,
      exitShortcut => loc.exit,
      searchShortcut => loc.search,
      undoShortcut => loc.undo,
      redoShortcut => loc.redo,
      backgroundShortcut => loc.background,
      saveShortcut => loc.save,
      changePathShortcut => loc.changePathShortcut,
      zoomInShortcut => loc.zoomIn,
      zoomOutShortcut => loc.zoomOut,
      resetZoomShortcut => loc.resetZoom,
      rotateLeftShortcut => loc.rotateLeft,
      rotateRightShortcut => loc.rotateRight,
      rotateDragShortcut => loc.rotateCanvasByDragging,
      fullScreenShortcut => loc.fullScreenShortcut,
      hideUIShortcut => loc.hideUI,
      nextShortcut => loc.nextSlide,
      previousShortcut => loc.previousSlide,
      nextPageShortcut => loc.nextPage,
      previousPageShortcut => loc.previousPage,
      togglePresentationShortcut => loc.pausePresentation,
      selectAllShortcut => loc.selectAll,
      pasteShortcut => loc.paste,
      contextMenuShortcut => loc.openContextMenu,
      _ => id,
    };
  }
}

final Keybinder keybinder = Keybinder(
  store: SharedPreferencesKeybinderStore(
    isDefault: (id) => sameShortcut(
      keybinder.getActivator(id),
      keybinder.getDefinition(id)!.defaultActivator,
    ),
  ),
  definitions: [
    undoShortcut,
    redoShortcut,
    newShortcut,
    newFromTemplateShortcut,
    backgroundShortcut,
    exitShortcut,
    fullScreenShortcut,
    hideUIShortcut,
    nextShortcut,
    previousShortcut,
    nextPageShortcut,
    previousPageShortcut,
    togglePresentationShortcut,
    selectAllShortcut,
    searchShortcut,
    exportShortcut,
    exportTextShortcut,
    imageExportShortcut,
    pdfExportShortcut,
    svgExportShortcut,
    settingsShortcut,
    changePathShortcut,
    saveShortcut,
    packsShortcut,
    zoomInShortcut,
    zoomOutShortcut,
    resetZoomShortcut,
    rotateLeftShortcut,
    rotateRightShortcut,
    rotateDragShortcut,
    pasteShortcut,
    contextMenuShortcut,
    ...changeToolShortcuts,
    ...labelShortcuts,
  ],
);

bool isTextEditingShortcut(Intent intent) =>
    intent is UndoIntent || intent is RedoIntent || intent is LabelIntent;

Map<ShortcutActivator, Intent> getEditorShortcuts() {
  final shortcuts = keybinder.getShortcuts([
    for (final definition in keybinder.definitions)
      if (!hasShortcutOverride(definition)) definition.id,
  ]);
  if (defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    for (final shortcut in labelShortcuts) {
      final binding = keybinder.getActivator(shortcut.id);
      if (binding is! SingleActivator ||
          !sameShortcut(binding, shortcut.defaultActivator)) {
        continue;
      }
      final alias = SingleActivator(
        binding.trigger,
        meta: true,
        shift: binding.shift,
        includeRepeats: false,
      );
      if (shortcutConflict(shortcut, alias) == null) {
        shortcuts[alias] = shortcut.intent;
      }
    }
  }
  return shortcuts;
}

// SingleActivator uses identity equality, including after loading preferences.
bool sameShortcut(ShortcutActivator a, ShortcutActivator b) =>
    a == b ||
    (a is SingleActivator &&
        b is SingleActivator &&
        a.trigger == b.trigger &&
        a.control == b.control &&
        a.meta == b.meta &&
        a.shift == b.shift &&
        a.alt == b.alt);

ShortcutDefinition? shortcutConflict(
  ShortcutDefinition shortcut,
  ShortcutActivator binding,
) {
  for (final other in keybinder.definitions) {
    if (other.id != shortcut.id &&
        sameShortcut(keybinder.getActivator(other.id), binding)) {
      return other;
    }
  }
  return null;
}

// A saved custom binding can predate a new default. Keep the custom action
// active until the user resolves the conflict in keyboard settings.
bool hasShortcutOverride(ShortcutDefinition shortcut) {
  final binding = keybinder.getActivator(shortcut.id);
  return sameShortcut(binding, shortcut.defaultActivator) &&
      shortcutConflict(shortcut, binding) != null;
}
