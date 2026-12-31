import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trackiva/app.dart';

void main() {
  testWidgets('Trackiva renders the workspace navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TrackivaApp());
    await tester.pumpAndSettle();

    expect(find.text('Trackiva'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Awareness Guide'), findsOneWidget);
    expect(find.text('My Tracker'), findsOneWidget);
    expect(find.text('Status Summary'), findsOneWidget);
    expect(find.text('Welcome to Trackiva'), findsOneWidget);
    expect(find.text('Create your first tracker record'), findsOneWidget);
    expect(find.text('Explore key definitions'), findsOneWidget);
  });
}
