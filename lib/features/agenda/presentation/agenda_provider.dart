import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/sheet_client.dart';
import '../data/apps_script_agenda_repository.dart';
import '../data/sample_agenda_repository.dart';
import '../domain/appointment.dart';
import '../domain/i_agenda_repository.dart';

/// Agora (trocável nos testes).
final todayProvider = Provider<DateTime>((ref) => DateTime.now());

/// A planilha, se o app foi gerado com ela; senão, os dados de exemplo.
final agendaRepositoryProvider = Provider<IAgendaRepository>((ref) {
  if (!AppConfig.dataConfigured) {
    return SampleAgendaRepository(today: ref.read(todayProvider));
  }
  return AppsScriptAgendaRepository(
    SheetClient(url: AppConfig.dataUrl, secret: AppConfig.dataSecret),
  );
});

/// Compromissos de hoje em diante (recarregar com ref.invalidate depois de
/// gravar).
final agendaProvider = FutureProvider<List<Appointment>>((ref) async {
  final all = await ref.watch(agendaRepositoryProvider).read();
  return upcoming(all, ref.read(todayProvider));
});
