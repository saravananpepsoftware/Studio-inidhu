import 'dart:typed_data';

import 'pdf_exporter_stub.dart'
    if (dart.library.js_interop) 'pdf_exporter_web.dart'
    if (dart.library.io) 'pdf_exporter_io.dart' as impl;

/// Saves or downloads generated `.pdf` bytes on Web, Mobile, or Desktop.
Future<String> saveOrDownloadPdf({
  required Uint8List bytes,
  required String fileName,
}) {
  return impl.saveOrDownloadPdfImpl(bytes: bytes, fileName: fileName);
}

