import 'appointment.dart';

/// Onde ficam os compromissos (a planilha, ou os dados de exemplo).
abstract interface class IAgendaRepository {
  /// Todos os compromissos, em qualquer ordem.
  Future<List<Appointment>> read();

  /// Cria (id vazio) ou altera; devolve como ficou.
  Future<Appointment> save(Appointment appointment);
}
