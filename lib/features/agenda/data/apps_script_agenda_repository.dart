import '../../../core/network/sheet_client.dart';
import '../../../core/time/dates.dart';
import '../domain/appointment.dart';
import '../domain/i_agenda_repository.dart';
import '../domain/objective.dart';

/// Planilha via o script publicado nela (apps_script/Code.gs), aba Agenda.
class AppsScriptAgendaRepository implements IAgendaRepository {
  AppsScriptAgendaRepository(this._client);

  final SheetClient _client;

  @override
  Future<List<Appointment>> read() async {
    final body = await _client.call('read');
    return [
      for (final row in body['compromissos'] as List)
        ?fromSheet(row as Map<String, dynamic>),
    ];
  }

  @override
  Future<Appointment> save(Appointment appointment) async {
    final body = await _client.call('salvar', toSheet(appointment));
    return fromSheet(body['compromisso'] as Map<String, dynamic>)!;
  }

  /// Linha da aba Agenda → compromisso; sem data válida → null. Objetivo
  /// vazio ou desconhecido (digitado à mão) conta como curto prazo.
  static Appointment? fromSheet(Map<String, dynamic> row) {
    final day = parseDay(row['data']);
    if (day == null) return null;
    return Appointment(
      id: '${row['id'] ?? ''}',
      objective: Objective.parse(row['objetivo']) ?? Objective.curto,
      title: '${row['titulo'] ?? ''}'.trim(),
      start: atTime(day, row['hora']),
      description: '${row['descricao'] ?? ''}'.trim(),
    );
  }

  static Map<String, Object?> toSheet(Appointment a) => {
    'id': a.id,
    'objetivo': a.objective.label,
    'data': dayKey(a.start),
    'hora': timeKey(a.start),
    'titulo': a.title,
    'descricao': a.description,
  };
}
