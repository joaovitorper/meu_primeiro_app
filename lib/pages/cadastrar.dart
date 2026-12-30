
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'dashboard_page.dart';
import 'banco_get.dart';

class CadastrarPage extends StatefulWidget {
  const CadastrarPage({super.key});

  @override
  State<CadastrarPage> createState() => _CadastrarPageState();
}

class _CadastrarPageState extends State<CadastrarPage> {
  // Controladores dos campos
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nascimentoController =
      TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  final TextEditingController _confirmarSenhaController =
      TextEditingController();

  // Banco de dados
  final BancoGet _bancoGet = BancoGet();

  // Estados da tela
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _termsAccepted = false;
  bool _carregando = false;

  // Cores
  static const Color fundo = Color(0xFF0B0E17);
  static const Color cardFundo = Color(0xFF131827);
  static const Color inputFundo = Color(0xFF1A2238);
  static const Color ciano = Color(0xFF4FC3F7);
  static const Color textoSuave = Color(0xFF9AA3C7);

  // Mensagens
  void _mostrarMensagem(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Selecionar data de nascimento
  Future<void> _selecionarData() async {
    final DateTime? dataSelecionada = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Selecione sua data de nascimento',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: ciano,
              surface: cardFundo,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (dataSelecionada != null && mounted) {
      final dia = dataSelecionada.day.toString().padLeft(2, '0');
      final mes = dataSelecionada.month.toString().padLeft(2, '0');
      final ano = dataSelecionada.year.toString();

      _nascimentoController.text = '$dia/$mes/$ano';
    }
  }

  // Cadastrar usuário
  Future<void> _cadastrarUsuario() async {
    if (_carregando) return;

    final nome = _nomeController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final nascimento = _nascimentoController.text.trim();
    final senha = _senhaController.text;
    final confirmarSenha = _confirmarSenhaController.text;

    // Verificar campos
    if (nome.isEmpty ||
        email.isEmpty ||
        nascimento.isEmpty ||
        senha.isEmpty ||
        confirmarSenha.isEmpty) {
      _mostrarMensagem('Preencha todos os campos.');
      return;
    }

    // Validar e-mail
    final emailValido = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email);

    if (!emailValido) {
      _mostrarMensagem('Digite um e-mail válido.');
      return;
    }

    // Validar senha
    if (senha.length < 8) {
      _mostrarMensagem(
        'A senha deve ter pelo menos 8 caracteres.',
      );
      return;
    }

    // Confirmar senha
    if (senha != confirmarSenha) {
      _mostrarMensagem('As senhas não coincidem.');
      return;
    }

    // Aceitar termos
    if (!_termsAccepted) {
      _mostrarMensagem(
        'Aceite os termos de uso para continuar.',
      );
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      // Verificar se o e-mail já existe
      final usuarioExistente =
          await _bancoGet.buscarPorEmail(email);

      if (usuarioExistente != null) {
        throw Exception('Este e-mail já está cadastrado.');
      }

      // Inserir usuário e recuperar o ID gerado pelo SQLite
      final int usuarioId = await _bancoGet.inserirUsuario(
        nome: nome,
        email: email,
        nascimento: nascimento,
        senha: senha,
      );

      if (!mounted) return;

      // Ir para o Dashboard enviando nome e ID
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardPage(
            usuarioId: usuarioId,
            nomeUsuario: nome,
          ),
        ),
        (route) => false,
      );

      _mostrarMensagem('Conta criada com sucesso!');
    } catch (e) {
      if (!mounted) return;

      _mostrarMensagem(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _nascimentoController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nome do aplicativo
                Text(
                  'Ritmo Único',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Tecnologia para corredores',
                  style: GoogleFonts.poppins(
                    color: ciano,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 20),

                // Card de cadastro
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardFundo,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Crie sua conta',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        'Cadastre-se para acompanhar sua evolução na corrida.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: textoSuave,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Nome
                      _buildTextField(
                        hintText: 'Nome completo',
                        prefixIcon: Icons.person_outline,
                        controller: _nomeController,
                      ),

                      const SizedBox(height: 12),

                      // E-mail
                      _buildTextField(
                        hintText: 'E-mail',
                        prefixIcon: Icons.email_outlined,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 12),

                      // Data de nascimento
                      _buildTextField(
                        hintText: 'Data de nascimento',
                        prefixIcon: Icons.calendar_today_outlined,
                        controller: _nascimentoController,
                        readOnly: true,
                        onTap: _selecionarData,
                        suffixIcon: const Icon(
                          Icons.date_range,
                          color: textoSuave,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Senha
                      _buildTextField(
                        hintText: 'Senha',
                        prefixIcon: Icons.lock_outline,
                        controller: _senhaController,
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: textoSuave,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Confirmar senha
                      _buildTextField(
                        hintText: 'Confirmar senha',
                        prefixIcon: Icons.lock_outline,
                        controller: _confirmarSenhaController,
                        obscureText: _obscureConfirmPassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: textoSuave,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Termos de uso
                      Row(
                        children: [
                          SizedBox(
                            height: 20,
                            width: 20,
                            child: Checkbox(
                              value: _termsAccepted,
                              activeColor: ciano,
                              checkColor: fundo,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  _termsAccepted = value ?? false;
                                });
                              },
                            ),
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              'Aceito os termos de uso da plataforma.',
                              style: GoogleFonts.poppins(
                                color: textoSuave,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Botão de cadastro
                      Container(
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF5B6CFF),
                              Color(0xFF5AD0FF),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: ElevatedButton(
                          onPressed: _carregando
                              ? null
                              : _cadastrarUsuario,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: _carregando
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Criar conta',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Link para entrar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Já possui uma conta? ',
                            style: GoogleFonts.poppins(
                              color: textoSuave,
                              fontSize: 11,
                            ),
                          ),

                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Text(
                              'Entrar',
                              style: GoogleFonts.poppins(
                                color: ciano,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Voltar para o início
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Voltar para o início',
                    style: GoogleFonts.poppins(
                      color: textoSuave,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Campo reutilizável
  Widget _buildTextField({
    required String hintText,
    required IconData prefixIcon,
    required TextEditingController controller,
    bool obscureText = false,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
    VoidCallback? onTap,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      readOnly: readOnly,
      keyboardType: keyboardType,
      onTap: onTap,
      style: GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 13,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(
          color: textoSuave,
          fontSize: 13,
        ),
        prefixIcon: Icon(
          prefixIcon,
          color: textoSuave,
          size: 20,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: inputFundo,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
