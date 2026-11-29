import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Versão do esquema. Ao mudar as tabelas, suba o número e escreva a
/// migração em `onUpgrade` (ver docs/ARCHITECTURE.md, "Modelo de dados").
const databaseVersion = 1;

/// Abre o banco do app no armazenamento privado do aparelho.
Future<Database> openAppDatabase() async {
  final path = join(await getDatabasesPath(), 'kaizen.db');
  return databaseFactory.openDatabase(path, options: databaseOptions());
}

/// Opções usadas pelo app e pelos testes, para que os dois criem o mesmo
/// esquema. Os testes passam `singleInstance: false` para ter um banco em
/// memória novo a cada teste.
OpenDatabaseOptions databaseOptions({bool singleInstance = true}) {
  return OpenDatabaseOptions(
    version: databaseVersion,
    singleInstance: singleInstance,
    // Sem isso o SQLite ignora o ON DELETE CASCADE.
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: _createSchema,
  );
}

Future<void> _createSchema(Database db, int version) async {
  await db.execute('''
    CREATE TABLE habits (
      id            INTEGER PRIMARY KEY AUTOINCREMENT,
      name          TEXT    NOT NULL,
      icon          TEXT    NOT NULL,
      color         TEXT    NOT NULL,
      reminder_time TEXT,
      created_at    TEXT    NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE check_ins (
      habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
      date     TEXT    NOT NULL,
      PRIMARY KEY (habit_id, date)
    )
  ''');
}
