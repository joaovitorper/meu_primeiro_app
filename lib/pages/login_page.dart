

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'dashboard_page.dart';
import 'recuperar_senha_page.dart';
import 'cadastro_page.dart';
import 'banco_get.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const Color fundo = Color(0xFF0B0E17);
  static const Color circuloAzul = Color(0xFF15203F);
  static const Color circuloVerde = Color(0xFF1B3242);
  static const Color ciano = Color(0xFF4FC3F7);
  static const Color textoSuave = Color(0xFF9AA3C7);
  static const Color cardFundo = Color(0xFF131B2E);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  final BancoGet _bancoGet = BancoGet();

  bool _senhaVisivel = false;
  bool _carregando = false;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Widget _circulo(double tamanho, Color cor) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: cor,
        shape: BoxShape.circle,
      ),
    );
  }

  void _mostrarMensagem(String mensagem, Color cor) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensagem),
          backgroundColor: cor,
        ),
      );
  }

  String? _validarEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Informe seu e-mail';
    }

    final emailValido = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(value.trim());

    if (!emailValido) {
      return 'Insira um e-mail válido';
    }

    return null;
  }

  String? _validarSenha(String? value) {
    if (value == null || value.isEmpty) {
      return 'Digite sua senha';
    }

    if (value.length < 8) {
      return 'A senha deve ter pelo menos 8 caracteres';
    }

    return null;
  }

  Future<void> _entrar() async {
    if (_carregando) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _carregando = true;
    });

    try {
      final usuario = await _bancoGet.autenticarUsuario(
        email: _emailController.text.trim().toLowerCase(),
        senha: _senhaController.text,
      );

      if (!mounted) return;

      if (usuario == null) {
        _mostrarMensagem(
          'E-mail ou senha incorretos.',
          Colors.redAccent,
        );
        return;
      }

      final id = usuario['id'];
      final nome = usuario['nome'];

      if (id == null || nome == null) {
        _mostrarMensagem(
          'Não foi possível carregar os dados da conta.',
          Colors.redAccent,
        );
        return;
      }

      final int usuarioId = (id as num).toInt();
      final String nomeUsuario = nome.toString();

      _mostrarMensagem(
        'Login realizado com sucesso!',
        Colors.green,
      );

      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardPage(
            usuarioId: usuarioId,
            nomeUsuario: nomeUsuario,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      _mostrarMensagem(
        'Erro ao realizar login. Tente novamente.',
        Colors.redAccent,
      );
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  void _abrirRecuperacao() {
    if (_carregando) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RecuperarSenhaPage(),
      ),
    );
  }

  void _abrirCadastro() {
    if (_carregando) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SignUpPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -120,
            child: _circulo(350, circuloAzul),
          ),
          Positioned(
            bottom: -140,
            left: -110,
            child: _circulo(300, circuloVerde),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 400,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ritmo Único',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tecnologia para corredores',
                        style: GoogleFonts.poppins(
                          color: textoSuave,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: cardFundo,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withValues(
                              alpha: 0.05,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Entrar na conta',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Insira os seus dados para aceder ao painel.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: textoSuave,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 24),

                              // E-MAIL
                              TextFormField(
                                controller: _emailController,
                                enabled: !_carregando,
                                keyboardType:
                                    TextInputType.emailAddress,
                                textInputAction:
                                    TextInputAction.next,
                                autocorrect: false,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'E-mail',
                                  labelStyle: GoogleFonts.poppins(
                                    color: textoSuave,
                                    fontSize: 12,
                                  ),
                                  filled: true,
                                  fillColor: fundo,
                                  prefixIcon: const Icon(
                                    Icons.email_outlined,
                                    color: textoSuave,
                                  ),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: ciano,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                validator: _validarEmail,
                              ),

                              const SizedBox(height: 16),

                              // SENHA
                              TextFormField(
                                controller: _senhaController,
                                enabled: !_carregando,
                                obscureText: !_senhaVisivel,
                                textInputAction:
                                    TextInputAction.done,
                                onFieldSubmitted: (_) => _entrar(),
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Senha',
                                  labelStyle: GoogleFonts.poppins(
                                    color: textoSuave,
                                    fontSize: 12,
                                  ),
                                  filled: true,
                                  fillColor: fundo,
                                  prefixIcon: const Icon(
                                    Icons.lock_outline,
                                    color: textoSuave,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _senhaVisivel
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: textoSuave,
                                      size: 18,
                                    ),
                                    onPressed: _carregando
                                        ? null
                                        : () {
                                            setState(() {
                                              _senhaVisivel =
                                                  !_senhaVisivel;
                                            });
                                          },
                                  ),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: ciano,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                validator: _validarSenha,
                              ),

                              const SizedBox(height: 8),

                              // RECUPERAR SENHA
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _carregando
                                      ? null
                                      : _abrirRecuperacao,
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize:
                                        const Size(50, 30),
                                    tapTargetSize:
                                        MaterialTapTargetSize
                                            .shrinkWrap,
                                  ),
                                  child: Text(
                                    'Esqueceu a senha?',
                                    style: GoogleFonts.poppins(
                                      color: ciano,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // BOTÃO ENTRAR
                              Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient:
                                      const LinearGradient(
                                    colors: [
                                      Color(0xFF5B6CFF),
                                      Color(0xFF5AD0FF),
                                    ],
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(30),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius:
                                        BorderRadius.circular(30),
                                    onTap: _carregando
                                        ? null
                                        : _entrar,
                                    child: Center(
                                      child: _carregando
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child:
                                                  CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Text(
                                              'Entrar',
                                              style:
                                                  GoogleFonts.poppins(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontWeight:
                                                    FontWeight.w600,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // DIVISOR
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: textoSuave.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'ou',
                                      style: GoogleFonts.poppins(
                                        color: textoSuave,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: textoSuave.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // CADASTRO
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Não tem uma conta? ',
                                    style: GoogleFonts.poppins(
                                      color: textoSuave,
                                      fontSize: 12,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _carregando
                                        ? null
                                        : _abrirCadastro,
                                    child: Text(
                                      'Cadastre-se',
                                      style: GoogleFonts.poppins(
                                        color: ciano,
                                        fontSize: 12,
                                        fontWeight:
                                            FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // VOLTAR AO INÍCIO
                      GestureDetector(
                        onTap: _carregando
                            ? null
                            : () => Navigator.pop(context),
                        child: Text(
                          '← Voltar para o início',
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
          ),
        ],
      ),
    );
  }
}
