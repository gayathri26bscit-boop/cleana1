import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import 'storage_service.dart';

/// Persists and toggles Cleana's Material 3 light/dark theme mode.
class ThemeService extends ChangeNotifier {
  ThemeService(this._storage);

  final StorageService _storage;

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> load() async {
    final stored = _storage.getString(AppConstants.themeModeStorageKey);
    if (stored == 'dark') {
      _themeMode = ThemeMode.dark;
    } else if (stored == 'system') {
      _themeMode = ThemeMode.system;
    } else {
      _themeMode = ThemeMode.light;
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _storage.setString(AppConstants.themeModeStorageKey, mode.name);
    notifyListeners();
  }

  Future<void> toggleLightDark() {
    return setThemeMode(
      _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}
