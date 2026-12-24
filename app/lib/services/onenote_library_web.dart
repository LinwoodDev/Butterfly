import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_web.dart'
    show ExternalLibrary;
import 'package:onenote_parser/onenote_parser.dart' as one;
import 'package:web/web.dart' as web;

Future<void> initializeOneNoteParser() async {
  // Resolve against <base> even on deep links. Importing the module directly
  // lets the offline worker serve both GETs and propagates script load errors.
  final url = Uri.parse(web.document.baseURI)
      .resolve('pkg/rust_lib_onenote_parser.js');
  final module = await importModule(url.toString().toJS).toDart;
  await module.callMethod<JSPromise<JSAny?>>('default'.toJS).toDart;

  const name = 'butterflyOneNote';
  globalContext[name] = module;
  await one.RustLib.init(
    // The analyzer resolves RustLib's conditional export to the native type.
    // This file only compiles with the matching web ExternalLibrary.
    // ignore: argument_type_not_assignable
    externalLibrary: ExternalLibrary(
      debugInfo: url.toString(),
      wasmBindgenName: name,
    ),
  );
}
