@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/embed/handler.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:web/web.dart' as web;
import 'package:xml/xml.dart';

class _Bloc extends Mock implements DocumentBloc {}

class _State extends Mock implements DocumentLoadSuccess {}

class _Controller extends Mock implements EditorController {}

class _Settings extends Mock implements SettingsCubit {}

class _Context extends Mock implements BuildContext {}

Future<Map> _request(String method, Object? message) {
  final reply = web.window.onMessage
      .where((event) => event.source == null)
      .map((event) => event.data.dartify())
      .where(
        (data) =>
            data is Map && (data['type'] == method || data['type'] == 'error'),
      )
      .cast<Map>()
      .first;
  _dispatch(method, message);
  return reply;
}

void _dispatch(String method, Object? message) {
  web.window.dispatchEvent(
    web.MessageEvent(
      'receive',
      web.MessageEventInit(data: {'type': method, 'message': message}.jsify()),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _State state;
  late _Settings settings;
  late TransformCubit transform;
  setUp(() {
    final bloc = _Bloc();
    final controller = _Controller();
    settings = _Settings();
    when(() => settings.state).thenReturn(const ButterflySettings());
    transform = TransformCubit(1, settings: settings);
    final renderer = RendererCubit(
      settings,
      const RendererRuntimeState(
        cameraViewport: CameraViewport.unbaked(viewportSize: Size(32, 24)),
      ),
    );
    addTearDown(transform.close);
    addTearDown(renderer.close);
    state = _State();
    final assets = AssetService();
    addTearDown(assets.dispose);
    when(() => state.assetService).thenReturn(assets);
    when(() => state.data).thenReturn(NoteData(Archive()));
    when(() => state.page).thenReturn(const DocumentPage());
    when(() => state.info).thenReturn(const DocumentInfo());
    when(() => state.invisibleLayers).thenReturn({});
    when(() => controller.transformCubit).thenReturn(transform);
    when(() => controller.rendererCubit).thenReturn(renderer);
    when(() => bloc.editorController).thenReturn(controller);
    when(() => bloc.state).thenReturn(state);
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    final handler = EmbedHandler()..register(_Context(), bloc);
    addTearDown(handler.unregister);
  });

  test('view state round-trips with the active zoom limits', () async {
    for (final zoom in [0.01, 20.0]) {
      when(() => settings.state)
          .thenReturn(const ButterflySettings(flags: [kInfiniteZoomFlag]));
      transform.teleport(const Offset(10, -5), zoom);
      final view = (await _request('getViewState', null))['message'] as Map;
      expect(view['zoom'], zoom);
      transform.reset();
      _dispatch('setViewState', view);
      expect(transform.state.size, zoom);
      expect(transform.state.position, const Offset(10, -5));

      // Invalid data must fail after the view state has passed validation.
      final options = {'data': null, 'viewState': view};
      final invalidData = await _request('setData', options);
      expect(
        invalidData['message']['message'],
        'Invalid Butterfly document data',
      );

      when(() => settings.state).thenReturn(const ButterflySettings());
      final limited = await _request('getViewState', null);
      expect(limited['message']['zoom'], zoom.clamp(kMinZoom, kMaxZoom));
      for (final method in ['setViewState', 'setData']) {
        final response = await _request(
          method,
          method == 'setData' ? options : view,
        );
        expect(response['message']['message'], 'Invalid view state');
      }
    }
  });

  for (final method in ['render', 'renderSVG']) {
    test(
      '$method rejects invalid options and still renders the next request',
      () async {
        for (final options in [
          {'width': '320', 'height': 240},
          {'width': null},
          {'width': 0},
          {'height': -1},
          {'height': double.infinity},
          {'scale': 0},
          {'rotation': double.nan},
          {'padding': false},
          {'renderBackground': 'true'},
          {
            'padding': {'left': '2'},
          },
          '{"width":false}',
        ]) {
          final response = await _request(method, options);
          expect(response['type'], 'error', reason: '$options');
          expect(response['message']['method'], method);
          expect(response['message']['message'], isNotEmpty);
        }
        verifyNever(() => state.data);

        // Omitted dimensions come from the viewport, including for JSON input.
        final response = await _request(
          method,
          '{"width":40,"padding":{"top":2}}',
        );
        expect(response['type'], method);
        final output = response['message'] as String;
        if (method == 'render') {
          final png = ByteData.sublistView(base64.decode(output));
          expect([png.getUint32(16), png.getUint32(20)], [40, 26]);
        } else {
          final svg = XmlDocument.parse(output).rootElement;
          final viewBox = svg
              .getAttribute('viewBox')!
              .split(' ')
              .map(double.parse);
          expect(viewBox, [0, 0, 40, 26]);
        }
      },
    );

    test('$method replies with an error when rendering fails', () async {
      when(() => state.data).thenThrow(StateError('Render failed'));
      final response = await _request(method, null);
      expect(response['type'], 'error');
      expect(response['message']['method'], method);
      expect(response['message']['message'], contains('Render failed'));
    });
  }
}
