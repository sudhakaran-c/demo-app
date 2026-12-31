import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trackiva/app.dart';
import 'package:trackiva/models/tracker_record.dart';
import 'package:trackiva/services/sample_data_service.dart';
import 'package:trackiva/services/saved_resource_repository.dart';
import 'package:trackiva/services/tracker_record_repository.dart';

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  test('record and bookmark repositories persist across instances', () async {
    SharedPreferences.setMockInitialValues({});
    final record = TrackerRecord(
      id: 'rec-persisted',
      title: 'Persisted record',
      category: 'Rights',
      description: 'Survives reloads.',
      status: TrackerRecordStatus.inProgress,
      priority: TrackerRecordPriority.high,
      createdAt: DateTime(2026, 12, 30),
      updatedAt: DateTime(2026, 12, 31),
      updateHistory: [
        TrackerRecordNote(
          id: 'note-1',
          note: 'Saved locally.',
          createdAt: DateTime(2026, 12, 31),
          previousStatus: TrackerRecordStatus.notStarted,
          newStatus: TrackerRecordStatus.inProgress,
        ),
      ],
      linkedResourceIds: const ['right-privacy-and-choice'],
    );

    await TrackerRecordRepository().saveRecords([record]);
    await SavedResourceRepository().saveResourceIds({
      'guidance-start-small',
      'definition-awareness-tracker',
    });

    final loadedRecords = await TrackerRecordRepository().loadRecords();
    expect(loadedRecords, hasLength(1));
    expect(loadedRecords.single.id, 'rec-persisted');
    expect(loadedRecords.single.status, TrackerRecordStatus.inProgress);
    expect(loadedRecords.single.linkedResourceIds, [
      'right-privacy-and-choice',
    ]);
    expect(loadedRecords.single.updateHistory.single.note, 'Saved locally.');

    final loadedBookmarks = await SavedResourceRepository()
        .loadSavedResourceIds();
    expect(loadedBookmarks, {
      'definition-awareness-tracker',
      'guidance-start-small',
    });
  });

  test('sample starter data includes varied records and valid bookmarks', () {
    final now = DateTime(2026, 12, 31, 12);
    final records = SampleDataService.createSampleRecords(now: now);

    expect(records, hasLength(4));
    expect(records.map((record) => record.id).toSet(), hasLength(4));
    expect(
      records.map((record) => record.status).toSet(),
      TrackerRecordStatus.values.toSet(),
    );
    expect(records.any((record) => record.isArchived), isTrue);
    expect(
      records.every(
        (record) => trackerRecordCategories.contains(record.category),
      ),
      isTrue,
    );
    for (final record in records) {
      expect(record.updatedAt.isBefore(now), isTrue);
      expect(record.linkedResourceIds, isNotEmpty);
    }
    expect(SampleDataService.savedResourceIds, isNotEmpty);
  });

  testWidgets(
    'Load Sample Data saves records and bookmarks that survive an app reload',
    (tester) async {
      _useLargeSurface(tester);
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const TrackivaApp());
      await tester.pumpAndSettle();

      expect(find.text('Load Sample Data'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('load-sample-data-button')));
      await tester.pumpAndSettle();

      expect(find.text('Review access checklist'), findsOneWidget);
      expect(find.text('Update privacy guidance'), findsOneWidget);
      expect(
        find.text('Sample data loaded. Explore your tracker records.'),
        findsOneWidget,
      );

      final preferences = await SharedPreferences.getInstance();
      final savedRecords = jsonDecode(
        preferences.getString('trackiva.records.v1')!,
      ) as List<dynamic>;
      expect(savedRecords, hasLength(4));
      expect(
        preferences.getStringList('trackiva.awareness.saved_resources.v1'),
        containsAll(SampleDataService.savedResourceIds),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const TrackivaApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('My Tracker'));
      await tester.pumpAndSettle();
      expect(find.text('Review access checklist'), findsOneWidget);
      expect(find.text('Update privacy guidance'), findsOneWidget);

      await tester.tap(find.text('Awareness Guide'));
      await tester.pumpAndSettle();
      expect(find.text('Saved Resources (3)'), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_rounded), findsAtLeastNWidgets(1));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('bookmarking a resource persists across app rebuilds', (
    tester,
  ) async {
    _useLargeSurface(tester);
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const TrackivaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Awareness Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Saved Resources (0)'), findsOneWidget);
    final bookmark = find.byKey(
      const ValueKey('bookmark-definition-awareness-tracker'),
    );
    expect(bookmark, findsOneWidget);
    await tester.ensureVisible(bookmark);
    await tester.tap(bookmark);
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getStringList('trackiva.awareness.saved_resources.v1'),
      contains('definition-awareness-tracker'),
    );
    expect(
      find.descendant(
        of: bookmark,
        matching: find.byIcon(Icons.bookmark_rounded),
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const TrackivaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Awareness Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Saved Resources (1)'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('bookmark-definition-awareness-tracker')),
        matching: find.byIcon(Icons.bookmark_rounded),
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
