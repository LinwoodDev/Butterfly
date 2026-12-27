part of 'recognition.dart';

final _slot = _RecognitionSlot();

class _RecognitionCancelled extends StateError {
  _RecognitionCancelled() : super('Recognition cancelled');
}

/// Serialize worker lifetimes across open documents. A background job yields
/// after each line, so a selection never waits behind the rest of a page.
class _RecognitionSlot {
  final _manual = Queue<Completer<void>>();
  final _background = Queue<Completer<void>>();
  bool _busy = false;
  Timer? _idle;
  _Session? _session;
  BackgroundRecognition? _owner;

  Future<T> run<T>(Future<T> Function() task, {bool manual = false}) async {
    if (_busy) {
      final ready = Completer<void>();
      (manual ? _manual : _background).addLast(ready);
      await ready.future;
    }
    _busy = true;
    _idle?.cancel();
    try {
      if (manual) await _discard();
      return await task();
    } on _RecognitionCancelled {
      // Generation checks run between operations. The shared worker is
      // healthy and may still be serving another pen or indexer.
      rethrow;
    } catch (_) {
      // A timed-out call may still be running. Never reuse that worker.
      await _discard();
      rethrow;
    } finally {
      final next = _manual.isNotEmpty ? _manual : _background;
      if (next.isNotEmpty) {
        next.removeFirst().complete();
      } else {
        _busy = false;
        if (_session != null) {
          _idle = Timer(const Duration(seconds: 10), _discard);
        }
      }
    }
  }

  Future<_Session> load(BackgroundRecognition owner, String id) async {
    if (_session?.id != id) {
      await _discard();
      final model = await owner._store.load(id).timeout(_timeLimit);
      _session = _Session(id, model);
    }
    _owner = owner;
    return _session!;
  }

  void release(BackgroundRecognition owner) {
    if (_owner != owner || _busy) return;
    _idle?.cancel();
    unawaited(_discard());
  }

  Future<void> _discard() async {
    final runtime = _session?.runtime;
    _session = null;
    _owner = null;
    await runtime?.close();
  }
}

class _Session {
  final String id;
  final HandwritingModel profile;
  Uint8List? _weights;
  RecognitionRuntime? runtime;

  _Session(this.id, LoadedModel model)
    : profile = model.profile,
      _weights = model.weights;

  Future<RecognitionRuntime> open() async {
    final active = runtime;
    if (active != null) return active;
    // The browser may transfer ownership, detaching this buffer. To reopen
    // after eviction we always retrieve fresh bytes from the local store.
    final weights = _weights!;
    _weights = null;
    return runtime = await openRecognitionRuntime(profile.format, weights);
  }
}
