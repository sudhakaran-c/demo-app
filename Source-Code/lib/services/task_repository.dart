import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

class TaskRepository {
  static const _storageKey = 'trackiva.tasks.v1';

  Future<List<TrackivaTask>> loadTasks() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_storageKey);
    if (encoded == null) return createStarterTasks();
    try {
      final values = jsonDecode(encoded) as List<dynamic>;
      return values
          .map((value) => TrackivaTask.fromJson(value as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return createStarterTasks();
    } on TypeError {
      return createStarterTasks();
    }
  }

  List<TrackivaTask> createStarterTasks({DateTime? now}) {
    final reference = now ?? DateTime.now();
    return [
      TrackivaTask(
        id: 'task-1',
        title: 'Review the product launch plan',
        project: 'Website redesign',
        dueDate: reference.add(const Duration(days: 1)),
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
      ),
      TrackivaTask(
        id: 'task-2',
        title: 'Send the updated wireframes',
        project: 'Mobile app',
        dueDate: reference.add(const Duration(days: 2)),
        priority: TaskPriority.medium,
      ),
      TrackivaTask(
        id: 'task-3',
        title: 'Plan next week’s priorities',
        project: 'Personal',
        dueDate: reference.add(const Duration(days: 4)),
        status: TaskStatus.done,
        priority: TaskPriority.low,
      ),
      TrackivaTask(
        id: 'task-4',
        title: 'Share research findings with the team',
        project: 'Website redesign',
        dueDate: reference.add(const Duration(days: 5)),
        priority: TaskPriority.medium,
      ),
    ];
  }

  Future<void> saveTasks(List<TrackivaTask> tasks) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(tasks.map((task) => task.toJson()).toList()),
    );
  }
}
