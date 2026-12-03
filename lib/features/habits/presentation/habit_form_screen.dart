import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/habit_colors.dart';
import '../domain/habit.dart';
import 'habit_providers.dart';
import 'widgets/habit_pickers.dart';

/// Tela 2: criar (US01) ou editar (US02) um hábito: nome, ícone e cor.
///
/// Ao editar, esta parte só espera o hábito chegar do banco. Quem desenha
/// os campos é o [_HabitForm], que já nasce com os valores do hábito.
class HabitFormScreen extends ConsumerWidget {
  const HabitFormScreen({super.key, this.habitId});

  /// `null` ao criar; o id do hábito ao editar.
  final int? habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = habitId;
    if (id == null) return const _HabitForm(initial: null);

    final detail = ref.watch(habitDetailProvider(id));
    // `AsyncValue(value: ...)` também aceita o estado "recarregando com o
    // valor anterior", que acontece logo depois de salvar.
    return switch (detail) {
      AsyncValue(value: final d?) => _HabitForm(initial: d.habit),
      AsyncData() => const _Message('Hábito não encontrado.'),
      AsyncError() => const _Message('Não foi possível carregar este hábito.'),
      _ => const _Message(null),
    };
  }
}

class _HabitForm extends ConsumerStatefulWidget {
  const _HabitForm({required this.initial});

  /// O hábito sendo editado, ou `null` ao criar.
  final Habit? initial;

  @override
  ConsumerState<_HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends ConsumerState<_HabitForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.initial?.name,
  );
  late String _icon = widget.initial?.icon ?? defaultHabitIcon;
  late String _color = widget.initial?.color ?? defaultHabitColor;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(habitsProvider.notifier);
    final initial = widget.initial;
    if (initial == null) {
      await notifier.create(
        name: _nameController.text,
        icon: _icon,
        color: _color,
      );
    } else {
      await notifier.edit(
        initial,
        name: _nameController.text,
        icon: _icon,
        color: _color,
      );
    }
    // A tela pode ter sido fechada enquanto o banco salvava.
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'Novo hábito' : 'Editar hábito'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome'),
              maxLength: habitNameMaxLength,
              textCapitalization: TextCapitalization.sentences,
              validator: validateHabitName,
            ),
            const SizedBox(height: AppSpacing.md),
            const _SectionTitle('Ícone'),
            HabitIconPicker(
              selected: _icon,
              color: habitColorOf(Theme.of(context), _color),
              onChanged: (icon) => setState(() => _icon = icon),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _SectionTitle('Cor'),
            HabitColorPicker(
              selected: _color,
              onChanged: (color) => setState(() => _color = color),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _save, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
  }
}

/// Tela de edição enquanto carrega ([text] `null`) ou quando deu errado.
class _Message extends StatelessWidget {
  const _Message(this.text);

  final String? text;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    return Scaffold(
      appBar: AppBar(title: const Text('Editar hábito')),
      body: Center(
        child: text == null
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(text, textAlign: TextAlign.center),
              ),
      ),
    );
  }
}
