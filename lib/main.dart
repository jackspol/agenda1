import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/intro/presentation/intro_splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  runApp(const ProviderScope(child: AgendaApp()));
}

class AgendaApp extends ConsumerWidget {
  const AgendaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Agenda',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Abertura com frases estoicas por cima de tudo; no app de teste, a
      // faixa no canto superior esquerdo.
      builder: (context, child) {
        final app = IntroGate(child: child!);
        return AppConfig.isTestApp
            ? Banner(
                message: 'TESTE',
                location: BannerLocation.topStart,
                color: Colors.deepOrange,
                child: app,
              )
            : app;
      },
    );
  }
}
