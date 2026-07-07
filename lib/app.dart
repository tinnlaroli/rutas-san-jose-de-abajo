import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/constants.dart';
import 'core/page_transitions.dart';
import 'core/theme.dart';
import 'presentation/providers/corrida_providers.dart';
import 'presentation/screens/form/corrida_form_screen.dart';
import 'presentation/screens/grafica/grafica_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/historial/historial_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';

class RutasApp extends ConsumerStatefulWidget {
  const RutasApp({super.key});

  @override
  ConsumerState<RutasApp> createState() => _RutasAppState();
}

class _RutasAppState extends ConsumerState<RutasApp> {
  bool _showSplash = true;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => fadeSlidePage(
            state: state,
            child: const HomeScreen(),
          ),
        ),
        GoRoute(
          path: '/historial',
          pageBuilder: (context, state) => fadeSlidePage(
            state: state,
            child: const HistorialScreen(),
          ),
        ),
        GoRoute(
          path: '/grafica',
          pageBuilder: (context, state) => fadeSlidePage(
            state: state,
            child: const GraficaScreen(),
          ),
        ),
        GoRoute(
          path: '/historial/nueva',
          pageBuilder: (context, state) => fadeSlidePage(
            state: state,
            child: const CorridaFormScreen(),
          ),
        ),
        GoRoute(
          path: '/historial/:id/editar',
          pageBuilder: (context, state) => fadeSlidePage(
            state: state,
            child: CorridaFormScreen(
              corridaId: state.pathParameters['id'],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      ref.watch(appBootstrapProvider);
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: rutasTheme,
        home: SplashScreen(
          bootstrap: ref.read(appBootstrapProvider.future),
          onComplete: () => setState(() => _showSplash = false),
        ),
      );
    }

    return MaterialApp.router(
      title: appTitle,
      theme: rutasTheme,
      locale: const Locale('es'),
      routerConfig: _router,
    );
  }
}
