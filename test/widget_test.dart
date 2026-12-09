import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:before_iftar/main.dart';

void main() {
  testWidgets('App launches to IntroScreen', (WidgetTester tester) async {
    // Wrap BeforeIftarApp in ProviderScope since IntroScreen uses Riverpod.
    await tester.pumpWidget(
      const ProviderScope(
        child: BeforeIftarApp(),
      ),
    );

    // Verify the IntroScreen story banner renders.
    expect(find.text('KOLTUKTA İFTARI BEKLERKEN...'), findsOneWidget);
  });
}