import 'package:shared_preferences/shared_preferences.dart';

class GuidanceProgressRepository {
  static const _storageKey = 'trackiva.guidance.completed_steps.v1';

  Future<Set<String>> loadCompletedSteps() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_storageKey) ?? const <String>[]).toSet();
  }

  Future<void> saveCompletedSteps(Set<String> completedStepIds) async {
    final preferences = await SharedPreferences.getInstance();
    final sortedIds = completedStepIds.toList()..sort();
    await preferences.setStringList(_storageKey, sortedIds);
  }
}
