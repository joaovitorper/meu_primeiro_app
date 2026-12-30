
import 'package:sqflite/sqflite.dart';

import 'banco_dados.dart';
import 'senha_service.dart';

class BancoGet {
  final Banco _banco = Banco();

  // CADASTRAR USUÁRIO
  Future<int> inserirUsuario({
    required String nome,
    required String email,
    required String nascimento,
    required String senha,
  }) async {
    final db = await _banco.database;

    if (nome.trim().isEmpty ||
        email.trim().isEmpty ||
        nascimento.trim().isEmpty ||
        senha.isEmpty) {
      throw ArgumentError('Preencha todos os campos.');
    }

    final emailNormalizado = email.trim().toLowerCase();

    if (!_emailValido(emailNormalizado)) {
      throw ArgumentError('Informe um e-mail válido.');
    }

    final senhaHash = SenhaService.gerarHash(senha);

    return db.insert(
      'usuarios',
      {
        'nome': nome.trim(),
        'email': emailNormalizado,
        'nascimento': nascimento.trim(),
        'senha': senhaHash,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // VALIDAR E-MAIL
  bool _emailValido(String email) {
    return RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email);
  }

  // BUSCAR USUÁRIO PELO E-MAIL
  Future<Map<String, dynamic>?> buscarPorEmail(
    String email,
  ) async {
    final db = await _banco.database;

    final resultado = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (resultado.isEmpty) return null;

    return resultado.first;
  }

  // VERIFICAR SE O E-MAIL ESTÁ CADASTRADO
  Future<bool> verificarEmailCadastrado(
    String email,
  ) async {
    final db = await _banco.database;

    final resultado = await db.query(
      'usuarios',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    return resultado.isNotEmpty;
  }

  // BUSCAR USUÁRIO PELO ID
  Future<Map<String, dynamic>?> buscarUsuarioPorId(
    int usuarioId,
  ) async {
    final db = await _banco.database;

    final resultado = await db.query(
      'usuarios',
      columns: [
        'id',
        'nome',
        'email',
        'nascimento',
      ],
      where: 'id = ?',
      whereArgs: [usuarioId],
      limit: 1,
    );

    if (resultado.isEmpty) return null;

    return resultado.first;
  }

  // ATUALIZAR DADOS DO PERFIL
  Future<int> atualizarPerfil({
    required int usuarioId,
    required String nome,
    required String email,
    required String nascimento,
  }) async {
    if (nome.trim().isEmpty ||
        email.trim().isEmpty ||
        nascimento.trim().isEmpty) {
      throw ArgumentError('Preencha todos os campos.');
    }

    final emailNormalizado = email.trim().toLowerCase();

    if (!_emailValido(emailNormalizado)) {
      throw ArgumentError('Informe um e-mail válido.');
    }

    final db = await _banco.database;

    return db.update(
      'usuarios',
      {
        'nome': nome.trim(),
        'email': emailNormalizado,
        'nascimento': nascimento.trim(),
      },
      where: 'id = ?',
      whereArgs: [usuarioId],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // AUTENTICAR USUÁRIO
  Future<Map<String, dynamic>?> autenticarUsuario({
    required String email,
    required String senha,
  }) async {
    final usuario = await buscarPorEmail(email);

    if (usuario == null) return null;

    final senhaHash = usuario['senha'] as String;

    final senhaValida = SenhaService.verificarSenha(
      senha: senha,
      hashSalvo: senhaHash,
    );

    if (!senhaValida) return null;

    final usuarioSeguro = Map<String, dynamic>.from(usuario);
    usuarioSeguro.remove('senha');

    return usuarioSeguro;
  }

  // ATUALIZAR SENHA COM HASH
  Future<int> atualizarSenha({
    required int usuarioId,
    required String novaSenha,
  }) async {
    if (novaSenha.length < 8) {
      throw ArgumentError(
        'A senha deve possuir pelo menos 8 caracteres.',
      );
    }

    final db = await _banco.database;

    final senhaHash = SenhaService.gerarHash(novaSenha);

    return db.update(
      'usuarios',
      {
        'senha': senhaHash,
      },
      where: 'id = ?',
      whereArgs: [usuarioId],
    );
  }

  // LISTAR USUÁRIOS SEM EXPOR AS SENHAS
  Future<List<Map<String, dynamic>>> listarUsuarios() async {
    final db = await _banco.database;

    return db.query(
      'usuarios',
      columns: [
        'id',
        'nome',
        'email',
        'nascimento',
      ],
      orderBy: 'nome ASC',
    );
  }

  // EXCLUIR USUÁRIO
  Future<int> excluirUsuario(int id) async {
    final db = await _banco.database;

    return db.delete(
      'usuarios',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SALVAR CORRIDA
  Future<int> inserirCorrida({
    required int usuarioId,
    required double distanciaMetros,
    required int tempoSegundos,
    required num ritmoSegundosKm,
    required DateTime dataHora,
  }) async {
    if (distanciaMetros <= 0 ||
        tempoSegundos <= 0 ||
        ritmoSegundosKm <= 0) {
      throw ArgumentError(
        'Os dados da corrida são inválidos.',
      );
    }

    final db = await _banco.database;

    return db.insert(
      'corridas',
      {
        'usuario_id': usuarioId,
        'distancia_metros': distanciaMetros,
        'tempo_segundos': tempoSegundos,
        'ritmo_segundos_km': ritmoSegundosKm.toDouble(),
        'data_hora': dataHora.toIso8601String(),
      },
    );
  }

  // LISTAR CORRIDAS DO USUÁRIO
  Future<List<Map<String, dynamic>>> listarCorridas(
    int usuarioId,
  ) async {
    final db = await _banco.database;

    return db.query(
      'corridas',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'data_hora DESC',
    );
  }

  // EXCLUIR CORRIDA
  Future<int> excluirCorrida({
    required int corridaId,
    required int usuarioId,
  }) async {
    final db = await _banco.database;

    return db.delete(
      'corridas',
      where: 'id = ? AND usuario_id = ?',
      whereArgs: [corridaId, usuarioId],
    );
  }

  // RESUMO DAS CORRIDAS DA SEMANA
  Future<Map<String, dynamic>> buscarResumoSemanal(
    int usuarioId,
  ) async {
    final db = await _banco.database;

    final hoje = DateTime.now();

    final inicioSemana = DateTime(
      hoje.year,
      hoje.month,
      hoje.day,
    ).subtract(
      Duration(days: hoje.weekday - 1),
    );

    final resultado = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(distancia_metros), 0) AS distancia,
        COALESCE(SUM(tempo_segundos), 0) AS tempo,
        COUNT(*) AS quantidade
      FROM corridas
      WHERE usuario_id = ?
      AND data_hora >= ?
      ''',
      [
        usuarioId,
        inicioSemana.toIso8601String(),
      ],
    );

    final dados = resultado.first;

    final distanciaMetros =
        (dados['distancia'] as num).toDouble();

    final tempoSegundos =
        (dados['tempo'] as num).toInt();

    final quantidade =
        (dados['quantidade'] as num).toInt();

    final distanciaKm = distanciaMetros / 1000;

    final calorias = (distanciaKm * 60).round();

    return {
      'distancia_km': distanciaKm,
      'tempo_segundos': tempoSegundos,
      'calorias': calorias,
      'quantidade_corridas': quantidade,
    };
  }

  // ESTATÍSTICAS TOTAIS DO USUÁRIO
  Future<Map<String, dynamic>> buscarEstatisticasUsuario(
    int usuarioId,
  ) async {
    final db = await _banco.database;

    final resultado = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS quantidade_corridas,
        COALESCE(SUM(distancia_metros), 0) AS distancia_total
      FROM corridas
      WHERE usuario_id = ?
      ''',
      [usuarioId],
    );

    final dados = resultado.first;

    final quantidadeCorridas =
        (dados['quantidade_corridas'] as num).toInt();

    final distanciaMetros =
        (dados['distancia_total'] as num).toDouble();

    return {
      'quantidade_corridas': quantidadeCorridas,
      'distancia_km': distanciaMetros / 1000,
    };
  }
}
