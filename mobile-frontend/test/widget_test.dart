import 'package:flutter_test/flutter_test.dart';
import 'package:stb_reclamapp/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const StbReclamApp());
  });
}
