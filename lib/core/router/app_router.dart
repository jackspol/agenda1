import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/agenda/domain/objective.dart';
import '../../features/agenda/presentation/agenda_screen.dart';
import '../../features/agenda/presentation/appointment_screen.dart';

/// Rotas:
///   /                     a agenda: uma aba por objetivo
///   /novo?objetivo=curto  adicionar um compromisso (já no objetivo da aba)
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const AgendaScreen(),
        routes: [
          GoRoute(
            path: 'novo',
            builder: (_, state) => AppointmentScreen(
              objective: Objective.parse(state.uri.queryParameters['objetivo']),
            ),
          ),
        ],
      ),
    ],
  );
});
