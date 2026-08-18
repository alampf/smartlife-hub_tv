import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class StorageService {
  Future<String?> readString(String key);

  Future<void> writeString(String key, String value);

  Future<bool?> readBool(String key);

  Future<void> writeBool(String key, bool value);
}

final storageServiceProvider = Provider<StorageService>(
  (ref) => InMemoryStorageService(),
);

class InMemoryStorageService implements StorageService {
  final Map<String, Object?> _values = <String, Object?>{};

  @override
  Future<String?> readString(String key) async => _values[key] as String?;

  @override
  Future<void> writeString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<bool?> readBool(String key) async => _values[key] as bool?;

  @override
  Future<void> writeBool(String key, bool value) async {
    _values[key] = value;
  }
}
