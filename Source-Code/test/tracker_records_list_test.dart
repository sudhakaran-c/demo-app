import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trackiva/models/task.dart';
import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/screens/tasks_screen.dart';

Widget _buildScreen(List<TrackerRecord> records) => MaterialApp(
      home: Scaffold(
        body: TasksScreen(
          tasks: const <TrackivaTask>[],
          records: records,
          onStatusChanged: (_) {},
          onAddTask: () {},
          onAddRecord: () {},
        ),
      ),
    );

void main() {
  testWidgets('My Tracker shows record cards with category, status, and last-updated date', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final records = [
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
          TrackerRecordNote(id: 'n1', note: 'Shared with review team.', createdAt: DateTime(2026, 12, 30)),
        ],
      ),
    ];

    await tester.pumpWidget(_buildScreen(records));
    await tester.pumpAndSettle();

    expect(find.text('Awareness records'), findsOneWidget);
    expect(find.text('Review access checklist'), findsOneWidget);
    expect(find.text('Update privacy guidance'), findsOneWidget);
    expect(find.text('Rights'), findsOneWidget);
    expect(find.text('Guidance'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);
    expect(find.text('Needs Review'), findsOneWidget);
    expect(find.text('Updated Dec 31, 2026'), findsOneWidget);
    expect(find.text('Updated Dec 30, 2026'), findsOneWidget);
  });

  testWidgets('My Tracker shows an empty state when there are no saved records', (tester) async {
    await tester.pumpWidget(_buildScreen(const []));
    await tester.pumpAndSettle();

    expect(find.text('No tracker records yet'), findsOneWidget);
  });
}
