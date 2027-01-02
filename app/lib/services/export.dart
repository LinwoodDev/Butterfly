import 'dart:convert';
import 'dart:typed_data';

import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/helpers/element.dart';
import 'package:butterfly/models/export_format.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:lw_sysapi/lw_sysapi.dart';

class ExportService(final BuildContext context, [final DocumentBloc? bloc]) {
  DocumentLoadSuccess? _getState() => bloc?.state is DocumentLoadSuccess
      ? (bloc?.state as DocumentLoadSuccess)
      : null;
  NoteData? _getDocument() => _getState()?.data;
  EditorController? get editorController => bloc?.editorController;

  bool isExportable(PadElement element) =>
      element is ImageElement ||
      element is SvgElement ||
      element is MarkdownElement;

  Future<void> export(PadElement element) async {
    final data = await getData(element);
    if (data == null) return;
    final format = switch (element) {
      ImageElement() => ExportFormat.fromImage(data),
      SvgElement() => ExportFormat.svg,
      _ => null,
    };
    return exportFile(
      context: context,
      bytes: data,
      fileExtension: format?.name ?? 'md',
      mimeType: format?.mimeType ?? 'text/markdown',
      uniformTypeIdentifier:
          format?.uniformTypeIdentifier ?? 'public.plain-text',
      fileName: 'output',
      label: AppLocalizations.of(context).export,
    );
  }

  Future<Uint8List?> getData(PadElement element) async {
    final document = _getDocument();
    if (document == null) return null;
    Uint8List? fromString(String? value) => utf8.encode(value ?? '');
    return switch (element) {
      ImageElement e => e.getData(document),
      SvgElement e => e.getData(document),
      MarkdownElement e => fromString(e.text),
      _ => null,
    };
  }
}
