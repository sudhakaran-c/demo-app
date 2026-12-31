enum AwarenessResourceCategory {
  definitions('Definitions'),
  rights('Rights'),
  responsibilities('Responsibilities'),
  guidance('Guidance');

  const AwarenessResourceCategory(this.label);

  final String label;

  static AwarenessResourceCategory parse(String value) => values.firstWhere(
        (category) => category.name == value,
        orElse: () => throw FormatException('Unknown awareness resource category: $value'),
      );
}

class AwarenessResource {
  const AwarenessResource({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.detailedExplanation,
    required this.tags,
    required this.lastUpdated,
    this.checklistSteps = const [],
  });

  final String id;
  final AwarenessResourceCategory category;
  final String title;
  final String summary;
  final String detailedExplanation;
  final List<String> tags;
  final DateTime lastUpdated;
  final List<AwarenessChecklistStep> checklistSteps;

  factory AwarenessResource.fromJson(Map<String, dynamic> json) => AwarenessResource(
        id: json['id'] as String,
        category: AwarenessResourceCategory.parse(json['category'] as String),
        title: json['title'] as String,
        summary: json['summary'] as String,
        detailedExplanation: json['detailedExplanation'] as String,
        tags: (json['tags'] as List<dynamic>).cast<String>(),
        lastUpdated: DateTime.parse(json['lastUpdated'] as String),
        checklistSteps: (json['checklistSteps'] as List<dynamic>? ?? const [])
            .map((step) => AwarenessChecklistStep.fromJson(step as Map<String, dynamic>))
            .toList(growable: false),
      );
}

class AwarenessChecklistStep {
  const AwarenessChecklistStep({required this.id, required this.text});

  final String id;
  final String text;

  factory AwarenessChecklistStep.fromJson(Map<String, dynamic> json) => AwarenessChecklistStep(
        id: json['id'] as String,
        text: json['text'] as String,
      );
}
