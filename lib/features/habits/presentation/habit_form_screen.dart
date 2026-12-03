import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/habit_colors.dart';
import '../domain/habit.dart';
import 'habit_providers.dart';
import 'widgets/habit_pickers.dart';

/// Tela 2: criar ou editar um hábito.
///
/// Por enquanto só cria: nome, ícone e cor. Editar um hábito chega no
/// próximo PR.
class HabitFormScreen extends ConsumerStatefulWidget {
  const HabitFormScreen({super.key, this.habitId});

  /// `null` ao criar; o id do hábito ao editar.
  final int? habitId;

  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _icon = defaultHabitIcon;
  String _color = defaultHabitColor;

  bool get _isEditing => widget.habitId != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    // TODO(editar): carregar e atualizar o hábito quando _isEditing.
    if (_isEditing) return;
    await ref
        .read(habitsProvider.notifier)
        .create(name: _nameController.text, icon: _icon, color: _color);
    // A tela pode ter sido fechada enquanto o banco salvava.
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar hábito' : 'Novo hábito')),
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
