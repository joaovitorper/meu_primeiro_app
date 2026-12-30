
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'banco_get.dart';

class PerfilPage extends StatefulWidget {
  final int? usuarioId;

  const PerfilPage({
    super.key,
    this.usuarioId,
  });

  static const Color fundo = Color(0xFF0B0E17);
  static const Color cardCor = Color(0xFF15203F);
  static const Color ciano = Color(0xFF4FC3F7);
  static const Color textoSuave = Color(0xFF9AA3C7);

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final BancoGet _bancoGet = BancoGet();

  Map<String, dynamic>? _usuario;

  int _quantidadeCorridas = 0;
  double _distanciaKm = 0;

  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarPerfil();
  }

  Future<void> _carregarPerfil() async {
    if (widget.usuarioId == null) {
      setState(() {
        _carregando = false;
        _erro = 'Usuário não identificado.';
      });
      return;
    }

    try {
      final usuario = await _bancoGet.buscarUsuarioPorId(
        widget.usuarioId!,
      );

      final estatisticas =
          await _bancoGet.buscarEstatisticasUsuario(
        widget.usuarioId!,
      );

      if (!mounted) return;

      setState(() {
        _usuario = usuario;

        _quantidadeCorridas =
            (estatisticas['quantidade_corridas'] as num).toInt();

        _distanciaKm =
            (estatisticas['distancia_km'] as num).toDouble();

        _carregando = false;

        if (usuario == null) {
          _erro = 'Usuário não encontrado.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _carregando = false;
        _erro = 'Não foi possível carregar o perfil.';
      });

      debugPrint('Erro ao carregar perfil: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final nome = _usuario?['nome']?.toString() ?? '';
    final email = _usuario?['email']?.toString() ?? '';
    final nascimento =
        _usuario?['nascimento']?.toString() ?? '';

    return Scaffold(
      backgroundColor: PerfilPage.fundo,
      appBar: AppBar(
        backgroundColor: PerfilPage.fundo,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Meu Perfil',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _carregando
          ? const Center(
              child: CircularProgressIndicator(
                color: PerfilPage.ciano,
              ),
            )
          : _erro != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                          size: 42,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _erro!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _carregando = true;
                              _erro = null;
                            });
                            _carregarPerfil();
                          },
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  color: PerfilPage.ciano,
                  onRefresh: _carregarPerfil,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    child: Column(
                      children: [
                        // FOTO E DADOS DO USUÁRIO
                        Center(
                          child: Column(
                            children: [
                              const CircleAvatar(
                                radius: 50,
                                backgroundColor: PerfilPage.ciano,
                                child: Icon(
                                  Icons.person,
                                  size: 50,
                                  color: PerfilPage.fundo,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                nome,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                email,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: PerfilPage.textoSuave,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Nascimento: $nascimento',
                                style: GoogleFonts.poppins(
                                  color: PerfilPage.textoSuave,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),

                        // ESTATÍSTICAS
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                'Corridas',
                                '$_quantidadeCorridas',
                                Icons.directions_run,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildStatCard(
                                'Km Totais',
                                _distanciaKm.toStringAsFixed(2),
                                Icons.map,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // MENU
                        _buildMenuItem(
                          icon: Icons.person_outline,
                          title: 'Editar Perfil',
                          onTap: () {
                            _mostrarMensagem(
                              'Edição de perfil será implementada.',
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.settings_outlined,
                          title: 'Configurações',
                          onTap: () {
                            _mostrarMensagem(
                              'Configurações serão integradas.',
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.history,
                          title: 'Histórico de Atividades',
                          onTap: () {
                            _mostrarMensagem(
                              'Histórico será integrado.',
                            );
                          },
                        ),
                        _buildMenuItem(
                          icon: Icons.help_outline,
                          title: 'Ajuda e Suporte',
                          onTap: () {
                            _mostrarMensagem(
                              'Ajuda e suporte em breve.',
                            );
                          },
                        ),
                        const SizedBox(height: 30),

                        // SAIR
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              _mostrarMensagem(
                                'Logout será integrado na etapa correspondente.',
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Colors.redAccent,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              'Terminar Sessão',
                              style: GoogleFonts.poppins(
                                color: Colors.redAccent,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PerfilPage.cardCor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: PerfilPage.ciano,
            size: 24,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: PerfilPage.textoSuave,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: PerfilPage.cardCor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: PerfilPage.ciano,
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: PerfilPage.textoSuave,
        ),
        onTap: onTap,
      ),
    );
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }
}
