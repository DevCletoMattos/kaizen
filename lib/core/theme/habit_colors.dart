import 'package:material_ui/material_ui.dart';

/// Cores que o usuário pode escolher para um hábito. A chave é salva no banco.
enum HabitColor { green, blue, purple, orange, pink, teal }

/// A cor do tema atual para a chave [key] salva no banco.
///
/// Chave desconhecida cai no verde, a cor padrão.
Color habitColorOf(ThemeData theme, String key) {
  final color = HabitColor.values.asNameMap()[key] ?? HabitColor.green;
  return theme.extension<HabitColors>()!.of(color);
}

/// Nome de cada cor para o leitor de tela.
String habitColorLabel(String key) => switch (key) {
  'green' => 'Verde',
  'blue' => 'Azul',
  'purple' => 'Roxo',
  'orange' => 'Laranja',
  'pink' => 'Rosa',
  'teal' => 'Azul-petróleo',
  _ => 'Cor',
};

/// Uma versão de cada cor para o tema claro e outra para o escuro,
/// para manter o contraste (ver docs/DESIGN_SYSTEM.md).
@immutable
class HabitColors extends ThemeExtension<HabitColors> {
  const HabitColors(this.colors);

  final Map<HabitColor, Color> colors;

  static const light = HabitColors({
    HabitColor.green: Color(0xFF2E7D5B),
    HabitColor.blue: Color(0xFF1E63B5),
    HabitColor.purple: Color(0xFF6B4FA8),
    HabitColor.orange: Color(0xFFB35A00),
    HabitColor.pink: Color(0xFFA8336B),
    HabitColor.teal: Color(0xFF00696E),
  });

  static const dark = HabitColors({
    HabitColor.green: Color(0xFF7BD3A8),
    HabitColor.blue: Color(0xFFA6C8FF),
    HabitColor.purple: Color(0xFFD2BCFF),
    HabitColor.orange: Color(0xFFFFB77C),
    HabitColor.pink: Color(0xFFFFB0CB),
    HabitColor.teal: Color(0xFF6FD6DC),
  });

  Color of(HabitColor color) => colors[color]!;

  @override
  HabitColors copyWith({Map<HabitColor, Color>? colors}) =>
      HabitColors(colors ?? this.colors);

  @override
  HabitColors lerp(HabitColors? other, double t) {
    if (other == null) return this;
    return HabitColors({
      for (final key in HabitColor.values)
        key: Color.lerp(of(key), other.of(key), t)!,
    });
  }
}
