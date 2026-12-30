
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:meu_primeiro_app/pages/configuracoes_page.dart';
import 'package:meu_primeiro_app/pages/corrida_page.dart';
import 'package:meu_primeiro_app/pages/historico_page.dart';
import 'package:meu_primeiro_app/pages/mapa_pages.dart';
import 'package:meu_primeiro_app/pages/banco_get.dart';

import 'perfil_page.dart';
import 'inicio_page.dart';

class DashboardPage extends StatefulWidget {
  final int? usuarioId;
  final String? nomeUsuario;

  const DashboardPage({
    super.key,
    this.usuarioId,
    this.nomeUsuario,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;

  final BancoGet _bancoGet = BancoGet();

  bool _carregandoResumo = true;

  double _distanciaKm = 0;
  int _tempoSegundos = 0;
  int _calorias = 0;
  int _quantidadeCorridas = 0;

  static const Color fundo = Color(0xFF0B0E17);
  static const Color cardFundo = Color(0xFF131827);
  static const Color ciano = Color(0xFF4FC3F7);
  static const Color textoSuave = Color(0xFF9AA3C7);

  @override
  void initState() {
    super.initState();
    _carregarResumo();
  }

  // CARREGAR RESUMO DAS CORRIDAS
  Future<void> _carregarResumo() async {
    final usuarioId = widget.usuarioId;

    if (usuarioId == null) {
      if (!mounted) return;

      setState(() {
        _carregandoResumo = false;
      });
      return;
    }

    if (mounted) {
      setState(() {
        _carregandoResumo = true;
      });
    }

    try {
      final resumo = await _bancoGet.buscarResumoSemanal(
        usuarioId,
      );

      if (!mounted) return;

      setState(() {
        _distanciaKm =
            (resumo['distancia_km'] as num? ?? 0).toDouble();

        _tempoSegundos =
            (resumo['tempo_segundos'] as num? ?? 0).toInt();

        _calorias =
            (resumo['calorias'] as num? ?? 0).toInt();

        _quantidadeCorridas =
            (resumo['quantidade_corridas'] as num? ?? 0).toInt();

        _carregandoResumo = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _carregandoResumo = false;
      });

      debugPrint('Erro ao carregar resumo: $e');
    }
  }

  // FORMATAR DISTÂNCIA
  String get _distanciaFormatada {
    return '${_distanciaKm.toStringAsFixed(2)} km';
  }

  // FORMATAR TEMPO
  String get _tempoFormatado {
    final horas = _tempoSegundos ~/ 3600;
    final minutos = (_tempoSegundos % 3600) ~/ 60;

    return '${horas}h ${minutos.toString().padLeft(2, '0')}min';
  }

  // ABRIR ABAS
  void _abrirAba(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Atualiza o resumo quando abrir o Dashboard.
    if (index == 1) {
      _carregarResumo();
    }
  }

  // CORPO DO DASHBOARD
  Widget _buildDashboardBody() {
    final String nome =
        widget.nomeUsuario?.trim().isNotEmpty == true
            ? widget.nomeUsuario!.trim()
            : 'corredor';

    final distancia =
        _carregandoResumo ? '...' : _distanciaFormatada;

    final tempo =
        _carregandoResumo ? '...' : _tempoFormatado;

    final calorias =
        _carregandoResumo ? '...' : '$_calorias';

    final progresso = _distanciaKm > 0 ? 1.0 : 0.0;

    return RefreshIndicator(
      onRefresh: _carregarResumo,
      color: ciano,
      backgroundColor: cardFundo,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/img/final_logo.png',
              width: 70,
              height: 70,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: cardFundo,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.directions_run,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 6),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: ciano.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                'Tecnologia para corredores',
                style: GoogleFonts.poppins(
                  color: ciano,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // APRESENTAÇÃO
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardFundo,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SEU DASHBOARD',
                    style: GoogleFonts.poppins(
                      color: ciano,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Olá, $nome!',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Acompanhe seu desempenho e continue evoluindo no seu ritmo.',
                    style: GoogleFonts.poppins(
                      color: textoSuave,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // INDICADORES DA SEMANA
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'DISTÂNCIA',
                    distancia,
                    'Nesta semana',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'TEMPO',
                    tempo,
                    'Tempo corrido',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'CALORIAS',
                    calorias,
                    'Calorias estimadas',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'CORRIDAS',
                    _carregandoResumo
                        ? '...'
                        : '$_quantidadeCorridas',
                    'Nesta semana',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // DESEMPENHO
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardFundo,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DESEMPENHO',
                    style: GoogleFonts.poppins(
                      color: ciano,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sua evolução',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _quantidadeCorridas > 0
                        ? 'Você já realizou $_quantidadeCorridas corrida(s) nesta semana. Continue evoluindo!'
                        : 'Comece sua primeira corrida para acompanhar sua evolução.',
                    style: GoogleFonts.poppins(
                      color: textoSuave,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progresso,
                      backgroundColor: const Color(0xFF1A2238),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(ciano),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Corridas realizadas',
                        style: GoogleFonts.poppins(
                          color: textoSuave,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        _carregandoResumo
                            ? '...'
                            : '$_quantidadeCorridas',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // BOTÕES
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Container(
                    height: 48,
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
                      onPressed: () => _abrirAba(2),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.directions_run,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Iniciar corrida',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => _abrirAba(3),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.1),
                          width: 1.5,
                        ),
                        backgroundColor: cardFundo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.bar_chart,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Ver histórico',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // CARD DE MÉTRICA
  Widget _buildMetricCard(
    String title,
    String value,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardFundo,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              color: ciano,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              color: textoSuave,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> telas = [
      const InicioPage(),

      _buildDashboardBody(),

      CorridaPage(
        usuarioId: widget.usuarioId,
      ),

      HistoricoPage(
        usuarioId: widget.usuarioId,
      ),

      // MAPA RECEBE O ID DO USUÁRIO
      MapaPage(
        usuarioId: widget.usuarioId,
      ),

      const PerfilPage(),

      const ConfiguracoesPage(),
    ];

    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: telas,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cardFundo,
          border: Border(
            top: BorderSide(
              color: Colors.white.withValues(alpha: 0.05),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _abrirAba,
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: ciano,
          unselectedItemColor: textoSuave,
          selectedLabelStyle: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.directions_run),
              label: 'Corrida',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'Histórico',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              label: 'Mapa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Perfil',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              label: 'Configurações',
            ),
          ],
        ),
      ),
    );
  }
}
