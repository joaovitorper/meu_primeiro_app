
import 'package:bcrypt/bcrypt.dart';

class SenhaService {
  // Gera um hash seguro da senha.
  static String gerarHash(String senha) {
    if (senha.isEmpty) {
      throw ArgumentError('A senha não pode estar vazia.');
    }

    return BCrypt.hashpw(
      senha,
      BCrypt.gensalt(),
    );
  }

  // Verifica se a senha corresponde ao hash salvo.
  static bool verificarSenha({
    required String senha,
    required String hashSalvo,
  }) {
    if (senha.isEmpty || hashSalvo.isEmpty) {
      return false;
    }

    try {
      return BCrypt.checkpw(
        senha,
        hashSalvo,
      );
    } catch (e) {
      return false;
    }
  }
}
