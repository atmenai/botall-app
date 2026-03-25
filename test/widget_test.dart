import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: TradingApp(),
      ),
    );

    // Verify the splash screen renders
    expect(find.text('منصة التداول'), findsOneWidget);
  });
}
