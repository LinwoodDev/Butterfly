import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

abstract final class DeviceMemory {
  static int? _physicalRamMiB;

  /// Total RAM reported by the platform in MiB, or null if unavailable.
  /// Browsers may report an approximate value.
  static int? get physicalRamMiB => _physicalRamMiB;

  static int get automaticImageCacheMiB => imageCacheMiBForRam(physicalRamMiB);

  // Allow for reserved memory on 4, 6, 8, 12 and 16 GiB devices.
  @visibleForTesting
  static int imageCacheMiBForRam(int? ramMiB) => switch (ramMiB ?? 0) {
    >= (14 * 1024) => 512,
    >= (10 * 1024) => 384,
    >= (7 * 1024) => 256,
    >= (5 * 1024) => 192,
    _ => 128,
  };

  static bool isValidImageCacheMiB(int? size) =>
      size != null && size > 0 && size <= 0x7fffffff;

  static int imageCacheMiB([int? size]) =>
      isValidImageCacheMiB(size) ? size! : automaticImageCacheMiB;

  static int imageCacheBytes([int? sizeMiB]) =>
      imageCacheMiB(sizeMiB) * 1024 * 1024;

  static Future<void> initialize() async {
    try {
      final ram = await _readPhysicalRamMiB();
      _physicalRamMiB = ram != null && ram > 0 ? ram : null;
    } catch (_) {
      // Device information may be unavailable on restricted platforms.
      _physicalRamMiB = null;
    }
  }

  static Future<int?> _readPhysicalRamMiB() async {
    if (!kIsWeb && Platform.isLinux) {
      final info = await File('/proc/meminfo').readAsString();
      final match = RegExp(
        r'^MemTotal:\s+(\d+)\s+kB',
        multiLine: true,
      ).firstMatch(info);
      return match == null ? null : int.parse(match[1]!) ~/ 1024;
    }
    return switch (await DeviceInfoPlugin().deviceInfo) {
      AndroidDeviceInfo(:final physicalRamSize) => physicalRamSize,
      IosDeviceInfo(:final physicalRamSize) => physicalRamSize,
      MacOsDeviceInfo(:final memorySize) => memorySize ~/ (1 << 20),
      WindowsDeviceInfo(:final systemMemoryInMegabytes) =>
        systemMemoryInMegabytes,
      WebBrowserInfo(:final deviceMemory) =>
        (deviceMemory == null) ? null : (deviceMemory * 1024).round(),
      _ => null,
    };
  }
}
