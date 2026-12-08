import 'package:intl/intl.dart';

/// Data sem hora, como vai para a planilha: "2026-12-08".
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${_two(d.month)}-'
    '${_two(d.day)}';

/// Hora, como vai para a planilha: "14:05".
String timeKey(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

String _two(int n) => n.toString().padLeft(2, '0');

/// "2026-12-08" (ou com hora) → data; vazio ou inválido → null.
DateTime? parseDay(Object? value) {
  final s = value?.toString().trim() ?? '';
  if (s.isEmpty) return null;
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(s);
  if (m == null) return null;
  return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
}

/// Dia [day] às "14:05" ([time]); hora vazia ou inválida → 00:00.
DateTime atTime(DateTime day, Object? time) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(time?.toString() ?? '');
  if (m == null) return dateOnly(day);
  return DateTime(
    day.year,
    day.month,
    day.day,
    int.parse(m[1]!),
    int.parse(m[2]!),
  );
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// "08/12/2026".
String formatDay(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

/// Título do dia na agenda: "Hoje", "Amanhã" ou "quarta-feira, 10/12"
/// (com o ano, se não for o de [today]).
String dayTitle(DateTime d, DateTime today) {
  final diff = dateOnly(d).difference(dateOnly(today)).inDays;
  if (diff == 0) return 'Hoje';
  if (diff == 1) return 'Amanhã';
  final weekday = DateFormat('EEEE', 'pt_BR').format(d);
  final date = d.year == today.year
      ? '${_two(d.day)}/${_two(d.month)}'
      : formatDay(d);
  return '$weekday, $date';
}
