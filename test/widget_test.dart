import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:rutas/app.dart';
import 'package:rutas/presentation/providers/corrida_providers.dart';
import 'package:rutas/presentation/screens/home/home_screen.dart';
import 'package:rutas/presentation/screens/splash/splash_screen.dart';

void main() {
  testWidgets('shows splash then home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appBootstrapProvider.overrideWith((ref) async {}),
        ],
        child: const RutasApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);

    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(HomeScreen).evaluate().isNotEmpty) break;
    }

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
