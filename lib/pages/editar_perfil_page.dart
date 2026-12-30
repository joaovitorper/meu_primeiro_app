
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EditarPerfilPage extends StatefulWidget {
  const EditarPerfilPage({super.key});

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  // CORES DO APLICATIVO
  static const Color fundo = Color(0xFF0B0E17);
  static const Color cardFundo = Color(0xFF131B2E);
  static const Color ciano = Color(0xFF4FC3F7);
  static const Color textoSuave = Color(0xFF9AA3C7);

  // CONTROLADORES
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _pesoController = TextEditingController();
  final TextEditingController _alturaController = TextEditingController();

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _pesoController.dispose();
    _alturaController.dispose();
    super.dispose();
  }

  // MENSAGEM NA TELA
  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensagem,
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: cardFundo,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // VALIDAR CAMPOS
  void _guardarAlteracoes() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _mostrarMensagem(
      'Dados validados! A integração com o banco será feita na próxima etapa.',
    );
  }

  // CAMPO DE TEXTO
  Widget _campoTexto({
    required String label,
    required String hint,
    required IconData icone,
    required TextEditingController controller,
    TextInputType teclado = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: textoSuave,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: teclado,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14,
          ),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              color: textoSuave.withValues(alpha: 0.55),
              fontSize: 13,
            ),
            prefixIcon: Icon(
              icone,
              color: ciano,
              size: 20,
            ),
            filled: true,
            fillColor: cardFundo,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Colors.white10,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: ciano,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Colors.redAccent,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Colors.redAccent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // FOTO DE PERFIL
  Widget _fotoPerfil() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            color: cardFundo,
            shape: BoxShape.circle,
            border: Border.all(
              color: ciano,
              width: 2,
            ),
          ),
          child: const Icon(
            Icons.person,
            color: Colors.white,
            size: 58,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: ciano,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.camera_alt,
            color: fundo,
            size: 17,
          ),
        ),
      ],
    );
  }

  // BOTÃO GUARDAR
  Widget _botaoGuardar() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF5B6CFF),
              Color(0xFF4FC3F7),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: ciano.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _guardarAlteracoes,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.save_outlined,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                'Guardar Alterações',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 500,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // CABEÇALHO
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.directions_run,
                          color: ciano,
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ritmo Único',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            Text(
                              'Tecnologia para corredores',
                              style: GoogleFonts.poppins(
                                color: textoSuave,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 35),

                    // TÍTULO
                    Text(
                      'MEU PERFIL',
                      style: GoogleFonts.poppins(
                        color: ciano,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Editar Perfil',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Atualize suas informações pessoais e preferências.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: textoSuave,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // FOTO
                    _fotoPerfil(),

                    const SizedBox(height: 32),

                    // CAMPOS
                    _campoTexto(
                      label: 'Nome completo',
                      hint: 'Digite seu nome',
                      icone: Icons.person_outline,
                      controller: _nomeController,
                      validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) {
                          return 'Informe seu nome.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    _campoTexto(
                      label: 'E-mail',
                      hint: 'Digite seu e-mail',
                      icone: Icons.email_outlined,
                      controller: _emailController,
                      teclado: TextInputType.emailAddress,
                      validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) {
                          return 'Informe seu e-mail.';
                        }
                        if (!valor.contains('@') ||
                            !valor.contains('.')) {
                          return 'Digite um e-mail válido.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    _campoTexto(
                      label: 'Peso (kg)',
                      hint: 'Ex.: 70',
                      icone: Icons.monitor_weight_outlined,
                      controller: _pesoController,
                      teclado: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) {
                          return 'Informe seu peso.';
                        }
                        final peso = double.tryParse(
                          valor.replaceAll(',', '.'),
                        );
                        if (peso == null || peso <= 0) {
                          return 'Informe um peso válido.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    _campoTexto(
                      label: 'Altura (m)',
                      hint: 'Ex.: 1.75',
                      icone: Icons.height,
                      controller: _alturaController,
                      teclado: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) {
                          return 'Informe sua altura.';
                        }
                        final altura = double.tryParse(
                          valor.replaceAll(',', '.'),
                        );
                        if (altura == null ||
                            altura <= 0 ||
                            altura > 3) {
                          return 'Informe uma altura válida.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 32),

                    // BOTÃO
                    _botaoGuardar(),

                    const SizedBox(height: 20),

                    Text(
                      'Ritmo Único • Sua evolução começa aqui.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: textoSuave.withValues(alpha: 0.7),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
