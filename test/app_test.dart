import 'package:agenda/core/network/sheet_client.dart';
import 'package:agenda/core/voice/voice_input.dart';
import 'package:agenda/features/agenda/data/sample_agenda_repository.dart';
import 'package:agenda/features/agenda/domain/appointment.dart';
import 'package:agenda/features/agenda/domain/i_agenda_repository.dart';
import 'package:agenda/features/agenda/domain/objective.dart';
import 'package:agenda/features/agenda/presentation/agenda_provider.dart';
import 'package:agenda/features/intro/presentation/intro_splash.dart';
import 'package:agenda/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Terça-feira, 08/12/2026, 10:15.
final _now = DateTime(2026, 12, 8, 10, 15);

/// Agenda vazia; salvar falha como se estivesse sem internet.
class _OfflineRepository implements IAgendaRepository {
  @override
  Future<List<Appointment>> read() async => const [];

  @override
  Future<Appointment> save(Appointment appointment) =>
      Future.error(const SheetException('Sem conexão com a planilha'));
}

/// Voz falsa: "fala" o próximo texto da lista e para.
class _FakeVoice implements IVoiceInput {
  final said = <String>[];

  @override
  Future<bool> start({
    required void Function(String text, bool isFinal) onText,
    required VoidCallback onDone,
  }) async {
    final text = said.removeAt(0);
    // Parcial e depois final, como no celular.
    onText(text.split(' ').first, false);
    onText(text, true);
    onDone();
    return true;
  }

  @override
  Future<void> stop() async {}
}

