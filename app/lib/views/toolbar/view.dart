import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../floating_style.dart';

const kToolbarSmall = Size.fromHeight(48.0);
const kToolbarLarge = Size.fromHeight(75.0);

class ToolbarView extends StatefulWidget {
  final bool edgeAttached;

  const ToolbarView({super.key, this.edgeAttached = false});

  @override
  State<ToolbarView> createState() => _ToolbarViewState();
}

class _ToolbarViewState extends State<ToolbarView> {
  String? currentPalette;
  final GlobalKey _animatedKey = .new();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, ButterflySettings>(
      buildWhen: (previous, current) =>
          previous.toolbarPosition != current.toolbarPosition,
      builder: (context, state) {
        return Align(
          child: BlocBuilder<ToolCubit, ToolRuntimeState>(
            buildWhen: (previous, current) =>
                previous.temporaryToolbar != current.temporaryToolbar ||
                previous.toolbar != current.toolbar,
            builder: (context, toolState) {
              Widget? child;
              var height = 0.0;
              final toolbar = toolState.temporaryToolbar ?? toolState.toolbar;
              if (toolbar != null) {
                height = toolbar.preferredSize.height;
                child = toolbar;
              }
              return Card(
                margin: widget.edgeAttached
                    ? toolbar == null
                          ? EdgeInsets.zero
                          : const EdgeInsets.all(kFloatingEditorInset)
                    : null,
                shape: widget.edgeAttached ? kFloatingEditorShape : null,
                child: AnimatedContainer(
                  height: height,
                  key: _animatedKey,
                  curve: Curves.fastOutSlowIn,
                  duration: const Duration(milliseconds: 200),
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 100),
                    curve: Curves.fastOutSlowIn,
                    child: child,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
