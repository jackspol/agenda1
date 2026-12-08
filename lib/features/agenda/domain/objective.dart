/// Os três tipos de objetivo; cada compromisso pertence a um deles.
enum Objective {
  curto('CURTO PRAZO'),
  medio('MÉDIO PRAZO'),
  longo('LONGO PRAZO');

  const Objective(this.label);

  /// Como aparece no app e na planilha.
  final String label;

  /// "MÉDIO PRAZO", "medio prazo", "Médio"… → [medio]; vazio ou outro → null.
  static Objective? parse(Object? value) {
    final s = (value?.toString() ?? '').trim().toUpperCase().replaceAll(
      'É',
      'E',
    );
    for (final o in values) {
      if (s.startsWith(o.name.toUpperCase())) return o;
    }
    return null;
  }
}
