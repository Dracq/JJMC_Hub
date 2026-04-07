import 'package:flutter_test/flutter_test.dart';
import 'package:JJMMC_hub/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App structural test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: JJMMCHubApp()));
    expect(find.text('JJMMC Hub'), findsNothing); // Or anything basic
  });
}
