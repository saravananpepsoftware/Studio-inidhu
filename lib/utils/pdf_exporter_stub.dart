import 'dart:typed_data';

Future<String> saveOrDownloadPdfImpl({
  required Uint8List bytes,
  required String fileName,
}) async {
  return 'Generated $fileName (${bytes.length} bytes)';
}

