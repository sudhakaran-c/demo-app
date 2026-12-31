import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trackiva/models/awareness_resource.dart';
import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/services/awareness_resource_repository.dart';
import 'package:trackiva/widgets/record_detail_dialog.dart';

class _FakeAwarenessResourceRepository extends AwarenessResourceRepository {
  @override
  Future<List<AwarenessResource>> loadResources() async => [
    AwarenessResource(
      id: 'definition-tracker-record',
      category: AwarenessResourceCategory.definitions,
      title: 'Tracker record definition',
      summary: 'One saved item that represents a task or next step.',
      detailedExplanation: 'Explanation',
      tags: const ['record'],
      lastUpdated: DateTime(2026, 1, 1),
    ),
    AwarenessResource(
      id: 'right-privacy-and-choice',
      category: AwarenessResourceCategory.rights,
      title: 'Privacy and choice',
      summary: 'Choose what you record and keep sensitive details out of your tracker.',
      detailedExplanation: 'Explanation',
      tags: const ['privacy'],
      lastUpdated: DateTime(2026, 1, 1),
    ),
    AwarenessResource(
      id: 'right-clear-information',
      category: AwarenessResourceCategory.rights,
      title: 'Clear information about your data',
      summary: 'Understand what the tracker saves and where it is kept.',
      detailedExplanation: 'Explanation',
      tags: const ['data'],
      lastUpdated: DateTime(2026, 1, 1),
    ),
    AwarenessResource(
      id: 'guidance-start-small',
      category: AwarenessResourceCategory.guidance,
      title: 'Where to begin: your first tracker record',
      summary: 'Choose a small action that will make progress easier to see.',
      detailedExplanation: 'Explanation',
      tags: const ['start'],
      lastUpdated: DateTime(2026, 1, 1),
    ),
    AwarenessResource(
      id: 'guidance-review-rhythm',
      category: AwarenessResourceCategory.guidance,
      title: 'Make a simple review rhythm',
      summary: 'Check your tracker at a regular time and adjust it without over-planning.',
      detailedExplanation: 'Explanation',
      tags: const ['review'],
      lastUpdated: DateTime(2026, 1, 1),
    ),
    AwarenessResource(
      id: 'responsibility-local-storage',
      category: AwarenessResourceCategory.responsibilities,
      title: 'Keep local data safe',
      summary: 'Avoid storing sensitive details in your tracker.',
      detailedExplanation: 'Explanation',
      tags: const ['storage'],
      lastUpdated: DateTime(2026, 1, 1),
    ),
  ];
}

