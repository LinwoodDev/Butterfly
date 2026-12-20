import 'dart:math';
import 'dart:ui' as ui;

import 'package:butterfly/api/device_memory.dart';
import 'package:butterfly/services/logger.dart';
import 'package:butterfly/helpers/svg.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly/helpers/element.dart' as element_helper;
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pdfrx/pdfrx.dart';

Uint8List? _getDataFromSource((NoteData, String) message) =>
    element_helper.getDataFromSource(message.$1, message.$2);

typedef _ImageKey = (String, int?);

// Keep the decoded handle alive until every concurrent requester has cloned it.
class _ImageLoad(final Future<ui.Image?> result) {
  int readers = 0;
  bool cacheable = true;

  Future<void> waitForRelease() async {
    try {
      await result;
    } catch (_) {
      // The requester receives the decode error.
    }
  }
}

class AssetService {
  AssetService({int? maxImageCacheBytes})
    : _maxImageCacheBytes =
          maxImageCacheBytes ?? DeviceMemory.imageCacheBytes();

  int _maxImageCacheBytes;
  int get maxImageCacheBytes => _maxImageCacheBytes;

  void setImageCacheSizeMiB(int? size) {
    _maxImageCacheBytes = DeviceMemory.imageCacheBytes(size);
    _evictUntilFits(0);
  }

  final Map<_ImageKey, ui.Image> _images = {};
  final Map<_ImageKey, _ImageLoad> _loading = {};
  int _imageBytes = 0;

  @visibleForTesting
  int get cachedImageBytes => _imageBytes;

  final Map<String, Future<Uint8List?>> _dataCache = {};
  final Map<String, Future<PdfDocument?>> _pdfs = {};
  bool _disposed = false;

  Future<void> removeUnusedSources(DocumentPage page) async {
    final sources = page.sources;
    final unused = {
      ..._images.keys.map((key) => key.$1),
      ..._loading.keys.map((key) => key.$1),
      ..._dataCache.keys,
      ..._pdfs.keys,
    }.difference(sources);
    await Future.wait(unused.map(invalidate));
  }

  Future<ui.Image?> getImage(
    String path,
    NoteData document, {
    int? maxDimension,
  }) async {
    if (_disposed) return null;
    final key = (path, maxDimension);
    final cached = _images.remove(key);
    if (cached != null) {
      _images[key] = cached;
      return cached.clone();
    }

    final load = _loading[key] ??= _ImageLoad(
      _importImage(path, document, maxDimension),
    );
    load.readers++;
    ui.Image? image;
    try {
      image = await load.result;
      if (!identical(_loading[key], load)) return null;
      return image?.clone();
    } finally {
      if (--load.readers == 0) {
        final valid = identical(_loading[key], load);
        if (valid) _loading.remove(key);
        if (image != null) {
          if (valid && load.cacheable) {
            _cacheImage(key, image);
          } else {
            image.dispose();
          }
        }
      }
    }
  }

  void _cacheImage(_ImageKey key, ui.Image image) {
    if (image.sizeBytes > maxImageCacheBytes) {
      image.dispose();
      return;
    }
    _evictUntilFits(image.sizeBytes);
    _images[key] = image;
    _imageBytes += image.sizeBytes;
  }

  void _evictUntilFits(int incomingBytes) {
    while (_imageBytes + incomingBytes > maxImageCacheBytes) {
      _evict(_images.keys.first);
    }
  }

  void _evict(_ImageKey key) {
    final image = _images.remove(key)!;
    _imageBytes -= image.sizeBytes;
    image.dispose();
  }

