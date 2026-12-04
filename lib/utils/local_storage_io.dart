import 'dart:io';

File _stateFile(String key) {
  final safeName = key.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  return File('${Directory.systemTemp.path}/$safeName.json');
}

String? readPersistedStateImpl(String key) {
  try {
    final file = _stateFile(key);
    if (file.existsSync()) {
      return file.readAsStringSync();
    }
  } catch (_) {}
  return null;
}

void writePersistedStateImpl(String key, String value) {
  try {
    _stateFile(key).writeAsStringSync(value, flush: true);
  } catch (_) {}
}

void clearPersistedStateImpl(String key) {
  try {
    final file = _stateFile(key);
    if (file.existsSync()) {
      file.deleteSync();
    }
  } catch (_) {}
}

