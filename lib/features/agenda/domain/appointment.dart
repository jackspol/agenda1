import 'objective.dart';

/// Um compromisso, dentro de um dos objetivos.
class Appointment {
  const Appointment({
    this.id = '',
    required this.objective,
    required this.title,
    required this.start,
    this.description = '',
  });

  /// Vazio enquanto não foi gravado (a planilha dá o número).
  final String id;
  final Objective objective;
  final String title;

  /// Dia e hora do compromisso.
  final DateTime start;
  final String description;

  bool get isNew => id.isEmpty;

  Appointment copyWith({String? id}) => Appointment(
    id: id ?? this.id,
    objective: objective,
    title: title,
    start: start,
    description: description,
  );
}

/// Compromissos de [today] em diante, do mais cedo ao mais tarde.
List<Appointment> upcoming(Iterable<Appointment> all, DateTime today) {
  final from = DateTime(today.year, today.month, today.day);
  return all.where((a) => !a.start.isBefore(from)).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
}
