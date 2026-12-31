enum TaskStatus { todo, inProgress, done }

enum TaskPriority { low, medium, high }

class TrackivaTask {
  const TrackivaTask({
    required this.id,
    required this.title,
    required this.project,
    required this.dueDate,
    this.status = TaskStatus.todo,
    this.priority = TaskPriority.medium,
  });

  final String id;
  final String title;
  final String project;
  final DateTime dueDate;
  final TaskStatus status;
  final TaskPriority priority;

  TrackivaTask copyWith({TaskStatus? status}) => TrackivaTask(
        id: id,
        title: title,
        project: project,
        dueDate: dueDate,
        status: status ?? this.status,
        priority: priority,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'project': project,
        'dueDate': dueDate.toIso8601String(),
        'status': status.name,
        'priority': priority.name,
      };

  factory TrackivaTask.fromJson(Map<String, dynamic> json) => TrackivaTask(
        id: json['id'] as String,
        title: json['title'] as String,
        project: json['project'] as String? ?? 'Personal',
        dueDate: DateTime.parse(json['dueDate'] as String),
        status: TaskStatus.values.firstWhere(
          (value) => value.name == json['status'],
          orElse: () => TaskStatus.todo,
        ),
        priority: TaskPriority.values.firstWhere(
          (value) => value.name == json['priority'],
          orElse: () => TaskPriority.medium,
        ),
      );
}
