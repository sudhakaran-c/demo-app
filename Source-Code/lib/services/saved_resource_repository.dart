import 'package:shared_preferences/shared_preferences.dart';

class SavedResourceRepository {
  static const _storageKey = 'trackiva.awareness.saved_resources.v1';

  Future<Set<String>> loadSavedResourceIds() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_storageKey) ?? const <String>[]).toSet();
  }

  Future<void> saveResourceIds(Set<String> resourceIds) async {
    final preferences = await SharedPreferences.getInstance();
    final sortedIds = resourceIds.toList()..sort();
    await preferences.setStringList(_storageKey, sortedIds);
  }
}
