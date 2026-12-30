
import 'package:flutter/material.dart';
import 'package:meu_primeiro_app/pages/login_page.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key});

  @override
  State<ConfiguracoesPage> createState() =>
      _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  bool _notificacoesAtivadas = true;
  bool _modoEscuroAtivado = true;

  static const Color fundo = Color(0xFF0A0E1A);
  static const Color cardFundo = Color(0xFF131B2E);
  static const Color ciano = Color(0xFF00E5FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // CABEÇALHO
              const Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.directions_run,
                      color: Colors.white,
                      size: 28,
                    ),
                    SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ritmo Único',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Tecnologia para corredores',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // TÍTULOS
              const Text(
                'PREFERÊNCIAS',
                style: TextStyle(
                  color: ciano,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Configurações',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Ajuste as definições da sua aplicação e conta.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 24),

              // LISTA DE CONFIGURAÇÕES
              Expanded(
                child: ListView(
                  children: [
                    _buildSectionHeader('Conta'),

                    _buildConfigItem(
                      Icons.person_outline,
                      'Editar Perfil',
                      'Alterar dados pessoais',
                    ),

                    _buildConfigItem(
                      Icons.lock_outline,
                      'Segurança e Senha',
                      'Modificar credenciais de acesso',
                    ),

                    const SizedBox(height: 16),

                    _buildSectionHeader('Preferências'),

                    _buildConfigSwitchItem(
                      Icons.notifications_outlined,
                      'Notificações',
                      'Alertas de treino e metas',
                      _notificacoesAtivadas,
                      (valor) {
                        setState(() {
                          _notificacoesAtivadas = valor;
                        });
                      },
                    ),

                    _buildConfigSwitchItem(
                      Icons.dark_mode_outlined,
                      'Modo Escuro',
                      'Tema visual ativado',
                      _modoEscuroAtivado,
                      (valor) {
                        setState(() {
                          _modoEscuroAtivado = valor;
                        });
                      },
                    ),

                    _buildConfigItem(
                      Icons.language,
                      'Idioma',
                      'Português (Brasil)',
                    ),

                    const SizedBox(height: 16),

                    _buildSectionHeader('Sistema'),

                    _buildConfigItem(
                      Icons.info_outline,
                      'Sobre o Ritmo Único',
                      'Versão 1.0.0',
                    ),

                    const SizedBox(height: 20),

                    // TERMINAR SESSÃO
                    OutlinedButton(
                      onPressed: _confirmarEncerramento,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        side: const BorderSide(
                          color: Colors.redAccent,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Terminar Sessão',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // CABEÇALHO DAS SEÇÕES
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 8,
        top: 4,
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: ciano,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // OPÇÕES DE CONFIGURAÇÃO
  Widget _buildConfigItem(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardFundo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: ciano,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.grey,
          size: 14,
        ),
        onTap: () {
          _mostrarMensagem('$title em desenvolvimento.');
        },
      ),
    );
  }

  // INTERRUPTORES
  Widget _buildConfigSwitchItem(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardFundo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: SwitchListTile(
        secondary: Icon(
          icon,
          color: ciano,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        value: value,
        activeThumbColor: ciano,
        onChanged: onChanged,
      ),
    );
  }

  // CONFIRMAR ENCERRAMENTO DA SESSÃO
  void _confirmarEncerramento() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardFundo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Terminar sessão',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Tem certeza de que deseja sair da sua conta?',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginPage(),
                  ),
                  (route) => false,
                );
              },
              child: const Text(
                'Sair',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // MENSAGENS
  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cardFundo,
      ),
    );
  }
}
