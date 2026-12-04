import 'local_storage_stub.dart'
    if (dart.library.js_interop) 'local_storage_web.dart'
    if (dart.library.io) 'local_storage_io.dart' as impl;

const String defaultAtelierStorageKey = 'studio_inidhu_atelier_state_v1';

String? readPersistedState([String key = defaultAtelierStorageKey]) =>
    impl.readPersistedStateImpl(key);

void writePersistedState(
  String value, [
  String key = defaultAtelierStorageKey,
]) =>
    impl.writePersistedStateImpl(key, value);

void clearPersistedState([String key = defaultAtelierStorageKey]) =>
    impl.clearPersistedStateImpl(key);