TrackerRecord _sampleRecord() => TrackerRecord(
  id: 'rec-42',
  title: 'Review access checklist',
  category: 'Rights',
  description: 'Check shared folders and permissions.',
  status: TrackerRecordStatus.needsReview,
  priority: TrackerRecordPriority.high,
  createdAt: DateTime(2026, 12, 28, 9, 30),
  updatedAt: DateTime(2026, 12, 31, 14, 5),
  updateHistory: [
    TrackerRecordNote(
      id: 'note-1',
      note: 'Shared with review team.',
      createdAt: DateTime(2026, 12, 30, 11, 15),
    ),
  ],
  linkedResourceIds: const [
    'right-privacy-and-choice',
    'guidance-review-rhythm',
  ],
);

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openDetail(
  WidgetTester tester,
  TrackerRecord record,
  Future<void> Function(TrackerRecord) onRecordUpdated, {
  Future<void> Function(TrackerRecord)? onRecordDeleted,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () {
                showTrackerRecordDetailDialog(
                  context,
                  record: record,
                  onRecordUpdated: onRecordUpdated,
                  onRecordDeleted: onRecordDeleted,
                  resourceRepository: _FakeAwarenessResourceRepository(),
                );
              },
              child: const Text('Open detail'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open detail'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'detail view shows all record fields and linked awareness resources',
    (tester) async {
      _useLargeSurface(tester);
      TrackerRecord? updated;
      await _openDetail(
        tester,
        _sampleRecord(),
        (record) async => updated = record,
      );

      expect(
        find.byKey(const ValueKey('record-detail-dialog')),
        findsOneWidget,
      );
      expect(find.text('Record details'), findsOneWidget);
      expect(find.byKey(const ValueKey('record-detail-title')), findsOneWidget);
      expect(find.text('Review access checklist'), findsOneWidget);
      expect(
        find.text('Check shared folders and permissions.'),
        findsOneWidget,
      );
      expect(find.text('Rights'), findsWidgets);
      expect(find.text('Needs Review'), findsWidgets);
      expect(find.text('High priority'), findsOneWidget);
      expect(find.text('Dec 28, 2026 · 9:30 AM'), findsOneWidget);
      expect(find.text('Dec 31, 2026 · 2:05 PM'), findsOneWidget);
      expect(find.text('rec-42'), findsOneWidget);
      expect(find.text('Shared with review team.'), findsOneWidget);
      expect(find.text('Dec 30, 2026 · 11:15 AM'), findsOneWidget);
      expect(find.text('Privacy and choice'), findsOneWidget);
      expect(find.text('Make a simple review rhythm'), findsOneWidget);
      expect(find.text('Clear information about your data'), findsNothing);
      expect(
        find.byKey(const ValueKey('linked-resource-right-privacy-and-choice')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('linked-resource-guidance-review-rhythm')),
        findsOneWidget,
      );
      expect(updated, isNull);
    },
  );

  testWidgets('edit modal updates title, category, priority, and description', (
    tester,
  ) async {
    _useLargeSurface(tester);
    TrackerRecord? saved;
    await _openDetail(
      tester,
      _sampleRecord(),
      (record) async => saved = record,
    );

    await tester.tap(find.byKey(const ValueKey('record-detail-edit')));
    await tester.pumpAndSettle();
    expect(find.text('Edit Record'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('edit-record-title')), '');
    await tester.tap(find.byKey(const ValueKey('edit-record-save')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a title'), findsOneWidget);
    expect(saved, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('edit-record-title')),
      'Review folder permissions',
    );
    await tester.enterText(
      find.byKey(const ValueKey('edit-record-description')),
      'Confirm access for the new team.',
    );
    await tester.tap(find.byKey(const ValueKey('edit-record-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guidance').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('edit-record-priority')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Low').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('edit-record-save')));
    await tester.pumpAndSettle();

    expect(saved, isNotNull);
    expect(saved!.title, 'Review folder permissions');
    expect(saved!.description, 'Confirm access for the new team.');
    expect(saved!.category, 'Guidance');
    expect(saved!.priority, TrackerRecordPriority.low);
    expect(saved!.status, TrackerRecordStatus.needsReview);

    expect(find.text('Review folder permissions'), findsOneWidget);
    expect(find.text('Review access checklist'), findsNothing);
    expect(find.text('Confirm access for the new team.'), findsOneWidget);
    expect(find.text('Guidance'), findsWidgets);
    expect(find.text('Low priority'), findsOneWidget);
    expect(find.text('Make a simple review rhythm'), findsOneWidget);
    expect(find.text('Privacy and choice'), findsOneWidget);
  });

  testWidgets('detail view renders a chronological update history timeline', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final record = TrackerRecord(
      id: 'rec-timeline',
      title: 'Review folder access',
      category: 'Rights',
      description: 'Confirm access for the new team.',
      status: TrackerRecordStatus.needsReview,
      priority: TrackerRecordPriority.high,
      createdAt: DateTime(2026, 12, 28, 9, 30),
      updatedAt: DateTime(2026, 12, 31, 14, 5),
      updateHistory: [
        TrackerRecordNote(
          id: 'note-1',
          note: 'Ready for a second look.',
          createdAt: DateTime(2026, 12, 31, 14, 5),
          previousStatus: TrackerRecordStatus.inProgress,
          newStatus: TrackerRecordStatus.needsReview,
        ),
        TrackerRecordNote(
          id: 'note-2',
          note: 'Initial review started.',
          createdAt: DateTime(2026, 12, 29, 10, 15),
          previousStatus: TrackerRecordStatus.notStarted,
          newStatus: TrackerRecordStatus.inProgress,
        ),
        TrackerRecordNote(
          id: 'note-3',
          note: 'Checklist attached.',
          createdAt: DateTime(2026, 12, 28, 9, 35),
        ),
      ],
    );

    await _openDetail(tester, record, (record) async {});

    expect(find.text('Update history timeline'), findsOneWidget);
    expect(find.text('Previous status'), findsNWidgets(2));
    expect(find.text('New status'), findsNWidgets(2));
    expect(find.text('Comment'), findsNWidgets(3));
    expect(find.text('Checklist attached.'), findsOneWidget);
    expect(find.text('Initial review started.'), findsOneWidget);
    expect(find.text('Ready for a second look.'), findsOneWidget);
    expect(find.byKey(const ValueKey('timeline-entry-note-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('timeline-entry-note-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('timeline-entry-note-3')), findsOneWidget);

    final firstY = tester.getTopLeft(find.text('Checklist attached.')).dy;
    final secondY = tester.getTopLeft(find.text('Initial review started.')).dy;
    final thirdY = tester.getTopLeft(find.text('Ready for a second look.')).dy;
    expect(firstY, lessThan(secondY));
    expect(secondY, lessThan(thirdY));
  });

  testWidgets(
    'archive action toggles archived state and calls update callback',
    (tester) async {
      _useLargeSurface(tester);
      TrackerRecord? updated;
      await _openDetail(
        tester,
        _sampleRecord(),
        (record) async => updated = record,
      );

      expect(find.text('Archived'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('record-detail-archive')));
      await tester.pumpAndSettle();

      expect(updated?.isArchived, isTrue);
      expect(find.text('Archived'), findsOneWidget);
      expect(find.text('Restore'), findsOneWidget);

      updated = null;
      await tester.tap(find.byKey(const ValueKey('record-detail-archive')));
      await tester.pumpAndSettle();

      expect(updated?.isArchived, isFalse);
      expect(find.text('Archive'), findsOneWidget);
      expect(find.text('Archived'), findsNothing);
    },
  );

  testWidgets('delete action requires confirmation before deleting a record', (
    tester,
  ) async {
    _useLargeSurface(tester);
    TrackerRecord? deleted;
    await _openDetail(
      tester,
      _sampleRecord(),
      (record) async {},
      onRecordDeleted: (record) async => deleted = record,
    );

    await tester.tap(find.byKey(const ValueKey('record-detail-delete')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('delete-record-dialog')), findsOneWidget);
    expect(find.text('Delete record?'), findsOneWidget);
    expect(find.textContaining('permanently delete'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('delete-record-cancel')));
    await tester.pumpAndSettle();

    expect(deleted, isNull);
    expect(find.byKey(const ValueKey('delete-record-dialog')), findsNothing);
    expect(find.byKey(const ValueKey('record-detail-dialog')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('record-detail-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('delete-record-confirm')));
    await tester.pumpAndSettle();

    expect(deleted?.id, 'rec-42');
    expect(find.byKey(const ValueKey('delete-record-dialog')), findsNothing);
    expect(find.byKey(const ValueKey('record-detail-dialog')), findsNothing);
  });

  testWidgets(
    'linking resources saves selected ids and renders quick-reference chips',
    (tester) async {
      _useLargeSurface(tester);
      TrackerRecord? updated;
      final record = _sampleRecord().copyWith(linkedResourceIds: const []);
      await _openDetail(tester, record, (record) async => updated = record);

      expect(
        find.textContaining('No awareness resources linked yet'),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('record-detail-link-resources')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('link-resources-dialog')),
        findsOneWidget,
      );
      expect(find.text('Tracker record definition'), findsOneWidget);
      expect(find.text('Privacy and choice'), findsOneWidget);
      expect(find.text('Make a simple review rhythm'), findsOneWidget);
      expect(find.text('Keep local data safe'), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('link-resource-definition-tracker-record')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('link-resource-right-privacy-and-choice')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('link-resources-save')));
      await tester.pumpAndSettle();

      expect(updated, isNotNull);
      expect(updated!.linkedResourceIds, [
        'definition-tracker-record',
        'right-privacy-and-choice',
      ]);
      expect(
        find.byKey(const ValueKey('linked-resource-definition-tracker-record')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('linked-resource-right-privacy-and-choice')),
        findsOneWidget,
      );
      expect(find.text('Tracker record definition'), findsOneWidget);
      expect(find.text('Privacy and choice'), findsOneWidget);

      updated = null;
      await tester.tap(
        find.byKey(const ValueKey('record-detail-link-resources')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('link-resource-definition-tracker-record')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('link-resources-save')));
      await tester.pumpAndSettle();

      expect(updated!.linkedResourceIds, ['right-privacy-and-choice']);
      expect(
        find.byKey(const ValueKey('linked-resource-definition-tracker-record')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('linked-resource-right-privacy-and-choice')),
        findsOneWidget,
      );
    },
  );

  testWidgets('tapping a linked resource chip shows its quick reference', (
    tester,
  ) async {
    _useLargeSurface(tester);
    await _openDetail(tester, _sampleRecord(), (record) async {});

    await tester.tap(
      find.byKey(const ValueKey('linked-resource-guidance-review-rhythm')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('linked-resource-detail-dialog')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Check your tracker at a regular time and adjust it without over-planning.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('linked-resource-detail-dialog')),
      findsNothing,
    );
  });
}
