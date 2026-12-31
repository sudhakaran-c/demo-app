import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trackiva/models/task.dart';
import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/screens/tasks_screen.dart';

Widget _buildScreen(
  List<TrackerRecord> records, {
  ValueChanged<TrackerRecord>? onRecordSelected,
  ValueChanged<TrackerRecord>? onQuickUpdate,
}) => MaterialApp(
  home: Scaffold(
    body: TasksScreen(
      tasks: const <TrackivaTask>[],
      records: records,
      onStatusChanged: (_) {},
      onAddTask: () {},
      onAddRecord: () {},
      onRecordSelected: onRecordSelected ?? (_) {},
      onQuickUpdate: onQuickUpdate ?? (_) {},
    ),
  ),
);

List<TrackerRecord> _sampleRecords() => [
  TrackerRecord(
    id: 'rec-1',
    title: 'Review access checklist',
    category: 'Rights',
    description: 'Check shared folders.',
    status: TrackerRecordStatus.inProgress,
    priority: TrackerRecordPriority.high,
    createdAt: DateTime(2026, 12, 28),
    updatedAt: DateTime(2026, 12, 31),
  ),
  TrackerRecord(
    id: 'rec-2',
    title: 'Update privacy guidance',
    category: 'Guidance',
    description: 'Refresh the onboarding steps.',
    status: TrackerRecordStatus.needsReview,
    priority: TrackerRecordPriority.medium,
    createdAt: DateTime(2026, 12, 30),
    updatedAt: DateTime(2026, 12, 30),
    updateHistory: [
      TrackerRecordNote(
        id: 'n1',
        note: 'Shared with review team.',
        createdAt: DateTime(2026, 12, 30),
      ),
    ],
  ),
  TrackerRecord(
    id: 'rec-3',
    title: 'Archive old notes',
    category: 'Definitions',
    description: 'Move completed notes out of the active list.',
    status: TrackerRecordStatus.completed,
    priority: TrackerRecordPriority.low,
    createdAt: DateTime(2026, 12, 29),
    updatedAt: DateTime(2026, 12, 29),
  ),
];

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets(
    'My Tracker shows record cards with category, status, and last-updated date',
    (tester) async {
      _useLargeSurface(tester);
      await tester.pumpWidget(_buildScreen(_sampleRecords()));
      await tester.pumpAndSettle();

      expect(find.text('Awareness records'), findsOneWidget);
      expect(find.text('Review access checklist'), findsOneWidget);
      expect(find.text('Update privacy guidance'), findsOneWidget);
      expect(find.text('Archive old notes'), findsOneWidget);
      expect(find.text('Rights'), findsOneWidget);
      expect(find.text('Guidance'), findsOneWidget);
      expect(find.text('Definitions'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Needs Review'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Updated Dec 31, 2026'), findsOneWidget);
      expect(find.text('Updated Dec 30, 2026'), findsOneWidget);
      expect(find.text('Updated Dec 29, 2026'), findsOneWidget);
    },
  );

  testWidgets(
    'My Tracker shows an empty state when there are no saved records',
    (tester) async {
      await tester.pumpWidget(_buildScreen(const []));
      await tester.pumpAndSettle();

      expect(find.text('No tracker records yet'), findsOneWidget);
    },
  );

  testWidgets('tapping a record card selects that record', (tester) async {
    _useLargeSurface(tester);
    TrackerRecord? selected;
    await tester.pumpWidget(
      _buildScreen(
        _sampleRecords(),
        onRecordSelected: (record) => selected = record,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Update privacy guidance'));
    await tester.pumpAndSettle();

    expect(selected?.id, 'rec-2');
  });

  testWidgets(
    'quick update button on a record card invokes the update callback',
    (tester) async {
      _useLargeSurface(tester);
      TrackerRecord? target;
      await tester.pumpWidget(
        _buildScreen(
          _sampleRecords(),
          onQuickUpdate: (record) => target = record,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('quick-update-rec-2')));
      await tester.pumpAndSettle();

      expect(target?.id, 'rec-2');
    },
  );

  testWidgets(
    'search filters records by keyword across title, description, and notes',
    (tester) async {
      _useLargeSurface(tester);
      await tester.pumpWidget(_buildScreen(_sampleRecords()));
      await tester.pumpAndSettle();

      final searchField = find.byKey(const ValueKey('record-search-field'));

      await tester.enterText(searchField, 'shared folders');
      await tester.pumpAndSettle();
      expect(find.text('Review access checklist'), findsOneWidget);
      expect(find.text('Update privacy guidance'), findsNothing);
      expect(find.text('Archive old notes'), findsNothing);

      await tester.enterText(searchField, 'review team');
      await tester.pumpAndSettle();
      expect(find.text('Update privacy guidance'), findsOneWidget);
      expect(find.text('Review access checklist'), findsNothing);

      await tester.enterText(searchField, 'nothing matches');
      await tester.pumpAndSettle();
      expect(
        find.text('No records match your search or filters'),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('record-empty-clear-filters')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Review access checklist'), findsOneWidget);
      expect(find.text('Update privacy guidance'), findsOneWidget);
      expect(find.text('Archive old notes'), findsOneWidget);
    },
  );

  testWidgets(
    'category, status, and priority filters narrow the records grid',
    (tester) async {
      _useLargeSurface(tester);
      await tester.pumpWidget(_buildScreen(_sampleRecords()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('record-category-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rights').last);
      await tester.pumpAndSettle();
      expect(find.text('Review access checklist'), findsOneWidget);
      expect(find.text('Update privacy guidance'), findsNothing);
      expect(find.text('Archive old notes'), findsNothing);
      expect(find.text('1 of 3'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('record-clear-filters')));
      await tester.pumpAndSettle();
      expect(find.text('Update privacy guidance'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('record-status-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Needs Review').last);
      await tester.pumpAndSettle();
      expect(find.text('Update privacy guidance'), findsOneWidget);
      expect(find.text('Review access checklist'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('record-clear-filters')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('record-priority-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('High').last);
      await tester.pumpAndSettle();
      expect(find.text('Review access checklist'), findsOneWidget);
      expect(find.text('Update privacy guidance'), findsNothing);
      expect(find.text('Archive old notes'), findsNothing);
    },
  );

  testWidgets(
    'archived records are hidden until the archived toggle is selected',
    (tester) async {
      _useLargeSurface(tester);
      final records = [
        ..._sampleRecords(),
        TrackerRecord(
          id: 'rec-archived',
          title: 'Archived training notes',
          category: 'Definitions',
          description: 'Completed last quarter.',
          status: TrackerRecordStatus.completed,
          priority: TrackerRecordPriority.low,
          createdAt: DateTime(2026, 12, 20),
          updatedAt: DateTime(2026, 12, 21),
          isArchived: true,
        ),
      ];
      await tester.pumpWidget(_buildScreen(records));
      await tester.pumpAndSettle();

      expect(find.text('Awareness records'), findsOneWidget);
      expect(find.text('Archived training notes'), findsNothing);
      expect(find.text('Review access checklist'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('record-archived-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('Archived records'), findsOneWidget);
      expect(find.text('Archived training notes'), findsOneWidget);
      expect(find.text('Review access checklist'), findsNothing);
      expect(find.text('Update privacy guidance'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('record-archived-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('Awareness records'), findsOneWidget);
      expect(find.text('Archived training notes'), findsNothing);
      expect(find.text('Review access checklist'), findsOneWidget);
    },
  );

  testWidgets('archived view shows an empty state when nothing is archived', (
    tester,
  ) async {
    _useLargeSurface(tester);
    await tester.pumpWidget(_buildScreen(_sampleRecords()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('record-archived-toggle')));
    await tester.pumpAndSettle();

    expect(find.text('Archived records'), findsOneWidget);
    expect(find.text('No archived records yet'), findsOneWidget);
  });

  testWidgets(
    'sort options reorder records by update date and alphabetically',
    (tester) async {
      _useLargeSurface(tester);
      await tester.pumpWidget(_buildScreen(_sampleRecords()));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Review access checklist')).dx,
        lessThan(tester.getTopLeft(find.text('Update privacy guidance')).dx),
      );
      expect(
        tester.getTopLeft(find.text('Update privacy guidance')).dx,
        lessThan(tester.getTopLeft(find.text('Archive old notes')).dx),
      );

      await tester.tap(find.byKey(const ValueKey('record-sort-dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Title A-Z').last);
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Archive old notes')).dx,
        lessThan(tester.getTopLeft(find.text('Review access checklist')).dx),
      );
      expect(
        tester.getTopLeft(find.text('Review access checklist')).dx,
        lessThan(tester.getTopLeft(find.text('Update privacy guidance')).dx),
      );
    },
  );

  test('archived state survives json serialization', () {
    final original = TrackerRecord(
      id: 'rec-archived',
      title: 'Archived training notes',
      category: 'Definitions',
      description: 'Completed last quarter.',
      status: TrackerRecordStatus.completed,
      priority: TrackerRecordPriority.low,
      createdAt: DateTime(2026, 12, 20),
      updatedAt: DateTime(2026, 12, 21),
      isArchived: true,
      linkedResourceIds: const ['definition-tracker-record'],
    );

    final restored = TrackerRecord.fromJson(original.toJson());

    expect(restored.isArchived, isTrue);
    expect(restored.linkedResourceIds, ['definition-tracker-record']);
    expect(restored.title, original.title);
  });
}
