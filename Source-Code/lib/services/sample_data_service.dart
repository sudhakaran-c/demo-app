import '../models/tracker_record.dart';

class SampleDataService {
  static const savedResourceIds = <String>{
    'definition-awareness-tracker',
    'right-privacy-and-choice',
    'guidance-start-small',
  };

  static List<TrackerRecord> createSampleRecords({DateTime? now}) {
    final reference = now ?? DateTime.now();
    return [
      TrackerRecord(
        id: 'sample-record-access-review',
        title: 'Review access checklist',
        category: 'Rights',
        description:
            'Check shared folder access and note anything that needs updating.',
        status: TrackerRecordStatus.inProgress,
        priority: TrackerRecordPriority.high,
        createdAt: reference.subtract(const Duration(days: 5)),
        updatedAt: reference.subtract(const Duration(days: 1)),
        updateHistory: [
          TrackerRecordNote(
            id: 'sample-note-access-review',
            note: 'Started reviewing the checklist with the team.',
            createdAt: reference.subtract(const Duration(days: 1)),
            previousStatus: TrackerRecordStatus.notStarted,
            newStatus: TrackerRecordStatus.inProgress,
          ),
        ],
        linkedResourceIds: const ['right-privacy-and-choice'],
      ),
      TrackerRecord(
        id: 'sample-record-privacy-guidance',
        title: 'Update privacy guidance',
        category: 'Guidance',
        description:
            'Refresh the onboarding steps so they stay clear and practical.',
        status: TrackerRecordStatus.needsReview,
        priority: TrackerRecordPriority.medium,
        createdAt: reference.subtract(const Duration(days: 7)),
        updatedAt: reference.subtract(const Duration(days: 2)),
        updateHistory: [
          TrackerRecordNote(
            id: 'sample-note-privacy-guidance',
            note: 'Draft is ready for a quick review.',
            createdAt: reference.subtract(const Duration(days: 2)),
            previousStatus: TrackerRecordStatus.inProgress,
            newStatus: TrackerRecordStatus.needsReview,
          ),
        ],
        linkedResourceIds: const ['guidance-start-small'],
      ),
      TrackerRecord(
        id: 'sample-record-training-notes',
        title: 'Outline training notes',
        category: 'Definitions',
        description:
            'Capture a short glossary of terms for the next team session.',
        status: TrackerRecordStatus.notStarted,
        priority: TrackerRecordPriority.low,
        createdAt: reference.subtract(const Duration(days: 3)),
        updatedAt: reference.subtract(const Duration(days: 3)),
        linkedResourceIds: const ['definition-awareness-tracker'],
      ),
      TrackerRecord(
        id: 'sample-record-archive-old-notes',
        title: 'Archive old notes',
        category: 'Responsibilities',
        description:
            'Move completed notes out of the active list to keep focus clear.',
        status: TrackerRecordStatus.completed,
        priority: TrackerRecordPriority.low,
        createdAt: reference.subtract(const Duration(days: 9)),
        updatedAt: reference.subtract(const Duration(days: 6)),
        updateHistory: [
          TrackerRecordNote(
            id: 'sample-note-archive-old-notes',
            note: 'Notes archived after the weekly review.',
            createdAt: reference.subtract(const Duration(days: 6)),
            previousStatus: TrackerRecordStatus.inProgress,
            newStatus: TrackerRecordStatus.completed,
          ),
        ],
        isArchived: true,
        linkedResourceIds: const ['responsibility-accurate-records'],
      ),
    ];
  }
}
