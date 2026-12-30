
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Banco {
  static Database? _database;

  // Retorna a conexão com o banco de dados.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Inicializa o banco SQLite.
  Future<Database> _initDatabase() async {
    final caminho = join(
      await getDatabasesPath(),
      'ritmo_unico.db',
    );

    return openDatabase(
      caminho,
      version: 2,
      singleInstance: true,

      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE usuarios (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            nascimento TEXT NOT NULL,
            senha TEXT NOT NULL
          )
        ''');

        await _criarTabelaCorridas(db);
      },

      onUpgrade: (db, versaoAntiga, versaoNova) async {
        if (versaoAntiga < 2) {
          await _criarTabelaCorridas(db);
        }
      },
    );
  }

  // Cria a tabela de corridas.
  Future<void> _criarTabelaCorridas(
    DatabaseExecutor db,
  ) async {
    await db.execute('''
      CREATE TABLE corridas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        usuario_id INTEGER NOT NULL,
        data_hora TEXT NOT NULL,
        distancia_metros REAL NOT NULL,
        tempo_segundos INTEGER NOT NULL,
        ritmo_segundos_km REAL NOT NULL,

        FOREIGN KEY (usuario_id)
        REFERENCES usuarios (id)
        ON DELETE CASCADE
      )
    ''');
  }

  // Fecha a conexão quando necessário.
  Future<void> fecharBanco() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
