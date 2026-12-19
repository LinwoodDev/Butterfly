import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:keybinder/keybinder.dart';

enum LabelCommand {
  bold(LogicalKeyboardKey.keyB),
  italic(LogicalKeyboardKey.keyI),
  underline(LogicalKeyboardKey.keyU),
  strikethrough(LogicalKeyboardKey.keyX, shift: true),
  code(LogicalKeyboardKey.backquote),
  left(LogicalKeyboardKey.keyL),
  center(LogicalKeyboardKey.keyE),
  right(LogicalKeyboardKey.keyR),
  justify(LogicalKeyboardKey.keyJ);

  const LabelCommand(this.key, {this.shift = false});

  final LogicalKeyboardKey key;
  final bool shift;
}

class LabelIntent extends Intent {
  final LabelCommand command;

  const LabelIntent(this.command);
}

final labelShortcuts = [
  for (final command in LabelCommand.values)
    ShortcutDefinition(
      id: 'label_${command.name}',
      intent: LabelIntent(command),
      defaultActivator: SingleActivator(
        command.key,
        control: true,
        shift: command.shift,
        includeRepeats: false,
      ),
    ),
];
