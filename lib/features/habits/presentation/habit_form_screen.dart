import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../domain/habit.dart';

/// Tela 2: criar ou editar um hábito.
///
/// Por enquanto só valida o nome. Salvar chega junto com a camada de dados.
class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key, this.habitId});

  /// `null` ao criar; o id do hábito ao editar.
  final int? habitId;

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  bool get _isEditing => widget.habitId != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    // TODO(dados): salvar no repositório e voltar para a lista.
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
