import 'package:go_router/go_router.dart';

import '../../features/notices/presentation/notices_screen.dart';

/// Single-screen router configuration for Notice 101.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'notices',
      builder: (context, state) => const NoticesScreen(),
    ),
  ],
);
