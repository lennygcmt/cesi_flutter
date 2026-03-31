import 'package:flutter_test/flutter_test.dart';
import 'package:mon_app/core/bootstrap/app.dart';

void main() {
  testWidgets('App should show login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const App());

    expect(find.text('Se connecter'), findsOneWidget);
  });
}
