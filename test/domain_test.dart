import 'dart:convert';

import 'package:agenda/core/network/sheet_client.dart';
import 'package:agenda/core/time/dates.dart';
import 'package:agenda/features/agenda/data/apps_script_agenda_repository.dart';
import 'package:agenda/features/agenda/domain/appointment.dart';
import 'package:agenda/features/agenda/domain/objective.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('datas', () {
    test('dia e hora da planilha', () {
      expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(timeKey(DateTime(2026, 1, 5, 9, 7)), '09:07');
      expect(parseDay('2026-12-08T03:00:00.000Z'), DateTime(2026, 12, 8));
      expect(parseDay(''), isNull);
      expect(parseDay('08/12/2026'), isNull);
      expect(
        atTime(DateTime(2026, 12, 8), '14:30'),
        DateTime(2026, 12, 8, 14, 30),
      );
      expect(atTime(DateTime(2026, 12, 8), ''), DateTime(2026, 12, 8));
    });

    test('título do dia', () {
      final today = DateTime(2026, 12, 8, 22);
      expect(dayTitle(DateTime(2026, 12, 8), today), 'Hoje');
      expect(dayTitle(DateTime(2026, 12, 9), today), 'Amanhã');
      expect(dayTitle(DateTime(2026, 12, 10), today), 'quinta-feira, 10/12');
      expect(
        dayTitle(DateTime(2027, 1, 4), today),
        'segunda-feira, 04/01/2027',
      );
    });
  });

  test('objetivo: aceita o texto da planilha com ou sem acento', () {
    expect(Objective.parse('CURTO PRAZO'), Objective.curto);
    expect(Objective.parse('MÉDIO PRAZO'), Objective.medio);
    expect(Objective.parse('medio prazo'), Objective.medio);
    expect(Objective.parse(' Longo '), Objective.longo);
    expect(Objective.parse('longo'), Objective.longo);
    expect(Objective.parse(''), isNull);
    expect(Objective.parse('urgente'), isNull);
    expect(Objective.parse(null), isNull);
  });

  test('upcoming: de hoje em diante, em ordem', () {
    final today = DateTime(2026, 12, 8, 18);
    Appointment a(String t, DateTime d) =>
        Appointment(objective: Objective.curto, title: t, start: d);
    final list = upcoming([
      a('amanhã', DateTime(2026, 12, 9, 8)),
      a('ontem', DateTime(2026, 12, 7, 23)),
      a('hoje cedo', DateTime(2026, 12, 8, 7)),
    ], today);
    expect(list.map((e) => e.title), ['hoje cedo', 'amanhã']);
  });

  group('planilha', () {
    test('linha da aba Agenda ↔ compromisso', () {
      final a = AppsScriptAgendaRepository.fromSheet({
        'id': 7,
        'objetivo': 'MÉDIO PRAZO',
        'data': '2026-12-08',
        'hora': '14:30',
        'titulo': ' Reunião de exemplo ',
        'descricao': ' Pauta: orçamento ',
      })!;
      expect(a.id, '7');
      expect(a.objective, Objective.medio);
      expect(a.title, 'Reunião de exemplo');
      expect(a.description, 'Pauta: orçamento');
      expect(a.start, DateTime(2026, 12, 8, 14, 30));
      expect(AppsScriptAgendaRepository.toSheet(a), {
        'id': '7',
        'objetivo': 'MÉDIO PRAZO',
        'data': '2026-12-08',
        'hora': '14:30',
        'titulo': 'Reunião de exemplo',
        'descricao': 'Pauta: orçamento',
      });
      expect(
        AppsScriptAgendaRepository.fromSheet({'id': 1, 'data': ''}),
        isNull,
      );
      // Objetivo vazio (digitado à mão na planilha) → curto prazo.
      expect(
        AppsScriptAgendaRepository.fromSheet({'id': 2, 'data': '2026-12-08'})!
            .objective,
        Objective.curto,
      );
    });

    test('lê e salva pelo script, com a senha', () async {
      final sent = <Map<String, dynamic>>[];
      final client = MockClient((req) async {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        sent.add(body);
        final reply = switch (body['action']) {
          'read' => {
            'ok': true,
            'compromissos': [
              {'id': 1, 'data': '2026-12-08', 'hora': '09:00', 'titulo': 'A'},
              {'id': 2, 'data': 'sem data', 'hora': '', 'titulo': 'B'},
            ],
          },
          'salvar' => {
            'ok': true,
            'compromisso': {...body, 'id': 3},
          },
          _ => {'ok': false, 'error': 'Ação desconhecida'},
        };
        return http.Response(jsonEncode(reply), 200);
      });
      final repo = AppsScriptAgendaRepository(
        SheetClient(url: 'https://exemplo/exec', secret: 's3', client: client),
      );

      final all = await repo.read();
      expect(all.map((e) => e.title), ['A']);

      final saved = await repo.save(
        Appointment(
          objective: Objective.longo,
          title: 'Nova',
          start: DateTime(2026, 12, 9, 15, 45),
        ),
      );
      expect(saved.id, '3');
      expect(saved.objective, Objective.longo);
      expect(sent.last['objetivo'], 'LONGO PRAZO');
      expect(saved.start, DateTime(2026, 12, 9, 15, 45));
      expect(sent.last['secret'], 's3');
      expect(sent.last['data'], '2026-12-09');
      expect(sent.last['hora'], '15:45');
    });

    test('erro do script vira SheetException', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({'ok': false, 'error': 'Senha da planilha incorreta'}),
          200,
        ),
      );
      final sheet = SheetClient(
        url: 'https://exemplo/exec',
        secret: 'x',
        client: client,
      );
      expect(
        () => sheet.call('read'),
        throwsA(
          isA<SheetException>().having(
            (e) => e.message,
            'message',
            'Senha da planilha incorreta',
          ),
        ),
      );
    });

    test('página de erro do Google vira texto legível', () {
      expect(
        errorPageText('<html><style>x{}</style><b>Tempo</b> &amp; erro</html>'),
        'Tempo & erro',
      );
    });
  });
}
