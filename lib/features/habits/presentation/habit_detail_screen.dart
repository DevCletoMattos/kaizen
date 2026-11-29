import 'package:material_ui/material_ui.dart';

/// Tela 3: detalhe do hábito com sequência e calendário.
///
/// Esqueleto. O conteúdo chega junto com a camada de dados.
class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final int habitId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhe')),
      body: const Center(child: Text('Em construção')),
    );
  }
}