Future<void> _openApp(
  WidgetTester tester,
  IAgendaRepository repo, {
  _FakeVoice? voice,
}) async {
  // Celular em pé.
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        todayProvider.overrideWithValue(_now),
        agendaRepositoryProvider.overrideWithValue(repo),
        voiceInputProvider.overrideWithValue(voice ?? _FakeVoice()),
        // A abertura tem os testes dela (intro_test.dart).
        showIntroProvider.overrideWithValue(false),
      ],
      child: const AgendaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _key(String key) => find.byKey(ValueKey(key));

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(_key(key)).controller!.text;

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('tela principal', () {
    testWidgets('uma aba por objetivo, com a contagem', (tester) async {
      await _openApp(tester, SampleAgendaRepository(today: _now));

      expect(find.text('CURTO PRAZO'), findsOneWidget);
      expect(find.text('MÉDIO PRAZO'), findsOneWidget);
      expect(find.text('LONGO PRAZO'), findsOneWidget);
      // Curto: 3 de hoje em diante (o já passado não conta).
      expect(
        find.descendant(of: _key('tab-curto'), matching: find.text('3')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _key('tab-medio'), matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('curto prazo: de hoje em diante, por dia', (tester) async {
      await _openApp(tester, SampleAgendaRepository(today: _now));

      expect(find.text('Hoje'), findsOneWidget);
      expect(find.text('Amanhã'), findsOneWidget);
      expect(find.text('Reunião de exemplo'), findsOneWidget);
      expect(find.text('09:00'), findsOneWidget);
      expect(find.text('14:30'), findsOneWidget);
      expect(find.text('Levar os documentos'), findsOneWidget);
      expect(find.text('Compromisso já passado'), findsNothing);
      expect(find.text('Curso de exemplo'), findsNothing);
    });

    testWidgets('trocar de aba mostra os compromissos daquele objetivo', (
      tester,
    ) async {
      await _openApp(tester, SampleAgendaRepository(today: _now));

      await _tap(tester, _key('tab-medio'));
      expect(find.text('Curso de exemplo'), findsOneWidget);
      expect(find.text('Reunião de exemplo'), findsNothing);
      expect(find.text('quinta-feira, 07/01/2027'), findsOneWidget);

      await _tap(tester, _key('tab-longo'));
      expect(find.text('Viagem de exemplo'), findsOneWidget);
    });

    testWidgets('objetivo sem compromissos mostra o aviso', (tester) async {
      await _openApp(tester, _OfflineRepository());

      expect(
        find.textContaining('Nenhum compromisso de curto prazo'),
        findsOneWidget,
      );
    });
  });

  group('adicionar compromisso', () {
    testWidgets('salva no objetivo da aba e volta para a agenda', (
      tester,
    ) async {
      final repo = SampleAgendaRepository(today: _now);
      await _openApp(tester, repo);

      await _tap(tester, _key('tab-longo'));
      await _tap(tester, find.text('Adicionar compromisso'));
      expect(find.text('Novo compromisso'), findsOneWidget);
      // Já vem no objetivo da aba, hoje, na próxima hora cheia.
      final seg = tester.widget<SegmentedButton<Objective>>(
        find.byType(SegmentedButton<Objective>),
      );
      expect(seg.selected, {Objective.longo});
      expect(find.text('08/12/2026'), findsOneWidget);
      expect(find.text('11:00'), findsOneWidget);

      await tester.enterText(_key('titulo'), '  Comprar um imóvel ');
      await tester.enterText(_key('descricao'), 'Juntar a entrada');
      await _tap(tester, find.text('Salvar'));

      expect(find.text('Novo compromisso'), findsNothing);
      expect(
        find.text('Compromisso adicionado em longo prazo'),
        findsOneWidget,
      );
      expect(find.text('Comprar um imóvel'), findsOneWidget);
      expect(find.text('Juntar a entrada'), findsOneWidget);
      final saved = (await repo.read()).last;
      expect(saved.objective, Objective.longo);
      expect(saved.title, 'Comprar um imóvel');
      expect(saved.start, DateTime(2026, 12, 8, 11));
    });

    testWidgets('escolher outro objetivo no formulário', (tester) async {
      final repo = SampleAgendaRepository(today: _now);
      await _openApp(tester, repo);

      await _tap(tester, find.text('Adicionar compromisso'));
      await _tap(tester, _key('objetivo-medio'));
      await tester.enterText(_key('titulo'), 'Aprender inglês');
      await _tap(tester, find.text('Salvar'));

      expect((await repo.read()).last.objective, Objective.medio);
      // Continua na aba de onde saiu (curto); o novo está em médio.
      expect(find.text('Aprender inglês'), findsNothing);
      await _tap(tester, _key('tab-medio'));
      expect(find.text('Aprender inglês'), findsOneWidget);
    });

    testWidgets('título e descrição por voz: acrescenta no fim', (
      tester,
    ) async {
      final voice = _FakeVoice()
        ..said.addAll([
          'reunião com o contador',
          'levar as notas',
          'e o recibo do aluguel',
        ]);
      final repo = SampleAgendaRepository(today: _now);
      await _openApp(tester, repo, voice: voice);

      await _tap(tester, find.text('Adicionar compromisso'));
      await _tap(tester, _key('voz-titulo'));
      expect(_text(tester, 'titulo'), 'Reunião com o contador');
      await _tap(tester, _key('voz-descricao'));
      expect(_text(tester, 'descricao'), 'Levar as notas');
      await _tap(tester, _key('voz-descricao'));
      expect(
        _text(tester, 'descricao'),
        'Levar as notas. E o recibo do aluguel',
      );
      await _tap(tester, find.text('Salvar'));

      final saved = (await repo.read()).last;
      expect(saved.title, 'Reunião com o contador');
      expect(saved.description, 'Levar as notas. E o recibo do aluguel');
    });

    testWidgets('sem título, não salva', (tester) async {
      final repo = SampleAgendaRepository(today: _now);
      await _openApp(tester, repo);
      final before = (await repo.read()).length;

      await _tap(tester, find.text('Adicionar compromisso'));
      await tester.enterText(_key('titulo'), '   ');
      await _tap(tester, find.text('Salvar'));

      expect(find.text('Escreva ou fale o título'), findsOneWidget);
      expect(find.text('Novo compromisso'), findsOneWidget);
      expect((await repo.read()).length, before);
    });

    testWidgets('sem internet, avisa e continua no formulário', (tester) async {
      await _openApp(tester, _OfflineRepository());

      await _tap(tester, find.text('Adicionar compromisso'));
      await tester.enterText(_key('titulo'), 'Reunião de exemplo');
      await _tap(tester, find.text('Salvar'));

      expect(
        find.text('Não salvou: Sem conexão com a planilha'),
        findsOneWidget,
      );
      expect(find.text('Novo compromisso'), findsOneWidget);
      // O que foi digitado continua lá para tentar de novo.
      expect(_text(tester, 'titulo'), 'Reunião de exemplo');
    });
  });
}
