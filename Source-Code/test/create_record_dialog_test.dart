import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/widgets/create_record_dialog.dart';

void main() {
  testWidgets('Create New Record form validates required fields and builds a record', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    TrackerRecord? created;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () async {
                created = await showCreateRecordDialog(context);
              },
              child: const Text('Open form'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Open form'));
    await tester.pumpAndSettle();
    expect(find.text('Create New Record'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('create-record-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a title'), findsOneWidget);
    expect(find.text('Enter a description'), findsOneWidget);
    expect(find.text('Select a category'), findsOneWidget);
    expect(created, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('create-record-title')),
      'Complete annual security training',
    );
    await tester.enterText(
      find.byKey(const ValueKey('create-record-description')),
      'Finish all modules before Friday.',
    );
    await tester.tap(find.byKey(const ValueKey('create-record-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Responsibilities').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('create-record-status')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('In Progress').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('create-record-priority')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('create-record-notes')),
      'Started module one.',
    );

    await tester.tap(find.byKey(const ValueKey('create-record-submit')));
    await tester.pumpAndSettle();

    expect(created, isNotNull);
    expect(created!.title, 'Complete annual security training');
    expect(created!.category, 'Responsibilities');
    expect(created!.description, 'Finish all modules before Friday.');
    expect(created!.status, TrackerRecordStatus.inProgress);
    expect(created!.priority, TrackerRecordPriority.high);
    expect(created!.updateHistory, hasLength(1));
    expect(created!.updateHistory.single.note, 'Started module one.');
  });
}
