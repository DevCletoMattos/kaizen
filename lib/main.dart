import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/habits/data/database.dart';
import 'features/habits/presentation/habit_providers.dart';

Future<void> main() async {
  // Necessário para usar plugins (como o sqflite) antes do runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openAppDatabase();

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: const KaizenApp(),
    ),
  );
}
