import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:marketplace_atas/main.dart';

void main() {
  testWidgets('App inicia com tela de login', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MarketplaceApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsOneWidget);
  });
}
