import 'dart:async';
import 'dart:ui';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/foundation.dart';
import 'package:lw_handwriting/lw_handwriting.dart';

import 'search_cache.dart';
import 'search_lines.dart';
import 'search_preferences.dart';
import 'store.dart';

class const IndexedLine({
  required final String page,
  required final String text,
  required final Rect bounds,
  required final List<String> elementIds,
}) {}

/// One index per open editor. Only fingerprints and transcripts are cached.
/// Page membership, positions and stroke IDs always come from the live note.
class HandwritingIndex extends ChangeNotifier {
  final RecognitionModelStore _store;
  final HandwritingCache _cache;
  final SearchPreferences _preferences;
  final BackgroundRecognition _recognition;
  final Duration editDelay;
  final Rect? Function()? viewport;
  final bool Function()? inputActive;

  factory HandwritingIndex({
    RecognitionModelStore? store,
    HandwritingCache? cache,
    SearchPreferences? preferences,
    BackgroundRecognition? recognition,
    Duration editDelay = const Duration(seconds: 3),
    Rect? Function()? viewport,
    bool Function()? inputActive,
  }) {
    store ??= RecognitionModelStore();
    return HandwritingIndex._(
      store,
      cache ?? HandwritingCache.instance,
      preferences ?? SearchPreferences.instance,
      recognition ?? BackgroundRecognition(store.load),
      editDelay,
      viewport,
      inputActive,
    );
  }

  HandwritingIndex._(
    this._store,
    this._cache,
    this._preferences,
    this._recognition,
    this.editDelay,
    this.viewport,
    this.inputActive,
  ) {
    _mode = _preferences.value.mode;
    _preferences.addListener(_optionsChanged);
    _cache.generation.addListener(_cleared);
    RecognitionModelStore.changes.addListener(_modelsChanged);
  }

  final highlightNotifier = ValueNotifier<({String page, List<Rect> bounds})?>(
    null,
  );
  Timer? _highlightTimer, _timer;
  final _pages = <String, List<IndexedLine>>{};
  final _hashes = <String, Set<String>>{};
  final _texts = <String, String>{};
  final _done = <String>{};
  List<IndexedLine> get lines => [for (final page in _pages.values) ...page];
  int get completed => _done.length;
  int total = 0;
  bool busy = false, failed = false, noModel = false;
  bool _active = false, _paused = false, _disposed = false;
  late IndexMode _mode;
  String? _documentId, _modelId;
  NoteData? _data;
  late DocumentPage _page;
  String _pageName = '';
  String? _currentId;
  Set<String> _hidden = const {};
  int _revision = 0;
  bool _encrypted = false;
  String? get _diskId => _encrypted ? null : _documentId;

  void clearHighlights() {
    _highlightTimer?.cancel();
    highlightNotifier.value = null;
  }

  void highlightAll(String page, List<Rect> bounds) {
    _highlightTimer?.cancel();
    highlightNotifier.value = (page: page, bounds: bounds);
    _highlightTimer = Timer(
      const Duration(seconds: 4),
      () => highlightNotifier.value = null,
    );
  }

  void update(
    NoteData data,
    DocumentPage page,
    String pageName, {
    String? documentId,
    Set<String> invisibleLayers = const {},
    bool encrypted = false,
  }) {
    if (_disposed) return;
    encrypted = encrypted || data.isEncrypted;
    final first = _data == null;
    final switched =
        first || _documentId != documentId || _encrypted != encrypted;
    final pageChanged = first || _pageName != pageName;
    final archiveChanged = !identical(_data, data);
    if (!switched &&
        !pageChanged &&
        !archiveChanged &&
        identical(_page, page) &&
        setEquals(_hidden, invisibleLayers)) {
      return;
    }
    if (switched && encrypted) {
      // Also handle a note encrypted outside this editor since its last visit.
      if (_diskId != null && _diskId != documentId) unawaited(_purge(_diskId!));
      if (documentId != null) unawaited(_purge(documentId));
    }
    // Search sets the highlight before navigating to the target page.
    if (!first &&
        (switched ||
            (pageChanged && highlightNotifier.value?.page != pageName))) {
      clearHighlights();
    }
    _data = data;
    _page = page;
    _pageName = pageName;
    if (pageChanged || archiveChanged) _currentId = null;
    _hidden = invisibleLayers;
    _encrypted = encrypted;
    _documentId = documentId;
    if (switched || archiveChanged || pageChanged) {
      _resetPages();
    } else {
      _pages.remove(_currentId);
      _hashes.remove(_currentId);
      _done.remove(_currentId);
    }
    if (switched) {
      if (!first) _stop();
      _texts.clear();
      _modelId = null;
      _activate();
    } else if (_active && !noModel) {
      _schedule(pageChanged ? Duration.zero : editDelay);
    }
  }

