import 'package:shared_preferences/shared_preferences.dart';

/// حفظ الجلسة والإعدادات محلياً (shared_preferences).
class SettingsService {
  static const _kUser = 'user_name';
  static const _kRole = 'user_role';
  static const _kOrg = 'org_id';
  static const _kDark = 'dark_mode';
  static const _kOffline = 'offline_mode';
  static const _kPending = 'pending_changes';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String?> userName() async => (await _prefs).getString(_kUser);
  Future<String?> role() async => (await _prefs).getString(_kRole);
  Future<int> orgId() async => (await _prefs).getInt(_kOrg) ?? 1;
  Future<bool> darkMode() async => (await _prefs).getBool(_kDark) ?? false;
  Future<bool> offlineMode() async => (await _prefs).getBool(_kOffline) ?? false;
  Future<int> pendingChanges() async => (await _prefs).getInt(_kPending) ?? 0;

  Future<void> saveSession(String name, String role) async {
    final p = await _prefs;
    await p.setString(_kUser, name);
    await p.setString(_kRole, role);
  }

  Future<void> clearSession() async {
    final p = await _prefs;
    await p.remove(_kUser);
    await p.remove(_kRole);
  }

  Future<void> saveOrgId(int id) async => (await _prefs).setInt(_kOrg, id);
  Future<void> saveDarkMode(bool v) async => (await _prefs).setBool(_kDark, v);
  Future<void> saveOfflineMode(bool v) async => (await _prefs).setBool(_kOffline, v);
  Future<void> savePendingChanges(int v) async => (await _prefs).setInt(_kPending, v);
}
