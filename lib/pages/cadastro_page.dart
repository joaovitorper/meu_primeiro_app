
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'dashboard_page.dart';
import 'banco_get.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _nascimentoController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  final BancoGet _bancoGet = BancoGet();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _termsAccepted = false;
  bool _carregando = false;

  static const Color fundo = Color(0xFF0B0E17);
  static const Color cardFundo = Color(0xFF131827);
  static const Color inputFundo = Color(0xFF1A2238);
  static const Color ciano = Color(0xFF4FC3F7);
  static const Color textoSuave = Color(0xFF9AA3C7);

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _nascimentoController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String mensagem, Color cor) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cor,
      ),
    );
  }

  // Validar data no formato dd/MM/yyyy.
  String? _validarNascimento(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Informe sua data de nascimento.';
    }

    final partes = value.split('/');

    if (partes.length != 3) {
      return 'Use o formato dd/MM/aaaa.';
    }

    try {
      final dia = int.parse(partes[0]);
      final mes = int.parse(partes[1]);
      final ano = int.parse(partes[2]);

      final data = DateTime(ano, mes, dia);
      final hoje = DateTime.now();

      if (data.day != dia ||
          data.month != mes ||
          data.year != ano ||
          data.isAfter(hoje)) {
        return 'Informe uma data válida.';
      }

      return null;
    } catch (_) {
      return 'Informe uma data válida.';
    }
  }

  // Abrir calendário.
  Future<void> _selecionarDataNascimento() async {
    final hoje = DateTime.now();

    final dataSelecionada = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: hoje,
      helpText: 'Selecione sua data de nascimento',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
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
      final ano = dataSelecionada.year;

      setState(() {
        _nascimentoController.text = '$dia/$mes/$ano';
      });
    }
  }

  // Criar conta.
  Future<void> _criarConta() async {
    if (_carregando) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_termsAccepted) {
      _mostrarMensagem(
        'Por favor, aceite os termos de uso.',
        Colors.orange,
      );
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      final nome = _nomeController.text.trim();
      final email = _emailController.text.trim().toLowerCase();
      final nascimento = _nascimentoController.text.trim();
      final senha = _senhaController.text;

      // Verificar e-mail existente.
      final usuarioExistente =
          await _bancoGet.buscarPorEmail(email);

      if (!mounted) return;

      if (usuarioExistente != null) {
        _mostrarMensagem(
          'Este e-mail já está cadastrado.',
          Colors.orange,
        );
        return;
      }

      // Salvar usuário e recuperar seu ID.
      final usuarioId = await _bancoGet.inserirUsuario(
        nome: nome,
        email: email,
        nascimento: nascimento,
        senha: senha,
      );

      if (!mounted) return;

      _mostrarMensagem(
        'Conta criada com sucesso!',
        Colors.green,
      );

      await Future.delayed(
        const Duration(milliseconds: 500),
      );

      if (!mounted) return;

      // Abrir Dashboard com os dados do usuário.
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
    } catch (e) {
      debugPrint('Erro ao cadastrar usuário: $e');

      _mostrarMensagem(
        'Não foi possível criar sua conta. Tente novamente.',
        Colors.red,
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
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardFundo,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Form(
                    key: _formKey,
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

                        // Nome.
                        _buildTextField(
                          controller: _nomeController,
                          hintText: 'Nome completo',
                          prefixIcon: Icons.person_outline,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Informe seu nome.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // E-mail.
                        _buildTextField(
                          controller: _emailController,
                          hintText: 'E-mail',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Informe seu e-mail.';
                            }

                            if (!RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(value.trim())) {
                              return 'Informe um e-mail válido.';
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Data de nascimento.
                        _buildTextField(
                          controller: _nascimentoController,
                          hintText: 'Data de nascimento',
                          prefixIcon: Icons.calendar_today_outlined,
                          readOnly: true,
                          onTap: _selecionarDataNascimento,
                          validator: _validarNascimento,
                        ),
                        const SizedBox(height: 12),

                        // Senha.
                        _buildTextField(
                          controller: _senhaController,
                          hintText: 'Senha',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: textoSuave,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword =
                                    !_obscurePassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Informe sua senha.';
                            }

                            if (value.length < 8) {
                              return 'A senha deve ter pelo menos 8 caracteres.';
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Confirmar senha.
                        _buildTextField(
                          controller: _confirmarSenhaController,
                          hintText: 'Confirmar senha',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscureConfirmPassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: textoSuave,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Confirme sua senha.';
                            }

                            if (value != _senhaController.text) {
                              return 'As senhas não são iguais.';
                            }

                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Termos de uso.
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
                                onChanged: _carregando
                                    ? null
                                    : (value) {
                                        setState(() {
                                          _termsAccepted =
                                              value ?? false;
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

                        // Botão criar conta.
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
                            onPressed:
                                _carregando ? null : _criarConta,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              disabledBackgroundColor:
                                  Colors.transparent,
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

                        // Voltar para login.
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
                              onTap: _carregando
                                  ? null
                                  : () => Navigator.pop(context),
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
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _carregando
                      ? null
                      : () => Navigator.pop(context),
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

  // Construção dos campos.
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    bool obscureText = false,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onTap: onTap,
      style: GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 13,
      ),
      validator: validator,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(
          color: textoSuave.withValues(alpha: 0.6),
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
