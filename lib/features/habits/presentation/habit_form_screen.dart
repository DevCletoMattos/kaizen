import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../domain/habit.dart';
import 'habit_providers.dart';

/// Tela 2: criar ou editar um hábito.
///
/// Por enquanto cria hábitos só com o nome, usando ícone e cor padrão.
/// Escolher ícone e cor e editar um hábito chegam nos próximos PRs.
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
    await ref.read(habitsProvider.notifier).create(_nameController.text);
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
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: _save, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}
