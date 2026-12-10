import 'package:shared_preferences/shared_preferences.dart';

/// Storage abstraction decoupling persistence logic from [SharedPreferences].
abstract interface class KeyValueStore {
  // Reads a stored string by key, or returns null when absent.
  String? getString(String key);

  // Persists a string value under the given key.
  Future<void> setString(String key, String value);

  // Deletes the stored entry for the given key.
  Future<void> remove(String key);
}

class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  // Reads a string value from SharedPreferences.
  @override
  String? getString(String key) => _prefs.getString(key);

  // Writes a string value to SharedPreferences.
  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  // Removes a key from SharedPreferences.
  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// In-memory [KeyValueStore] for fast deterministic unit tests.
class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _data = {};

  // Reads a string value from the in-memory map.
  @override
  String? getString(String key) => _data[key];

  // Stores a string value in the in-memory map.
  @override
  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }

  // Deletes a key from the in-memory map.
  @override
  Future<void> remove(String key) async {
    _data.remove(key);
  }
}