  // Keep active renderers and in-flight reads usable during memory pressure.
  void trimMemory() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
    _imageBytes = 0;
    for (final load in _loading.values) {
      load.cacheable = false;
    }
    _dataCache.clear();
  }

  Future<ui.Image?> _importImage(
    String path,
    NoteData document,
    int? maxDimension,
  ) async {
    final data = await compute(_getDataFromSource, (document, path));
    if (data == null) return null;
    final isSvg = path.startsWith('data:')
        ? Uri.tryParse(path)?.data?.isMimeType('image/svg+xml') ?? false
        : path.toLowerCase().endsWith('.svg');
    if (isSvg) {
      return _importSvgImage(data);
    }
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(data),
      getTargetSize: (width, height) {
        if (maxDimension == null || max(width, height) <= maxDimension) {
          return const ui.TargetImageSize();
        }
        return width >= height
            ? ui.TargetImageSize(width: maxDimension)
            : ui.TargetImageSize(height: maxDimension);
      },
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  Future<ui.Image?> _importSvgImage(Uint8List data) async {
    final pictureInfo = await vg.loadPicture(
      SvgStringLoader(normalizeSvgBytes(data)),
      null,
      clipViewbox: false,
    );
    try {
      final width = max(1, pictureInfo.size.width.ceil());
      final height = max(1, pictureInfo.size.height.ceil());
      return await pictureInfo.picture.toImage(width, height);
    } finally {
      pictureInfo.picture.dispose();
    }
  }

  Future<void> invalidateImage(String path) async {
    for (final key in _images.keys.where((key) => key.$1 == path).toList()) {
      _evict(key);
    }
    final pending = _loading.keys.where((key) => key.$1 == path).toList();
    await Future.wait(
      pending.map((key) => _loading.remove(key)!.waitForRelease()),
    );
  }

  Future<Uint8List?> computeDataFromSource(String source, NoteData document) {
    if (_disposed) return Future.value(null);
    if (_dataCache.containsKey(source)) {
      return _dataCache[source]!;
    }
    late final Future<Uint8List?> data;
    data = element_helper
        .computeDataFromSource(document, source)
        .then(
          (bytes) {
            if (bytes == null && identical(_dataCache[source], data)) {
              _dataCache.remove(source);
            }
            return bytes;
          },
          onError: (Object error, StackTrace stackTrace) {
            if (identical(_dataCache[source], data)) _dataCache.remove(source);
            Error.throwWithStackTrace(error, stackTrace);
          },
        );
    _dataCache[source] = data;
    return data;
  }

  void invalidateData(String source) {
    _dataCache.remove(source);
  }

  Future<PdfDocument?> getPdfDocument(String source, NoteData document) async {
    if (_disposed) return null;
    final cached = _pdfs[source];
    if (cached != null) return cached;
    late final Future<PdfDocument?> future;
    future = _loadPdfDocument(source, document).then(
      (pdf) {
        if (pdf == null && identical(_pdfs[source], future)) {
          _pdfs.remove(source);
        }
        return pdf;
      },
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_pdfs[source], future)) _pdfs.remove(source);
        talker.error('Failed to load PDF document $source', error, stackTrace);
        return null;
      },
    );
    _pdfs[source] = future;
    return future;
  }

  Future<PdfDocument?> _loadPdfDocument(
    String source,
    NoteData document,
  ) async {
    final uri = Uri.tryParse(source);
    // Embedded PDFs can be much larger than other assets. Read their bytes
    // directly so neither the note archive nor the PDF is copied to an isolate.
    final data = uri != null && (!uri.hasScheme || uri.isScheme('file'))
        ? document.getAsset(uri.path)
        : await computeDataFromSource(source, document);
    if (data == null) return null;
    return PdfDocument.openData(data);
  }

  Future<void> invalidatePdfDocument(String source) async {
    final pdf = await _pdfs.remove(source);
    await pdf?.dispose();
  }

  Future<void> invalidate(String source) async {
    invalidateData(source);
    await Future.wait([invalidatePdfDocument(source), invalidateImage(source)]);
  }

  Future<void> dispose() async {
    _disposed = true;
    trimMemory();
    final pending = _loading.values.toList();
    _loading.clear();
    await Future.wait([
      ...pending.map((load) => load.waitForRelease()),
      ..._pdfs.keys.toList().map(invalidatePdfDocument),
    ]);
  }
}

extension on ui.Image {
  int get sizeBytes => width * height * 4;
}
