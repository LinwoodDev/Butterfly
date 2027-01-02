import 'dart:typed_data';

import 'package:image/image.dart' as img;

enum ExportFormat {
  png('image/png', 'public.png'),
  jpg('image/jpeg', 'public.jpeg'),
  webp('image/webp', 'org.webmproject.webp'),
  svg('image/svg+xml', 'public.svg-image'),
  pdf('application/pdf', 'com.adobe.pdf'),
  tiff('image/tiff', 'public.tiff'),
  gif('image/gif', 'com.compuserve.gif'),
  bmp('image/bmp', 'com.microsoft.bmp'),
  tga('image/x-tga', 'com.truevision.tga-image'),
  ico('image/vnd.microsoft.icon', 'com.microsoft.ico'),
  cur('image/x-icon', 'com.microsoft.cur'),
  pvr('image/x-pvr', 'public.data');

  const ExportFormat(this.mimeType, this.uniformTypeIdentifier);
  final String mimeType, uniformTypeIdentifier;
  String get label => this == webp ? 'WebP' : name.toUpperCase();

  static ExportFormat fromImage(Uint8List bytes) =>
      switch (img.findDecoderForData(bytes)?.format) {
        img.ImageFormat.jpg => .jpg,
        img.ImageFormat.gif => .gif,
        img.ImageFormat.webp => .webp,
        img.ImageFormat.bmp => .bmp,
        img.ImageFormat.ico => .ico,
        img.ImageFormat.tiff => .tiff,
        img.ImageFormat.tga => .tga,
        img.ImageFormat.pvr => .pvr,
        _ => .png,
      };
}
