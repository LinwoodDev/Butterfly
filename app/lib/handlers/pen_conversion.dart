import 'dart:async';

import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/dialogs/recognition/models.dart';
import 'package:butterfly/dialogs/recognition/pen_review.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/recognition/edit.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/services/recognition/recognition.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';

typedef _Scope = (String, String, String);
_Scope _scope(DocumentLoadSuccess state) =>
    (state.pageName, state.currentLayer, state.currentCollection);

/// Only strokes written with this pen since the last completed pause.
class PenConversion {
  final RecognitionModelStore _store;
  final BackgroundRecognition _recognition;
  final _pending = <PenElement>[];
  _Scope? _target;
  Timer? _timer;
  int _revision = 0;

  PenConversion(this._store, {BackgroundRecognition? recognition})
    : _recognition = recognition ?? BackgroundRecognition(_store);

  // The next pen-up must include earlier strokes even if inference has begun.
  void pause() {
    _timer?.cancel();
    _timer = null;
    _revision++;
  }

  void cancel() {
    pause();
    _target = null;
    _pending.clear();
    _recognition.close();
  }

  void documentUpdated(DocumentLoadSuccess state) {
    if (_target != null && _scope(state) != _target) cancel();
  }

  void submit(
    BuildContext context,
    DocumentBloc bloc,
    List<PenElement> strokes,
    HandwritingConversion options, {
    bool drawing = false,
  }) {
    final state = bloc.state;
    if (state is! DocumentLoadSuccess) return cancel();
    documentUpdated(state);
    pause();
    _pending.addAll(strokes);
    if (_pending.isEmpty) return;
    _target = _scope(state);
    if (drawing) return;
    final revision = _revision;
    _timer = Timer(
      Duration(milliseconds: (options.delay * 1000).round()),
      () => _convert(context, bloc, options, revision),
    );
  }

  Future<void> _convert(
    BuildContext context,
    DocumentBloc bloc,
    HandwritingConversion options,
    int revision,
  ) async {
    final version = RecognitionModelStore.changes.value;
    bool current() {
      if (revision != _revision ||
          bloc.isClosed ||
          version != RecognitionModelStore.changes.value) {
        return false;
      }
      final state = bloc.state;
      return state is DocumentLoadSuccess && _scope(state) == _target;
    }

    try {
      if (!current() || !context.mounted) return;
      final models = await _store.list();
      if (!current() || !context.mounted) return;
      final id = options.modelId;
      final model = id == null
          ? models.firstOrNull
          : models.where((model) => model.id == id).firstOrNull;
      if (model == null) {
        final loc = AppLocalizations.of(context);
        _notify(
          context,
          id == null ? loc.noHandwritingModel : loc.missingHandwritingModel,
          manage: true,
        );
        return;
      }
      final layer = _target!.$2;
      final ink = InkSelection(_pending.map((e) => PenRenderer(e, layer)));
      if (ink.strokes.isEmpty) return;
      await _recognition.prepare(model.id);
      var texts = <String>[];
      for (final line in ink.lines) {
        if (!current() || !context.mounted) return;
        texts.add(await _recognition.recognize(line));
      }
      if (!current() ||
          !context.mounted ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      if (texts.every((text) => text.trim().isEmpty)) {
        _notify(context, AppLocalizations.of(context).noTextRecognized);
        return;
      }
      if (options.confirm) {
        final reviewed = await reviewPenHandwriting(context, ink, texts);
        if (reviewed == null || !current() || !context.mounted) return;
        texts = reviewed;
      }
      final edit = penRecognitionEdit(
        bloc.state as DocumentLoadSuccess,
        ink,
        texts,
        options,
        layer,
      );
      if (edit != null) bloc.add(edit);
    } catch (error, stack) {
      if (!current() || !context.mounted) return;
      debugPrint('Pen recognition failed: $error\n$stack');
      _notify(context, AppLocalizations.of(context).penConversionFailed);
    } finally {
      if (revision == _revision) {
        _pending.clear();
        _target = null;
      }
    }
  }

  void _notify(BuildContext context, String message, {bool manage = false}) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: manage
              ? SnackBarAction(
                  label: AppLocalizations.of(context).manageModels,
                  onPressed: () {
                    if (context.mounted) showRecognitionModelsDialog(context);
                  },
                )
              : null,
        ),
      );
  }
}
