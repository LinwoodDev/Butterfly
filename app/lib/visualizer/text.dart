import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_leap/material_leap.dart';

import '../services/font.dart';

/// Follow the first strong character, leaving empty fields and numbers to
/// the surrounding interface.
TextDirection? textDirectionFor(String value) {
  if (Bidi.startsWithRtl(value)) return .rtl;
  if (Bidi.startsWithLtr(value)) return .ltr;
  return null;
}

String _fontFamilyToCss(String family) => "'${family.replaceAll("'", "\\'")}'";

String _fontFamiliesToCss(String family, List<String> fallback) => [
  ...[family, ...fallback].map(_fontFamilyToCss),
  'sans-serif',
].join(', ');

extension HorizontalTextAlignmentFlutterConverter on text.HorizontalAlignment {
  TextAlign toFlutter() => switch (this) {
    text.HorizontalAlignment.left => TextAlign.left,
    text.HorizontalAlignment.right => TextAlign.right,
    text.HorizontalAlignment.center => TextAlign.center,
    text.HorizontalAlignment.justify => TextAlign.justify,
  };
}

extension TextDecorationStyleFlutterConverter on text.TextDecorationStyle {
  TextDecorationStyle toFlutter() => switch (this) {
    text.TextDecorationStyle.solid => TextDecorationStyle.solid,
    text.TextDecorationStyle.double => TextDecorationStyle.double,
    text.TextDecorationStyle.dotted => TextDecorationStyle.dotted,
    text.TextDecorationStyle.dashed => TextDecorationStyle.dashed,
    text.TextDecorationStyle.wavy => TextDecorationStyle.wavy,
  };

  String toCss() => name;
}

extension DefinedSpanPropertyFlutterConverter on text.DefinedSpanProperty {
  String getFontFamily([
    text.DefinedParagraphProperty? parent,
    String defaultFamily = kDefaultFontFamily,
  ]) => fontFamily ?? parent?.span.fontFamily ?? defaultFamily;

  List<String> getFontFamilyFallback([
    text.DefinedParagraphProperty? parent,
    List<String> defaultFallback = const [],
  ]) =>
      fontFamilyFallback ?? parent?.span.fontFamilyFallback ?? defaultFallback;

  TextStyle toFlutter([
    text.DefinedParagraphProperty? parent,
    SRGBColor? foreground,
    String fontFamily = kDefaultFontFamily,
    List<String> fontFamilyFallback = const [],
  ]) {
    return TextStyle(
      fontSize: getSize(parent),
      color: getColor(parent, foreground).toColor(),
      fontFamily: getFontFamily(parent, fontFamily),
      fontFamilyFallback: getFontFamilyFallback(parent, fontFamilyFallback),
      fontStyle: getItalic(parent) ? FontStyle.italic : FontStyle.normal,
      fontWeight: FontWeight.values[getFontWeight(parent)],
      letterSpacing: getLetterSpacing(parent),
      decorationColor: getDecorationColor(parent).toColor(),
      decorationStyle: getDecorationStyle(parent).toFlutter(),
      decorationThickness: getDecorationThickness(parent),
      decoration: TextDecoration.combine([
        if (getUnderline(parent)) TextDecoration.underline,
        if (getLineThrough(parent)) TextDecoration.lineThrough,
        if (getOverline(parent)) TextDecoration.overline,
      ]),
      backgroundColor: getBackgroundColor(parent).toColor(),
    );
  }

  String toCss([
    text.DefinedParagraphProperty? parent,
    String fontFamily = kDefaultFontFamily,
    List<String> fontFamilyFallback = const [],
    double scale = 1,
  ]) {
    final decorations = [
      if (getUnderline(parent)) 'underline',
      if (getLineThrough(parent)) 'line-through',
      if (getOverline(parent)) 'overline',
    ];
    return """
      font-family: ${_fontFamiliesToCss(getFontFamily(parent, fontFamily), getFontFamilyFallback(parent, fontFamilyFallback))};
      font-weight: ${(getFontWeight(parent) + 1) * 100};
      font-style: ${getItalic(parent) ? 'italic' : 'normal'};
      font-size: ${getSize(parent) * scale}px;
      color: ${getColor(parent).toHexString()};
      letter-spacing: ${getLetterSpacing(parent)}px;
      text-decoration-color: ${getDecorationColor(parent).toHexString()};
      text-decoration-style: ${getDecorationStyle(parent).toCss()};
      text-decoration-thickness: ${getDecorationThickness(parent)}px;
      text-decoration-line: ${decorations.isEmpty ? 'none' : decorations.join(' ')};
      background-color: ${getBackgroundColor(parent).toHexString()};
""";
  }
}

extension DefinedParagraphPropertyVisualizer on text.DefinedParagraphProperty {
  String toCss([
    String fontFamily = kDefaultFontFamily,
    List<String> fontFamilyFallback = const [],
  ]) =>
      """
${span.toCss(this, fontFamily, fontFamilyFallback)}
text-align: ${alignment.toFlutter().toString().split('.').last};
""";
}

const kStyleParagraphPrefix = 'paragraph-';
const kStyleSpanPrefix = 'span-';

extension StyleSheetVisualizer on text.TextStyleSheet {
  String toCss({
    String paragraphPrefix = kStyleParagraphPrefix,
    String spanPrefix = kStyleSpanPrefix,
  }) => [
    ...paragraphProperties.entries.map(
      (e) =>
          '$paragraphPrefix${e.key}{\n${e.value.toCss(fontFamily, fontFamilyFallback)}}',
    ),
    ...spanProperties.entries.map(
      (e) =>
          '$spanPrefix${e.key}{\n${e.value.toCss(null, fontFamily, fontFamilyFallback)}}',
    ),
  ].join('\n');
}

extension TextDecorationStyleVisualizer on text.TextDecorationStyle {
  String getLocalizedName(BuildContext context) => switch (this) {
    text.TextDecorationStyle.solid => AppLocalizations.of(context).solid,
    text.TextDecorationStyle.double => AppLocalizations.of(context).double,
    text.TextDecorationStyle.dotted => AppLocalizations.of(context).dotted,
    text.TextDecorationStyle.dashed => AppLocalizations.of(context).dashed,
    text.TextDecorationStyle.wavy => AppLocalizations.of(context).wavy,
  };
}
