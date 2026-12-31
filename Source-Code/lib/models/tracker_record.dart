const trackerRecordCategories = <String>[
  'Definitions',
  'Rights',
  'Responsibilities',
  'Guidance',
];

enum TrackerRecordStatus {
  notStarted('Not Started'),
  inProgress('In Progress'),
  needsReview('Needs Review'),
  completed('Completed');

  const TrackerRecordStatus(this.label);

  final String label;

  static TrackerRecordStatus parse(String value) => values.firstWhere(
    (status) => status.name == value || status.label == value,
    orElse: () => TrackerRecordStatus.notStarted,
  );
}

enum TrackerRecordPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const TrackerRecordPriority(this.label);

  final String label;

  static TrackerRecordPriority parse(String value) => values.firstWhere(
    (priority) => priority.name == value || priority.label == value,
    orElse: () => TrackerRecordPriority.medium,
  );
}

class TrackerRecord {
  const TrackerRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    this.status = TrackerRecordStatus.notStarted,
    this.priority = TrackerRecordPriority.medium,
    required this.createdAt,
    required this.updatedAt,
    this.updateHistory = const [],
    this.isArchived = false,
    this.linkedResourceIds = const [],
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final TrackerRecordStatus status;
  final TrackerRecordPriority priority;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TrackerRecordNote> updateHistory;
  final bool isArchived;
  final List<String> linkedResourceIds;

  TrackerRecord copyWith({
    String? title,
    String? category,
    String? description,
    TrackerRecordStatus? status,
    TrackerRecordPriority? priority,
    DateTime? updatedAt,
    List<TrackerRecordNote>? updateHistory,
    bool? isArchived,
    List<String>? linkedResourceIds,
  }) => TrackerRecord(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    description: description ?? this.description,
    status: status ?? this.status,
    priority: priority ?? this.priority,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    updateHistory: updateHistory ?? this.updateHistory,
    isArchived: isArchived ?? this.isArchived,
    linkedResourceIds: linkedResourceIds ?? this.linkedResourceIds,
  );

  TrackerRecord addUpdateNote({
    required String note,
    String? id,
    DateTime? createdAt,
    TrackerRecordStatus? previousStatus,
    TrackerRecordStatus? newStatus,
  }) {
    final timestamp = createdAt ?? DateTime.now();
    return copyWith(
      updatedAt: timestamp,
      updateHistory: [
        ...updateHistory,
        TrackerRecordNote(
          id: id ?? '${this.id}-note-${timestamp.microsecondsSinceEpoch}',
          note: note,
          createdAt: timestamp,
          previousStatus: previousStatus,
          newStatus: newStatus,
        ),
      ],
    );
  }

  TrackerRecord applyStatusUpdate({
    required TrackerRecordStatus status,
    String? progressNote,
    DateTime? timestamp,
  }) {
    final time = timestamp ?? DateTime.now();
    final trimmedNote = progressNote?.trim() ?? '';
    final statusChanged = status != this.status;
    if (!statusChanged && trimmedNote.isEmpty) return this;
    final prefix = statusChanged ? 'status' : 'note';
    return addUpdateNote(
      id: '$id-$prefix-${time.microsecondsSinceEpoch}',
      note: trimmedNote,
      createdAt: time,
      previousStatus: this.status,
      newStatus: status,
    ).copyWith(status: status);
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'description': description,
    'status': status.name,
    'priority': priority.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'updateHistory': updateHistory.map((entry) => entry.toJson()).toList(),
    'isArchived': isArchived,
    'linkedResourceIds': linkedResourceIds,
  };

  factory TrackerRecord.fromJson(Map<String, dynamic> json) => TrackerRecord(
    id: json['id'] as String,
    title: json['title'] as String,
    category: json['category'] as String,
    description: json['description'] as String? ?? '',
    status: TrackerRecordStatus.parse(json['status'] as String? ?? ''),
    priority: TrackerRecordPriority.parse(json['priority'] as String? ?? ''),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(
      json['updatedAt'] as String? ?? json['createdAt'] as String,
    ),
    updateHistory: (json['updateHistory'] as List<dynamic>? ?? const [])
        .map(
          (entry) => TrackerRecordNote.fromJson(entry as Map<String, dynamic>),
        )
        .toList(growable: false),
    isArchived: json['isArchived'] as bool? ?? false,
    linkedResourceIds: (json['linkedResourceIds'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList(growable: false),
  );
}

class TrackerRecordNote {
  const TrackerRecordNote({
    required this.id,
    required this.note,
    required this.createdAt,
    this.previousStatus,
    this.newStatus,
  });

  final String id;
  final String note;
  final DateTime createdAt;
  final TrackerRecordStatus? previousStatus;
  final TrackerRecordStatus? newStatus;

  Map<String, Object?> toJson() => {
    'id': id,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    if (previousStatus != null) 'previousStatus': previousStatus!.name,
    if (newStatus != null) 'newStatus': newStatus!.name,
  };

  factory TrackerRecordNote.fromJson(Map<String, dynamic> json) =>
      TrackerRecordNote(
        id: json['id'] as String,
        note: json['note'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        previousStatus: json['previousStatus'] is String
            ? TrackerRecordStatus.parse(json['previousStatus'] as String)
            : null,
        newStatus: json['newStatus'] is String
            ? TrackerRecordStatus.parse(json['newStatus'] as String)
            : null,
      );
}
