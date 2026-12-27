import 'dart:convert';
import 'dart:typed_data';

/// Synthetic ONNX graph with one Flatten(axis=3) node. Its float32 input
/// [1,1,2,w] becomes [2,w]. No trained weights are needed.
Uint8List flattenModel() => base64Decode(
  'CAg6WAocCgF4EgF5IgdGbGF0dGVuKgsKBGF4aXMYA6ABAhIEdGVzdFocCgF4EhcK'
  'FQgBEhEKAggBCgIIAQoCCAIKAxIBd2IUCgF5Eg8KDQgBEgkKAggCCgMSAXdCAhAN',
);
