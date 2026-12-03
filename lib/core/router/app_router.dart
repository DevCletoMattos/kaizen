import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/habits/presentation/habit_detail_screen.dart';
import '../../features/habits/presentation/habit_form_screen.dart';
import '../../features/habits/presentation/habit_list_screen.dart';
import '../../features/splash/splash_screen.dart';

/// Rotas do app (ver ADR-005 em docs/ARCHITECTURE.md).
///
/// Fica em um provider para que cada `ProviderScope` (por exemplo, em cada
/// teste) tenha seu próprio roteador, começando na splash.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    // O app abre na splash animada, que leva para a lista (`/`) ao terminar.
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HabitListScreen(),
        routes: [
          GoRoute(
            path: 'habit/new',
            builder: (context, state) => const HabitFormScreen(),
          ),
          GoRoute(
            path: 'habit/:id',
            builder: (context, state) => HabitDetailScreen(
              habitId: int.parse(state.pathParameters['id']!),
            ),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) => HabitFormScreen(
                  habitId: int.parse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
