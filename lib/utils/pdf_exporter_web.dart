import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('document.createElement')
external _DomElement _createElement(String tag);

@JS('document.body.appendChild')
external void _appendChild(_DomElement node);

extension type _DomElement(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
  external void remove();
}

Future<String> saveOrDownloadPdfImpl({
  required Uint8List bytes,
  required String fileName,
}) async {
  final dataUrl = 'data:application/pdf;base64,${base64Encode(bytes)}';
  final anchor = _createElement('a')
    ..href = dataUrl
    ..download = fileName;
  _appendChild(anchor);
  anchor.click();
  anchor.remove();
  return fileName;
}

