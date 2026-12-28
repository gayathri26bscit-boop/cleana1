import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction over key-value local persistence for testability.
abstract class StorageService {
  String? getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

/// Production [StorageService] backed by [SharedPreferences].
class SharedPreferencesStorageService implements StorageService {
  SharedPreferencesStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPreferencesStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPreferencesStorageService(prefs);
  }

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// Lightweight in-memory [StorageService] useful for unit and widget tests.
class InMemoryStorageService implements StorageService {
  final Map<String, String> _store = {};

  @override
  String? getString(String key) => _store[key];

  @override
  Future<void> setString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }
}
