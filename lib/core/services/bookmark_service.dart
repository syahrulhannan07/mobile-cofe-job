import 'package:shared_preferences/shared_preferences.dart';

class BookmarkService {
  static const String _storageKey = 'saved_lowongan_ids';
  static final Set<String> _ids = <String>{};
  static SharedPreferences? _prefs;

  const BookmarkService._();

  static Future<void> init() async {
    if (_prefs != null) return;
    try {
      _prefs = await SharedPreferences.getInstance();
      _ids.addAll(_prefs!.getStringList(_storageKey) ?? const <String>[]);
    } catch (_) {
      _prefs = null;
    }
  }

  static bool isSaved(String id) => _ids.contains(id);

  static int get count => _ids.length;

  static Set<String> get ids => Set<String>.unmodifiable(_ids);

  static Future<bool> toggle(String id) async {
    final bool willSave = !_ids.contains(id);
    if (willSave) {
      _ids.add(id);
    } else {
      _ids.remove(id);
    }
    await _persist();
    return willSave;
  }

  static Future<void> _persist() async {
    await _prefs?.setStringList(_storageKey, _ids.toList());
  }
}