  Future<void> _purge(String id) async {
    try {
      // The marker can be evicted separately or its write can fail after
      // the transcript was saved. Purge all snapshots in either case.
      await _cache.removeDocument(id);
    } catch (_) {
      if (!_disposed) {
        failed = true;
        notifyListeners();
      }
    }
  }

  void _activate() {
    if (_mode == IndexMode.disabled || _paused || _data == null) return;
    if (_active || _mode == IndexMode.automatic) {
      request(retry: true);
      return;
    }
    final id = _diskId;
    if (id == null) return;
    final revision = _revision;
    _cache.hasDocument(id).then((known) {
      if (known && !_disposed && revision == _revision && _diskId == id) {
        request();
      }
    });
  }

  void request({bool retry = false}) {
    if (_disposed ||
        _data == null ||
        _mode == IndexMode.disabled ||
        (_active && !retry)) {
      return;
    }
    _active = true;
    if (retry && failed) _resetPages();
    _schedule(Duration.zero);
  }

  void _optionsChanged() {
    if (_mode == _preferences.value.mode) return;
    _mode = _preferences.value.mode;
    if (_mode == IndexMode.disabled) {
      _cleared();
    } else {
      _activate();
    }
  }

  void _resetPages() {
    _done.clear();
    _pages.clear();
    _hashes.clear();
    total = 0;
  }

  void _cleared() {
    _active = false;
    _stop();
    _resetPages();
    _texts.clear();
    _modelId = null;
    failed = noModel = false;
    clearHighlights();
    notifyListeners();
  }

  void _modelsChanged() {
    if (!_active) return;
    _recognition.close();
    _resetPages();
    _texts.clear();
    _modelId = null;
    _schedule(Duration.zero);
  }

  void setPaused(bool paused) {
    if (_paused == paused || _disposed) return;
    _paused = paused;
    if (paused) {
      _saveProgress();
      _stop();
    } else {
      _activate();
    }
  }

  // Persist partial progress on pause/close. Positions are always rebuilt
  // from current ink, so an incomplete pass can never expose stale hits.
  void _saveProgress() {
    final id = _diskId;
    final model = _modelId;
    if (busy && id != null && model != null && _texts.isNotEmpty) {
      unawaited(_cache.write(id, model, Map.of(_texts)));
    }
  }

  void _stop() {
    _revision++;
    _timer?.cancel();
    _recognition.close();
    busy = false;
  }

  void _schedule(Duration delay) {
    final revision = ++_revision;
    _timer?.cancel();
    if (_paused) return;
    busy = true;
    failed = noModel = false;
    _timer = Timer(delay, () => _run(revision));
    // A search may start from SearchAnchor's suggestions builder.
    scheduleMicrotask(() {
      if (_revision == revision) notifyListeners();
    });
  }

  bool _interrupted(int revision) {
    if (_revision != revision) return true;
    if (inputActive?.call() == true) {
      _schedule(editDelay);
      return true;
    }
    return false;
  }

