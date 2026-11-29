/// Um hábito diário criado pelo usuário.
///
/// [icon] e [color] são chaves de listas fixas (ver docs/DESIGN_SYSTEM.md).
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
    this.reminderTime,
  });

  final int id;
  final String name;
  final String icon;
  final String color;

  /// Horário do lembrete no formato `HH:mm`, ou `null` se não houver.
  final String? reminderTime;
  final DateTime createdAt;
}

/// Tamanho máximo do nome de um hábito.
const habitNameMaxLength = 40;

/// Valida o nome de um hábito. Retorna a mensagem de erro ou `null` se for válido.
String? validateHabitName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Dê um nome ao hábito';
  if (name.length > habitNameMaxLength) {
    return 'Use no máximo $habitNameMaxLength caracteres';
  }
  return null;
}
