
import 'package:flutter/material.dart';

import 'banco_get.dart';

class HistoricoPage extends StatefulWidget {
  final int? usuarioId;

  const HistoricoPage({
    super.key,
    this.usuarioId,
  });

  @override
  State<HistoricoPage> createState() => _HistoricoPageState();
}

class _HistoricoPageState extends State<HistoricoPage> {
  static const Color fundo = Color(0xFF0A0E1A);
  static const Color cardFundo = Color(0xFF131B2E);
  static const Color ciano = Color(0xFF00E5FF);

  final BancoGet _bancoGet = BancoGet();

  List<Map<String, dynamic>> _corridas = [];

  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarCorridas();
  }

  Future<void> _carregarCorridas() async {
    if (widget.usuarioId == null) {
      setState(() {
        _carregando = false;
        _erro = 'Usuário não identificado.';
      });
      return;
    }

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final resultado = await _bancoGet.listarCorridas(
        widget.usuarioId!,
      );

      if (!mounted) return;

      setState(() {
        _corridas = resultado;
        _carregando = false;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _erro = 'Não foi possível carregar o histórico.';
        _carregando = false;
      });
    }
  }

  String _formatarData(dynamic valor) {
    final data = DateTime.tryParse(valor.toString());

    if (data == null) return 'Data não disponível';

    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final ano = data.year;

    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$ano às $hora:$minuto';
  }

  String _formatarTempo(dynamic valor) {
    final segundos = (valor as num).toInt();

    final horas = segundos ~/ 3600;
    final minutos = (segundos % 3600) ~/ 60;
    final restante = segundos % 60;

    if (horas > 0) {
      return '${horas.toString().padLeft(2, '0')}:'
          '${minutos.toString().padLeft(2, '0')}:'
          '${restante.toString().padLeft(2, '0')}';
    }

    return '${minutos.toString().padLeft(2, '0')}:'
        '${restante.toString().padLeft(2, '0')}';
  }

  String _formatarRitmo(dynamic valor) {
    final segundos = (valor as num).toInt();

    if (segundos <= 0) return '--:--';

    final minutos = segundos ~/ 60;
    final restante = segundos % 60;

    return '$minutos:${restante.toString().padLeft(2, '0')} /km';
  }

  Future<void> _excluirCorrida(int corridaId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: cardFundo,
          title: const Text(
            'Excluir corrida?',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Deseja realmente excluir este registro?',
            style: TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Excluir',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirmar != true || widget.usuarioId == null) return;

    try {
      await _bancoGet.excluirCorrida(
        corridaId: corridaId,
        usuarioId: widget.usuarioId!,
      );

      await _carregarCorridas();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Corrida excluída com sucesso!'),
        ),
      );
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível excluir a corrida.'),
        ),
      );
    }
  }

  Widget _mensagemVazia() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.directions_run,
            color: ciano,
            size: 55,
          ),
          SizedBox(height: 15),
          Text(
            'Nenhuma corrida registrada',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Suas corridas aparecerão aqui.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _cardCorrida(Map<String, dynamic> corrida) {
    final distancia =
        (corrida['distancia_metros'] as num).toDouble() / 1000;

    final tempo = corrida['tempo_segundos'];
    final ritmo = corrida['ritmo_segundos_km'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardFundo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ciano.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.directions_run,
              color: ciano,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatarData(corrida['data_hora']),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ritmo: ${_formatarRitmo(ritmo)}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tempo: ${_formatarTempo(tempo)}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${distancia.toStringAsFixed(2)} km',
                style: const TextStyle(
                  color: ciano,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              IconButton(
                onPressed: () {
                  _excluirCorrida(corrida['id'] as int);
                },
                tooltip: 'Excluir corrida',
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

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
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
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
              const Text(
                'REGISTROS',
                style: TextStyle(
                  color: ciano,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Histórico de Corridas',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Acompanhe seu progresso e desempenho.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _carregando
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: ciano,
                        ),
                      )
                    : _erro != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _erro!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _carregarCorridas,
                                  child: const Text('Tentar novamente'),
                                ),
                              ],
                            ),
                          )
                        : _corridas.isEmpty
                            ? _mensagemVazia()
                            : RefreshIndicator(
                                color: ciano,
                                onRefresh: _carregarCorridas,
                                child: ListView.builder(
                                  itemCount: _corridas.length,
                                  itemBuilder: (context, index) {
                                    return _cardCorrida(
                                      _corridas[index],
                                    );
                                  },
                                ),
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