  Future<void> _run(int revision) async {
    final data = _data!;
    final id = _diskId;
    final generation = _cache.generation.value;
    try {
      if (_interrupted(revision)) return;
      final model = (await _store.list()).firstOrNull;
      if (_interrupted(revision)) return;
      if (model == null) {
        noModel = true;
        return;
      }
      final current = _currentId ??= data.resolvePageId(_pageName) ?? _pageName;
      final pages = data.getPages(true);
      if (!pages.contains(current)) pages.add(current);
      final center = pages.indexOf(current);
      final order = [
        current,
        for (var distance = 1; distance < pages.length; distance++) ...[
          if (center - distance >= 0) pages[center - distance],
          if (center + distance < pages.length) pages[center + distance],
        ],
      ];
      total = order.length;
      notifyListeners();
      if (_modelId != model.id) {
        final cached = id == null ? null : await _cache.read(id, model.id);
        if (_interrupted(revision)) return;
        if (cached == null && id != null) {
          await _cache.write(id, model.id, const {}, generation: generation);
          if (_interrupted(revision)) return;
        }
        _modelId = model.id;
        _texts
          ..clear()
          ..addAll(cached ?? const {});
      }
      // A warm cache only needs the profile name, not the model weights.
      // Older installations lack the profile in their small metadata index.
      var profile = model.profile;
      var prepared = false;
      final yieldClock = Stopwatch()..start();
      for (final name in order) {
        if (_done.contains(name)) continue;
        if (_interrupted(revision)) return;
        final page = name == current ? _page : data.getPage(name);
        if (page == null) {
          failed = true;
          continue;
        }
        final results = _pages[name] = [];
        final hashes = _hashes[name] = {};
        if (page.content.any((e) => e is PenElement)) {
          if (profile == null) {
            profile = (await _recognition.prepare(model.id)).profile;
            prepared = true;
          }
          if (_interrupted(revision)) return;
          final area = name == current ? viewport?.call() : null;
          final candidates = searchInkLines(
            page,
            profile,
            invisibleLayers: name == current ? _hidden : const {},
          ).toList();
          final prioritized = area == null
              ? candidates
              : [
                  ...candidates.where((l) => area.overlaps(l.bounds)),
                  ...candidates.where((l) => !area.overlaps(l.bounds)),
                ];
          for (final line in prioritized) {
            if (_interrupted(revision)) return;
            final hash = line.hash;
            hashes.add(hash);
            var text = _texts[hash];
            if (text == null) {
              if (!prepared) {
                final loaded = await _recognition.prepare(model.id);
                if (_interrupted(revision)) return;
                if (loaded.profile != profile) {
                  throw const FormatException('Inconsistent model profile');
                }
                prepared = true;
              }
              try {
                text = await _recognition.recognize(line.ink);
              } on FormatException {
                if (_revision != revision) return;
                failed = true;
                continue;
              }
              if (_revision != revision) return;
              _texts[hash] = text;
            }
            if (text.isNotEmpty) {
              results.add(
                IndexedLine(
                  page: name,
                  text: text,
                  bounds: line.bounds,
                  elementIds: line.elementIds,
                ),
              );
            }
            if (yieldClock.elapsedMilliseconds >= 16) {
              notifyListeners();
              await Future<void>.delayed(Duration.zero);
              if (_revision != revision) return;
              yieldClock.reset();
            }
          }
        }
        _done.add(name);
        if (name == current || yieldClock.elapsedMilliseconds >= 16) {
          notifyListeners();
          await Future<void>.delayed(Duration.zero);
          yieldClock.reset();
        }
      }
      if (_revision != revision) return;
      final live = _hashes.values.expand((e) => e).toSet();
      _texts.removeWhere((hash, _) => !live.contains(hash));
      if (id != null) {
        await _cache.write(
          id,
          model.id,
          Map.of(_texts),
          generation: generation,
        );
      }
    } catch (_) {
      if (_revision == revision) failed = true;
    } finally {
      if (_revision == revision) {
        busy = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _saveProgress();
    _disposed = true;
    _stop();
    _preferences.removeListener(_optionsChanged);
    _cache.generation.removeListener(_cleared);
    RecognitionModelStore.changes.removeListener(_modelsChanged);
    _highlightTimer?.cancel();
    highlightNotifier.dispose();
    super.dispose();
  }
}
