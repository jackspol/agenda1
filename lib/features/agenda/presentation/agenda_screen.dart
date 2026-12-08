import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/time/dates.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../domain/appointment.dart';
import '../domain/objective.dart';
import 'agenda_provider.dart';

/// Tela principal: uma aba por objetivo (curto, médio e longo prazo), com
/// os compromissos de hoje em diante, por dia. O botão de adicionar já abre
/// no objetivo da aba.
class AgendaScreen extends ConsumerWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agenda = ref.watch(agendaProvider);
    final items = agenda.value ?? const <Appointment>[];
    return DefaultTabController(
      length: Objective.values.length,
      child: AppScaffold(
        tabs: TabBar(
          tabs: [
            for (final o in Objective.values)
              Tab(
                key: ValueKey('tab-${o.name}'),
                height: 56,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(child: Text(o.label)),
                    // Quantos compromissos tem a aba (de hoje em diante).
                    Text(
                      agenda.hasValue
                          ? '${items.where((a) => a.objective == o).length}'
                          : '–',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
          ],
        ),
        bottomBar: BottomActions(
          children: [
            Builder(
              builder: (context) => FilledButton.icon(
                onPressed: () {
                  final tab = DefaultTabController.of(context).index;
                  context.push('/novo?objetivo=${Objective.values[tab].name}');
                },
                icon: const Icon(Icons.add),
                label: const Text('Adicionar compromisso'),
              ),
            ),
          ],
        ),
        body: agenda.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _Message(
            icon: Icons.cloud_off,
            text: 'Não deu para abrir a agenda.\n${AppLogger.short(e)}',
            action: OutlinedButton(
              onPressed: () => ref.invalidate(agendaProvider),
              child: const Text('Tentar de novo'),
            ),
          ),
          data: (items) => TabBarView(
            children: [
              for (final o in Objective.values)
                _ObjectiveTab(
                  o,
                  items.where((a) => a.objective == o).toList(),
                  today: ref.read(todayProvider),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Os compromissos de um objetivo, por dia.
class _ObjectiveTab extends ConsumerWidget {
  const _ObjectiveTab(this.objective, this.items, {required this.today});

  final Objective objective;
  final List<Appointment> items;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return _Message(
        icon: Icons.event_available,
        text:
            'Nenhum compromisso de ${objective.label.toLowerCase()}.\n'
            'Toque em "Adicionar compromisso".',
      );
    }
    final rows = <Widget>[];
    DateTime? lastDay;
    for (final a in items) {
      final day = dateOnly(a.start);
      if (day != lastDay) {
        rows.add(_DayHeader(dayTitle(day, today)));
        lastDay = day;
      }
      rows.add(_AppointmentCard(a));
    }
    return RefreshIndicator(
      onRefresh: () => ref.refresh(agendaProvider.future),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        children: rows,
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard(this.appointment);

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          leading: Text(
            timeKey(a.start),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          title: Text(a.title),
          subtitle: a.description.isEmpty ? null : Text(a.description),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    );
  }
}
