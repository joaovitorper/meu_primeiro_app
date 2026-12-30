
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'cadastro_page.dart';
import 'login_page.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  // CORES DO APLICATIVO
  static const Color fundo = Color(0xFF0B0E17);
  static const Color azul = Color(0xFF15203F);
  static const Color verde = Color(0xFF1B3242);
  static const Color ciano = Color(0xFF4FC3F7);
  static const Color textoSuave = Color(0xFF9AA3C7);

  // ESTILO DOS TEXTOS
  TextStyle _estiloTexto({
    required Color cor,
    required double tamanho,
    required FontWeight peso,
  }) {
    return GoogleFonts.poppins(
      color: cor,
      fontSize: tamanho,
      fontWeight: peso,
    );
  }

  // CÍRCULOS DECORATIVOS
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

  // NAVEGAÇÃO PARA O LOGIN
  void _abrirLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
    );
  }

  // NAVEGAÇÃO PARA O CADASTRO
  void _abrirCadastro(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SignUpPage(),
      ),
    );
  }

  // BOTÃO ENTRAR
  Widget _botaoEntrar(BuildContext context) {
    return SizedBox(
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF5B6CFF),
              Color(0xFF5AD0FF),
            ],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: ciano.withValues(alpha: 0.20),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () => _abrirLogin(context),
            child: Center(
              child: Text(
                'Entrar',
                style: _estiloTexto(
                  cor: Colors.white,
                  tamanho: 14,
                  peso: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // BOTÃO CRIAR CONTA
  Widget _botaoCriarConta(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: () => _abrirCadastro(context),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(
            color: ciano,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          'Criar conta',
          style: _estiloTexto(
            cor: ciano,
            tamanho: 14,
            peso: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // LOGO DO APLICATIVO
  Widget _logo() {
    return Image.asset(
      'assets/img/final_logo.png',
      width: 125,
      height: 125,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 125,
          height: 125,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.directions_run,
            size: 58,
            color: ciano,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      body: Stack(
        children: [
          // ELEMENTOS DECORATIVOS DE FUNDO
          Positioned(
            top: 80,
            left: -170,
            child: _circulo(380, azul),
          ),
          Positioned(
            bottom: -140,
            right: -110,
            child: _circulo(300, verde),
          ),

          // CONTEÚDO DA TELA
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 30,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // LOGO
                      _logo(),

                      const SizedBox(height: 18),

                      // NOME
                      Text(
                        'Ritmo Único',
                        textAlign: TextAlign.center,
                        style: _estiloTexto(
                          cor: Colors.white,
                          tamanho: 32,
                          peso: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // SUBTÍTULO
                      Text(
                        'Tecnologia para corredores',
                        textAlign: TextAlign.center,
                        style: _estiloTexto(
                          cor: ciano,
                          tamanho: 14,
                          peso: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 22),

                      // DESCRIÇÃO
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        child: Text(
                          'Tecnologia para evoluir sem perder quem você é. '
                          'Descubra seu ritmo, acompanhe sua evolução e '
                          'alcance seus objetivos com inteligência.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: textoSuave,
                            fontSize: 13,
                            height: 1.7,
                          ),
                        ),
                      ),

                      const SizedBox(height: 38),

                      // BOTÕES
                      Row(
                        children: [
                          Expanded(
                            child: _botaoEntrar(context),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _botaoCriarConta(context),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // RODAPÉ
                      Text(
                        'Sua evolução começa aqui.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: textoSuave.withValues(alpha: 0.75),
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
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
