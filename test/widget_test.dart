import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:rutas/app.dart';
import 'package:rutas/presentation/screens/home/home_screen.dart';
import 'package:rutas/presentation/screens/splash/splash_screen.dart';

void main() {
  testWidgets('shows splash then home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: RutasApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1700));

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
