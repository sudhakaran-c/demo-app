import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trackiva/app.dart';

void main() {
  testWidgets('Trackiva renders the workspace navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TrackivaApp());
    await tester.pumpAndSettle();

    expect(find.text('trackiva'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('My tasks'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);
  });
}
