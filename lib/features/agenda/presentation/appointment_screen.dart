import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/time/dates.dart';
import '../../../core/voice/voice_input.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../domain/appointment.dart';
import '../domain/objective.dart';
import 'agenda_provider.dart';

/// Adicionar um compromisso: objetivo, título e descrição (os dois também
/// por voz), dia e hora.
class AppointmentScreen extends ConsumerStatefulWidget {
  const AppointmentScreen({super.key, this.objective});

  /// O objetivo já escolhido (o da aba de onde veio); null = curto prazo.
  final Objective? objective;

  @override
  ConsumerState<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends ConsumerState<AppointmentScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  late Objective _objective;
  late DateTime _day;
  late TimeOfDay _time;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _objective = widget.objective ?? Objective.curto;
    // Sugestão: a próxima hora cheia.
    final now = ref.read(todayProvider);
    final next = DateTime(now.year, now.month, now.day, now.hour + 1);
    _day = dateOnly(next);
    _time = TimeOfDay(hour: next.hour, minute: 0);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final today = dateOnly(ref.read(todayProvider));
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 10, 12, 31),
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(agendaRepositoryProvider)
          .save(
            Appointment(
              objective: _objective,
              title: _title.text.trim(),
              start: DateTime(
                _day.year,
                _day.month,
                _day.day,
                _time.hour,
                _time.minute,
              ),
              description: _description.text.trim(),
            ),
          );
      ref.invalidate(agendaProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Compromisso adicionado em ${_objective.label.toLowerCase()}',
          ),
        ),
      );
      if (mounted) context.pop();
    } catch (e, st) {
      AppLogger.error('salvar compromisso', e, st);
      messenger.showSnackBar(
        SnackBar(content: Text('Não salvou: ${AppLogger.short(e)}')),
      );
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final time =
        '${_time.hour.toString().padLeft(2, '0')}:'
        '${_time.minute.toString().padLeft(2, '0')}';
    return AppScaffold(
      title: 'Novo compromisso',
      bottomBar: BottomActions(
        children: [
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: const Text('Salvar'),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Objetivo', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<Objective>(
              showSelectedIcon: false,
              segments: [
                for (final o in Objective.values)
                  ButtonSegment(
                    value: o,
                    label: FittedBox(
                      key: ValueKey('objetivo-${o.name}'),
                      child: Text(o.label),
                    ),
                  ),
              ],
              selected: {_objective},
              onSelectionChanged: (s) => setState(() => _objective = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('titulo'),
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Título',
                suffixIcon: VoiceButton(
                  key: const ValueKey('voz-titulo'),
                  controller: _title,
                ),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Escreva ou fale o título' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('descricao'),
              controller: _description,
              minLines: 3,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Descrição (opcional)',
                alignLabelWithHint: true,
                suffixIcon: VoiceButton(
                  key: const ValueKey('voz-descricao'),
                  controller: _description,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('dia'),
                    onPressed: _pickDay,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(formatDay(_day)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('hora'),
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(time),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
