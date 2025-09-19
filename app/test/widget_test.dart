import 'package:flutter_test/flutter_test.dart';

import 'package:app/src/app/app.dart';
import 'package:app/src/core/di/injection_container.dart';

void main() {
  setUp(() async {
    await sl.reset(dispose: true);
    await configureDependencies();
  });

  testWidgets('renders welcome screen headline', (WidgetTester tester) async {
    await tester.pumpWidget(const NoteGetherApp());
    await tester.pumpAndSettle();

    expect(find.text('Collaborate on notes in real time.'), findsOneWidget);
  });
}
