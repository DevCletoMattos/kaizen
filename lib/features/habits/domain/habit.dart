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

  /// Lê um hábito de uma linha da tabela `habits`.
  ///
  /// Ícone ou cor desconhecidos (dado antigo ou corrompido) caem no padrão
  /// em vez de quebrar a tela (ver docs/SECURITY_GUIDELINES.md).
  factory Habit.fromMap(Map<String, Object?> map) {
    final icon = map['icon'] as String?;
    final color = map['color'] as String?;
    return Habit(
      id: map['id']! as int,
      name: map['name']! as String,
      icon: habitIconKeys.contains(icon) ? icon! : defaultHabitIcon,
      color: habitColorKeys.contains(color) ? color! : defaultHabitColor,
      reminderTime: map['reminder_time'] as String?,
      createdAt: DateTime.parse(map['created_at']! as String),
    );
  }

  /// Uma cópia com os campos que a edição muda (US02). O resto, como
  /// [createdAt] e [reminderTime], continua igual.
  Habit copyWith({String? name, String? icon, String? color}) => Habit(
    id: id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    reminderTime: reminderTime,
    createdAt: createdAt,
  );

  /// Converte para uma linha da tabela `habits`.
  ///
  /// O `id` fica de fora porque é gerado pelo banco e usado no `where`.
  Map<String, Object?> toMap() => {
    'name': name,
    'icon': icon,
    'color': color,
    'reminder_time': reminderTime,
    'created_at': createdAt.toIso8601String(),
  };
}

/// Chaves dos ícones que o usuário pode escolher (ver docs/DESIGN_SYSTEM.md).
const habitIconKeys = [
  'water',
  'book',
  'walk',
  'run',
  'sleep',
  'meditation',
  'food',
  'study',
  'music',
  'heart',
];

/// Chaves das cores que o usuário pode escolher (ver docs/DESIGN_SYSTEM.md).
const habitColorKeys = ['green', 'blue', 'purple', 'orange', 'pink', 'teal'];

const defaultHabitIcon = 'heart';
const defaultHabitColor = 'green';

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
