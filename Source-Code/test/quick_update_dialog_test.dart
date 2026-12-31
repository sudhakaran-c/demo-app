import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/widgets/quick_update_dialog.dart';

TrackerRecord _sampleRecord() => TrackerRecord(
  id: 'rec-1',
  title: 'Review access checklist',
  category: 'Rights',
  description: 'Check shared folders.',
  status: TrackerRecordStatus.notStarted,
  priority: TrackerRecordPriority.medium,
  createdAt: DateTime(2026, 12, 28, 9),
  updatedAt: DateTime(2026, 12, 28, 9),
);

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openQuickUpdate(
  WidgetTester tester,
  TrackerRecord record,
  void Function(TrackerRecord?) onResult,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () async {
                onResult(
                  await showQuickUpdateRecordDialog(context, record: record),
                );
              },
              child: const Text('Open update'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open update'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'quick update changes status and logs a timestamped progress note',
    (tester) async {
      _useLargeSurface(tester);
      TrackerRecord? result;
      await _openQuickUpdate(
        tester,
        _sampleRecord(),
        (value) => result = value,
      );

      expect(find.text('Quick Update'), findsOneWidget);
      expect(find.byKey(const ValueKey('quick-update-dialog')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('quick-update-status')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('In Progress').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('quick-update-note')),
        'Started reviewing the checklist.',
      );
      await tester.tap(find.byKey(const ValueKey('quick-update-save')));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.status, TrackerRecordStatus.inProgress);
      expect(result!.updateHistory, hasLength(1));
      final entry = result!.updateHistory.single;
      expect(entry.previousStatus, TrackerRecordStatus.notStarted);
      expect(entry.newStatus, TrackerRecordStatus.inProgress);
      expect(entry.note, 'Started reviewing the checklist.');
      expect(entry.createdAt, result!.updatedAt);
      expect(result!.updatedAt.isAfter(DateTime(2026, 12, 28, 9)), isTrue);
    },
  );

  testWidgets('a status change without a note is still automatically logged', (
    tester,
  ) async {
    _useLargeSurface(tester);
    TrackerRecord? result;
    await _openQuickUpdate(tester, _sampleRecord(), (value) => result = value);

    await tester.tap(find.byKey(const ValueKey('quick-update-status')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-update-save')));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.status, TrackerRecordStatus.completed);
    expect(result!.updateHistory, hasLength(1));
    final entry = result!.updateHistory.single;
    expect(entry.previousStatus, TrackerRecordStatus.notStarted);
    expect(entry.newStatus, TrackerRecordStatus.completed);
    expect(entry.note, isEmpty);
  });

  testWidgets('quick update requires a status change or a progress note', (
    tester,
  ) async {
    _useLargeSurface(tester);
    TrackerRecord? result;
    await _openQuickUpdate(tester, _sampleRecord(), (value) => result = value);

    await tester.tap(find.byKey(const ValueKey('quick-update-save')));
    await tester.pumpAndSettle();

    expect(
      find.text('Choose a new status or add a progress note'),
      findsOneWidget,
    );
    expect(result, isNull);
  });
}
