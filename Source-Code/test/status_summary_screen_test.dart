import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/screens/status_summary_screen.dart';

TrackerRecord _record({
  required String id,
  required String title,
  required String category,
  required TrackerRecordStatus status,
  required DateTime updatedAt,
  bool isArchived = false,
}) => TrackerRecord(
  id: id,
  title: title,
  category: category,
  description: 'Description',
  status: status,
  priority: TrackerRecordPriority.medium,
  createdAt: DateTime(2026, 12, 20),
  updatedAt: updatedAt,
  isArchived: isArchived,
);

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets(
    'Status Summary aggregates record totals, statuses, progress, and recents',
    (tester) async {
      _useLargeSurface(tester);
      final records = [
        _record(
          id: 'rec-1',
          title: 'Review access checklist',
          category: 'Rights',
          status: TrackerRecordStatus.inProgress,
          updatedAt: DateTime(2026, 12, 31),
        ),
        _record(
          id: 'rec-2',
          title: 'Update privacy guidance',
          category: 'Guidance',
          status: TrackerRecordStatus.completed,
          updatedAt: DateTime(2026, 12, 30),
        ),
        _record(
          id: 'rec-3',
          title: 'Outline training notes',
          category: 'Definitions',
          status: TrackerRecordStatus.notStarted,
          updatedAt: DateTime(2026, 12, 29),
        ),
        _record(
          id: 'rec-4',
          title: 'Archive old notes',
          category: 'Definitions',
          status: TrackerRecordStatus.completed,
          updatedAt: DateTime(2026, 12, 28),
          isArchived: true,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StatusSummaryScreen(records: records)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Status Summary'), findsOneWidget);
      expect(find.text('Total records'), findsOneWidget);
      final totalCard = find.byKey(const ValueKey('status-summary-total'));
      expect(
        find.descendant(of: totalCard, matching: find.text('4')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: totalCard, matching: find.text('3 active')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: totalCard, matching: find.text('1 archived')),
        findsOneWidget,
      );

      final categoryChart = find.byKey(
        const ValueKey('category-breakdown-chart'),
      );
      final statusChart = find.byKey(const ValueKey('status-breakdown-chart'));
      expect(categoryChart, findsOneWidget);
      expect(statusChart, findsOneWidget);
      expect(find.text('Category breakdown'), findsOneWidget);
      expect(find.text('Status breakdown'), findsOneWidget);
      expect(
        find.descendant(of: categoryChart, matching: find.text('Definitions')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Rights')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Guidance')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('2 · 50%')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: statusChart, matching: find.text('Completed')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: statusChart, matching: find.text('Needs Review')),
        findsNothing,
      );
      expect(find.byTooltip('Definitions: 2 records (50%)'), findsNWidgets(2));
      expect(find.byTooltip('Completed: 2 records (50%)'), findsNWidgets(2));
      expect(find.byTooltip('Not Started: 1 record (25%)'), findsNWidgets(2));

      expect(find.text('Records by status'), findsOneWidget);
      final notStartedCard = find.byKey(
        const ValueKey('status-summary-status-notStarted'),
      );
      final inProgressCard = find.byKey(
        const ValueKey('status-summary-status-inProgress'),
      );
      final needsReviewCard = find.byKey(
        const ValueKey('status-summary-status-needsReview'),
      );
      final completedCard = find.byKey(
        const ValueKey('status-summary-status-completed'),
      );
      expect(
        find.descendant(of: notStartedCard, matching: find.text('Not Started')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: notStartedCard, matching: find.text('1')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: inProgressCard, matching: find.text('In Progress')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: inProgressCard, matching: find.text('1')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: needsReviewCard,
          matching: find.text('Needs Review'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: needsReviewCard, matching: find.text('0')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: completedCard, matching: find.text('Completed')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: completedCard, matching: find.text('2')),
        findsOneWidget,
      );

      final progressCard = find.byKey(
        const ValueKey('status-summary-overall-progress'),
      );
      expect(
        find.descendant(of: progressCard, matching: find.text('50%')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: progressCard,
          matching: find.text('2 of 4 records completed'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: progressCard,
          matching: find.byType(LinearProgressIndicator),
        ),
        findsOneWidget,
      );

      expect(find.text('Recently updated'), findsOneWidget);
      for (final title in [
        'Review access checklist',
        'Update privacy guidance',
        'Outline training notes',
        'Archive old notes',
      ]) {
        expect(find.text(title), findsOneWidget);
      }

      final firstY = tester
          .getTopLeft(find.byKey(const ValueKey('recent-record-rec-1')))
          .dy;
      final secondY = tester
          .getTopLeft(find.byKey(const ValueKey('recent-record-rec-2')))
          .dy;
      final thirdY = tester
          .getTopLeft(find.byKey(const ValueKey('recent-record-rec-3')))
          .dy;
      final fourthY = tester
          .getTopLeft(find.byKey(const ValueKey('recent-record-rec-4')))
          .dy;
      expect(firstY, lessThan(secondY));
      expect(secondY, lessThan(thirdY));
      expect(thirdY, lessThan(fourthY));
    },
  );

  testWidgets('Status Summary shows zero metrics when there are no records', (
    tester,
  ) async {
    _useLargeSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: StatusSummaryScreen(records: [])),
      ),
    );
    await tester.pumpAndSettle();

    final totalCard = find.byKey(const ValueKey('status-summary-total'));
    expect(
      find.descendant(of: totalCard, matching: find.text('0')),
      findsOneWidget,
    );
    for (final status in TrackerRecordStatus.values) {
      final card = find.byKey(ValueKey('status-summary-status-${status.name}'));
      expect(
        find.descendant(of: card, matching: find.text('0')),
        findsOneWidget,
      );
    }

    final progressCard = find.byKey(
      const ValueKey('status-summary-overall-progress'),
    );
    expect(
      find.descendant(of: progressCard, matching: find.text('0%')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: progressCard,
        matching: find.text('0 of 0 records completed'),
      ),
      findsOneWidget,
    );
    final briefPanel = find.byKey(
      const ValueKey('current-status-summary-panel'),
    );
    expect(briefPanel, findsOneWidget);
    expect(
      find.descendant(
        of: briefPanel,
        matching: find.text('No active records right now.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: briefPanel,
        matching: find.text('Nothing needs attention right now.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: briefPanel,
        matching: find.text('No records are completed yet.'),
      ),
      findsOneWidget,
    );
    expect(find.text('No records to chart yet.'), findsNWidgets(2));
    expect(find.text('No recently updated records yet.'), findsOneWidget);
  });

  testWidgets(
    'Current Status Summary brief updates dynamically with record changes',
    (tester) async {
      _useLargeSurface(tester);
      final initial = [
        _record(
          id: 'rec-a',
          title: 'Review access checklist',
          category: 'Rights',
          status: TrackerRecordStatus.inProgress,
          updatedAt: DateTime(2026, 12, 31),
        ),
        _record(
          id: 'rec-b',
          title: 'Update privacy guidance',
          category: 'Guidance',
          status: TrackerRecordStatus.needsReview,
          updatedAt: DateTime(2026, 12, 30),
        ),
        _record(
          id: 'rec-c',
          title: 'Archive old notes',
          category: 'Definitions',
          status: TrackerRecordStatus.completed,
          updatedAt: DateTime(2026, 12, 29),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StatusSummaryScreen(records: initial)),
        ),
      );
      await tester.pumpAndSettle();

      final panel = find.byKey(const ValueKey('current-status-summary-panel'));
      final activeRow = find.byKey(const ValueKey('current-status-active'));
      final attentionRow = find.byKey(
        const ValueKey('current-status-attention'),
      );
      final completedRow = find.byKey(
        const ValueKey('current-status-completed'),
      );
      expect(panel, findsOneWidget);
      expect(find.text('Current Status Summary'), findsOneWidget);
      expect(
        find.descendant(of: panel, matching: find.text('Active')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: panel, matching: find.text('Needs attention')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: panel, matching: find.text('Completed')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: activeRow,
          matching: find.textContaining('2 active records'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: activeRow,
          matching: find.textContaining('Review access checklist'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: activeRow,
          matching: find.textContaining('Update privacy guidance'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: attentionRow,
          matching: find.textContaining('1 record needs attention'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: attentionRow,
          matching: find.textContaining('Update privacy guidance'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: completedRow,
          matching: find.textContaining('1 record is completed'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: completedRow,
          matching: find.textContaining('Archive old notes'),
        ),
        findsOneWidget,
      );

      final withExtra = [
        ...initial,
        _record(
          id: 'rec-d',
          title: 'Prepare audit notes',
          category: 'Guidance',
          status: TrackerRecordStatus.inProgress,
          updatedAt: DateTime(2027, 1, 1),
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StatusSummaryScreen(records: withExtra)),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: activeRow,
          matching: find.textContaining('3 active records'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: activeRow,
          matching: find.textContaining('Prepare audit notes'),
        ),
        findsOneWidget,
      );

      final reviewed = [
        initial[0],
        initial[1].copyWith(status: TrackerRecordStatus.completed),
        initial[2],
        withExtra.last,
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StatusSummaryScreen(records: reviewed)),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: attentionRow,
          matching: find.text('Nothing needs attention right now.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: completedRow,
          matching: find.textContaining('2 records are completed'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: completedRow,
          matching: find.textContaining('Update privacy guidance'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'timeframe filter updates summary counts, charts, and recent activity',
    (tester) async {
      _useLargeSurface(tester);
      final now = DateTime(2026, 12, 31, 12);
      final records = [
        _record(
          id: 'rec-recent',
          title: 'Recent active record',
          category: 'Rights',
          status: TrackerRecordStatus.inProgress,
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
        _record(
          id: 'rec-mid',
          title: 'Mid-range completed record',
          category: 'Guidance',
          status: TrackerRecordStatus.completed,
          updatedAt: now.subtract(const Duration(days: 15)),
        ),
        _record(
          id: 'rec-old',
          title: 'Old review record',
          category: 'Definitions',
          status: TrackerRecordStatus.needsReview,
          updatedAt: now.subtract(const Duration(days: 45)),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusSummaryScreen(records: records, now: now),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final totalCard = find.byKey(const ValueKey('status-summary-total'));
      final categoryChart = find.byKey(
        const ValueKey('category-breakdown-chart'),
      );
      final statusChart = find.byKey(const ValueKey('status-breakdown-chart'));
      final progressCard = find.byKey(
        const ValueKey('status-summary-overall-progress'),
      );
      final activeRow = find.byKey(const ValueKey('current-status-active'));
      final attentionRow = find.byKey(
        const ValueKey('current-status-attention'),
      );
      final completedRow = find.byKey(
        const ValueKey('current-status-completed'),
      );

      expect(
        find.byKey(const ValueKey('summary-range-filter')),
        findsOneWidget,
      );
      expect(find.text('Last 7 days'), findsOneWidget);
      expect(find.text('Last 30 days'), findsOneWidget);
      expect(find.text('All time'), findsOneWidget);
      expect(
        find.descendant(of: totalCard, matching: find.text('3')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Definitions')),
        findsOneWidget,
      );
      expect(find.text('Old review record'), findsOneWidget);

      await tester.tap(find.text('Last 7 days'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: totalCard, matching: find.text('1')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: progressCard,
          matching: find.text('0 of 1 records completed'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Rights')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Definitions')),
        findsNothing,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Guidance')),
        findsNothing,
      );
      expect(
        find.descendant(of: statusChart, matching: find.text('In Progress')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: statusChart, matching: find.text('Completed')),
        findsNothing,
      );
      expect(
        find.descendant(of: statusChart, matching: find.text('Needs Review')),
        findsNothing,
      );
      expect(find.text('Recent active record'), findsOneWidget);
      expect(find.text('Mid-range completed record'), findsNothing);
      expect(find.text('Old review record'), findsNothing);
      expect(
        find.descendant(
          of: activeRow,
          matching: find.textContaining('1 active record:'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: attentionRow,
          matching: find.text('Nothing needs attention right now.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: completedRow,
          matching: find.text('No records are completed yet.'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Last 30 days'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: totalCard, matching: find.text('2')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Rights')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Guidance')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Definitions')),
        findsNothing,
      );
      expect(
        find.descendant(of: statusChart, matching: find.text('Completed')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: statusChart, matching: find.text('Needs Review')),
        findsNothing,
      );
      expect(find.text('Recent active record'), findsOneWidget);
      expect(find.text('Mid-range completed record'), findsOneWidget);
      expect(find.text('Old review record'), findsNothing);

      await tester.tap(find.text('All time'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: totalCard, matching: find.text('3')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: categoryChart, matching: find.text('Definitions')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: statusChart, matching: find.text('Needs Review')),
        findsOneWidget,
      );
      expect(find.text('Old review record'), findsOneWidget);
    },
  );
}
