import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/app.dart';

void main() {
  testWidgets('StudyBuddyApp renders placeholder home route', (tester) async {
    await tester.pumpWidget(const StudyBuddyApp());
    await tester.pumpAndSettle();

    expect(find.text('Subjects'), findsWidgets);
  });
}
