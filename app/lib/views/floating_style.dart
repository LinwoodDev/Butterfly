import 'dart:math';

import 'package:material_ui/material_ui.dart';

const kFloatingEditorInset = 6.0;
const kFloatingEditorRadius = Radius.circular(16);
const kFloatingEditorMaxTitleScale = 1.34;
const kFloatingEditorTitleVerticalInset = 2.0;
const kFloatingEditorShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(kFloatingEditorRadius),
);

double floatingEditorHeaderExtent(BuildContext context, double toolSize) {
  // Fit a normal-density name field and one caption line without reserving
  // large-text space at the default scale.
  final caption = TextTheme.of(context).bodySmall;
  final scaler = MediaQuery.textScalerOf(context)
      .clamp(maxScaleFactor: kFloatingEditorMaxTitleScale);
  final captionHeight =
      scaler.scale(caption?.fontSize ?? 12) * (caption?.height ?? 4 / 3);
  return max(
    toolSize + 4,
    kMinInteractiveDimension +
        captionHeight.ceilToDouble() +
        2 * kFloatingEditorTitleVerticalInset,
  );
}
