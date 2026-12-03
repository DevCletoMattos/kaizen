import 'package:material_ui/material_ui.dart';

/// O ícone de cada chave salva no banco (ver docs/DESIGN_SYSTEM.md, seção 4).
const _habitIcons = <String, IconData>{
  'water': Icons.water_drop_rounded,
  'book': Icons.menu_book_rounded,
  'walk': Icons.directions_walk_rounded,
  'run': Icons.directions_run_rounded,
  'sleep': Icons.bedtime_rounded,
  'meditation': Icons.self_improvement_rounded,
  'food': Icons.restaurant_rounded,
  'study': Icons.school_rounded,
  'music': Icons.music_note_rounded,
  'heart': Icons.favorite_rounded,
};

/// O ícone da chave [key], ou o ícone padrão se a chave for desconhecida.
IconData habitIconOf(String key) => _habitIcons[key] ?? Icons.favorite_rounded;

/// Nome de cada ícone para o leitor de tela (ver docs/REQUIREMENTS.md,
/// acessibilidade).
const _habitIconLabels = <String, String>{
  'water': 'Água',
  'book': 'Leitura',
  'walk': 'Caminhada',
  'run': 'Corrida',
  'sleep': 'Sono',
  'meditation': 'Meditação',
  'food': 'Alimentação',
  'study': 'Estudo',
  'music': 'Música',
  'heart': 'Coração',
};

/// O nome do ícone [key] para o leitor de tela.
String habitIconLabel(String key) => _habitIconLabels[key] ?? 'Ícone';
