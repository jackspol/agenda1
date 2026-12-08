import '../domain/appointment.dart';
import '../domain/i_agenda_repository.dart';
import '../domain/objective.dart';

/// Compromissos de exemplo, só na memória, enquanto a planilha não está
/// ligada (somem ao fechar o app).
///
/// Dados inventados: nunca colocar nomes ou telefones reais no código.
class SampleAgendaRepository implements IAgendaRepository {
  SampleAgendaRepository({DateTime? today}) {
    final t = today ?? DateTime.now();
    DateTime day(int plus, int hour, [int minute = 0]) =>
        DateTime(t.year, t.month, t.day + plus, hour, minute);
    for (final a in [
      Appointment(
        objective: Objective.curto,
        title: 'Reunião de exemplo',
        start: day(0, 9),
      ),
      Appointment(
        objective: Objective.curto,
        title: 'Atendimento de exemplo',
        start: day(0, 14, 30),
        description: 'Levar os documentos',
      ),
      Appointment(
        objective: Objective.curto,
        title: 'Consulta de exemplo',
        start: day(1, 10),
      ),
      Appointment(
        objective: Objective.curto,
        title: 'Compromisso já passado',
        start: day(-2, 16),
      ),
      Appointment(
        objective: Objective.medio,
        title: 'Curso de exemplo',
        start: day(30, 19),
        description: 'Inscrição até a semana anterior',
      ),
      Appointment(
        objective: Objective.longo,
        title: 'Viagem de exemplo',
        start: day(180, 8),
      ),
    ]) {
      _add(a);
    }
  }

  final _items = <Appointment>[];
  var _lastId = 0;

  Appointment _add(Appointment a) {
    final saved = a.copyWith(id: '${++_lastId}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<List<Appointment>> read() async => List.of(_items);

  @override
  Future<Appointment> save(Appointment appointment) async {
    if (appointment.isNew) return _add(appointment);
    final i = _items.indexWhere((a) => a.id == appointment.id);
    if (i < 0) throw StateError('Compromisso ${appointment.id} não existe');
    return _items[i] = appointment;
  }
}
