import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as html;

import 'action.dart';

@JS('pushMessage')
external set _pushMessage(JSFunction f);

final _parentOrigin = EmbedParentOrigin(html.document.referrer);

/// Only used after verifying that the sender is the direct parent window.
class EmbedParentOrigin {
  String? _origin;

  EmbedParentOrigin(String referrer) : _origin = _httpOrigin(referrer);

  bool accept(String origin) {
    final candidate = origin == 'null' ? origin : _httpOrigin(origin);
    if (candidate == null) return false;
    _origin ??= candidate;
    return _origin == candidate;
  }

  // Opaque origins cannot be addressed by name with postMessage.
  String? get targetOrigin => _origin == 'null' ? '*' : _origin;
}

String? _httpOrigin(String value) {
  final uri = Uri.tryParse(value);
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    return null;
  }
  return uri.origin;
}

void setup() {
  _pushMessage = pushMessage.toJS;
}

void pushMessage(JSString type, [JSObject? message]) {
  html.window.dispatchEvent(
    html.MessageEvent(
      'receive',
      html.MessageEventInit(
        data: {'type': type.toDart, 'message': message}.jsify(),
      ),
    ),
  );
}

void sendEmbedMessage(String type, [Object? message]) {
  final data = {'type': type, 'message': message}.jsify();
  final parent = html.window.parent;
  final origin = _parentOrigin.targetOrigin;
  if (parent != null &&
      parent.strictNotEquals(html.window).toDart &&
      origin != null) {
    parent.postMessage(data, origin.toJS);
  }

  // Also dispatch locally for backwards compatibility
  html.window.dispatchEvent(
    html.MessageEvent('message', html.MessageEventInit(data: data)),
  );
}

EventListener onEmbedMessage(String type, EmbedMessageHandler callback) {
  void listener(html.Event event) {
    if (event.isA<html.MessageEvent>()) {
      final messageEvent = event as html.MessageEvent;
      if (event.type == 'message') {
        final parent = html.window.parent;
        // Dart equality can read dispatch metadata from a cross-origin WindowProxy.
        if (parent == null ||
            parent.strictEquals(html.window).toDart ||
            parent.strictNotEquals(messageEvent.source).toDart) {
          return;
        }
      }
      final data = messageEvent.data;
      if (data.isA<JSObject>()) {
        final objectData = data as JSObject;
        final typeProp = objectData.getProperty('type'.toJS);
        if (typeProp.isA<JSString>()) {
          final messageType = (typeProp as JSString).toDart;
          if (type == messageType) {
            // Only a recognized command can establish a missing parent origin.
            if (event.type == 'message' &&
                !_parentOrigin.accept(messageEvent.origin)) {
              return;
            }
            final messageProp = objectData.getProperty('message'.toJS);
            callback(messageProp?.dartify());
          }
        }
      }
    }
  }

  final jsListener = listener.toJS;
  html.window.addEventListener('receive', jsListener);
  html.window.addEventListener('message', jsListener);
  return jsListener;
}

void removeEmbedMessageListener(EventListener listener) {
  // ignore: invalid_runtime_check_with_js_interop_types
  if (listener is! JSFunction) return;
  html.window.removeEventListener('receive', listener);
  html.window.removeEventListener('message', listener);
}
