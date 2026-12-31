import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/screens/status_summary_screen.dart';
import 'package:trackiva/services/status_report_exporter.dart';

TrackerRecord _record({
  required String id,
  required String title,
  required String category,
  required TrackerRecordStatus status,
  required DateTime updatedAt,
  String description = 'Description',
  bool isArchived = false,
  List<String> linkedResourceIds = const [],
  List<TrackerRecordNote> updateHistory = const [],
}) => TrackerRecord(
  id: id,
  title: title,
  category: category,
  description: description,
  status: status,
  priority: TrackerRecordPriority.medium,
  createdAt: DateTime(2026, 12, 20),
  updatedAt: updatedAt,
  isArchived: isArchived,
  linkedResourceIds: linkedResourceIds,
  updateHistory: updateHistory,
);

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  test('JSON report contains summary data and full tracker records', () {
    final generatedAt = DateTime(2026, 12, 31, 9, 30);
    final records = [
      _record(
        id: 'rec-1',
        title: 'Review access checklist',
        category: 'Rights',
        status: TrackerRecordStatus.completed,
        updatedAt: DateTime(2026, 12, 30),
        linkedResourceIds: ['rights-access'],
      ),
      _record(
        id: 'rec-2',
        title: 'Archive old notes',
        category: 'Definitions',
        status: TrackerRecordStatus.notStarted,
        updatedAt: DateTime(2026, 12, 29),
        isArchived: true,
      ),
    ];

    final decoded = jsonDecode(
      buildStatusSummaryJson(
        records: records,
        rangeLabel: 'Last 7 days',
        generatedAt: generatedAt,
      ),
    ) as Map<String, dynamic>;

    expect(decoded['generatedAt'], generatedAt.toIso8601String());
    expect(decoded['timeframe'], 'Last 7 days');
    final summary = decoded['summary'] as Map<String, dynamic>;
    expect(summary['totalRecords'], 2);
    expect(summary['activeRecords'], 1);
    expect(summary['archivedRecords'], 1);
    expect(summary['completedRecords'], 1);
    expect(summary['completionPercent'], 50);
    expect(summary['statusCounts']['completed'], 1);
    expect(summary['statusCounts']['notStarted'], 1);
    expect(summary['categoryCounts']['Rights'], 1);
    expect(summary['categoryCounts']['Definitions'], 1);
    final exportedRecords = decoded['records'] as List<dynamic>;
    expect(exportedRecords, hasLength(2));
    expect(
      (exportedRecords.first as Map<String, dynamic>)['linkedResourceIds'],
      ['rights-access'],
    );
  });

  test('CSV report escapes commas, quotes, and newlines', () {
    final records = [
      _record(
        id: 'rec-1',
        title: 'Review, "quoted" checklist',
        category: 'Rights',
        status: TrackerRecordStatus.inProgress,
        updatedAt: DateTime(2026, 12, 30),
        description: 'Line one\nLine two',
        linkedResourceIds: ['rights-access'],
        updateHistory: [
          TrackerRecordNote(
            id: 'note-1',
            createdAt: DateTime(2026, 12, 30),
            note: 'Started, needs "review"',
            previousStatus: TrackerRecordStatus.notStarted,
            newStatus: TrackerRecordStatus.inProgress,
          ),
        ],
      ),
    ];

    final csv = buildTrackerRecordsCsv(records);
    expect(
      csv,
      startsWith(
        'ID,Title,Category,Status,Priority,Archived,Description,Created At,Updated At,Linked Resource IDs,Update History',
      ),
    );
    expect(csv, contains('"Review, ""quoted"" checklist"'));
    expect(csv, contains('"Line one\nLine two"'));
    expect(csv, contains('rights-access'));
    expect(csv, contains('Started, needs ""review""'));
  });

  testWidgets('Export Summary offers JSON, CSV, and print-friendly options', (
    tester,
  ) async {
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

    final exportButton = find.byKey(const ValueKey('export-summary-button'));
    expect(exportButton, findsOneWidget);
    expect(find.text('Export Summary'), findsOneWidget);

    await tester.ensureVisible(exportButton);
    await tester.tap(exportButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('export-summary-dialog')), findsOneWidget);
    expect(find.text('JSON'), findsOneWidget);
    expect(find.text('CSV'), findsOneWidget);
    expect(find.text('Print-friendly view'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('export-json-option')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('export-summary-dialog')), findsNothing);
    expect(find.text('JSON report downloaded'), findsOneWidget);

    await tester.ensureVisible(exportButton);
    await tester.tap(exportButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('export-csv-option')));
    await tester.pumpAndSettle();
    expect(find.text('CSV report downloaded'), findsOneWidget);

    await tester.tap(find.text('Last 7 days'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(exportButton);
    await tester.tap(exportButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('export-print-option')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('status-report-print-screen')),
      findsOneWidget,
    );
    expect(find.text('Status Report'), findsOneWidget);
    expect(find.text('Timeframe: Last 7 days'), findsOneWidget);
    expect(find.byKey(const ValueKey('report-status-table')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-category-table')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-records-table')), findsOneWidget);
    expect(find.text('Recent active record'), findsOneWidget);
    expect(find.text('Old review record'), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const ValueKey('status-report-print')), findsOneWidget);
  });
}
