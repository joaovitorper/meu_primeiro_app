
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../corrida_service.dart';
import 'banco_get.dart';

class CorridaPage extends StatefulWidget {
  final int? usuarioId;

  const CorridaPage({
    super.key,
    this.usuarioId,
  });

  @override
  State<CorridaPage> createState() => _CorridaPageState();
}

class _CorridaPageState extends State<CorridaPage> {
  static const Color fundo = Color(0xFF0B0E17);
  static const Color cardFundo = Color(0xFF131827);
  static const Color ciano = Color(0xFF4FC3F7);
  static const Color textoSuave = Color(0xFF9AA3C7);

  final CorridaService _servico = CorridaService();
  final Stopwatch _cronometro = Stopwatch();
  final BancoGet _bancoGet = BancoGet();

  Timer? _atualizador;

  bool _corridaIniciada = false;
  bool _pausada = false;
  bool _finalizada = false;
  bool _carregando = false;

  double _distanciaMetros = 0;
  Duration _tempo = Duration.zero;

  double get _distanciaKm => _distanciaMetros / 1000;

  String _formatarTempo(Duration duracao) {
    final horas = duracao.inHours;
    final minutos = duracao.inMinutes.remainder(60);
    final segundos = duracao.inSeconds.remainder(60);

    if (horas > 0) {
      return '${horas.toString().padLeft(2, '0')}:'
          '${minutos.toString().padLeft(2, '0')}:'
          '${segundos.toString().padLeft(2, '0')}';
    }

    return '${minutos.toString().padLeft(2, '0')}:'
        '${segundos.toString().padLeft(2, '0')}';
  }

  String get _ritmo {
    if (_distanciaKm <= 0) return '--:--';

    final segundosPorKm = _tempo.inSeconds / _distanciaKm;

    if (!segundosPorKm.isFinite || segundosPorKm < 0) {
      return '--:--';
    }

    final minutos = segundosPorKm ~/ 60;
    final segundos = segundosPorKm.round() % 60;

    return '$minutos:${segundos.toString().padLeft(2, '0')}';
  }

  void _iniciarAtualizador() {
    _atualizador?.cancel();

    _atualizador = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (!mounted || !_cronometro.isRunning) return;

        setState(() {
          _tempo = _cronometro.elapsed;
        });
      },
    );
  }

  void _mostrarMensagem(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cardFundo,
      ),
    );
  }

  Future<void> _iniciarCorrida() async {
    setState(() {
      _carregando = true;
    });

    try {
      await _servico.zerarCorrida();

      await _servico.iniciarGPS(
        aoAtualizarDistancia: (distancia) {
          if (!mounted) return;

          setState(() {
            _distanciaMetros = distancia;
          });
        },
        aoErro: (erro) {
          _mostrarMensagem(erro);
        },
      );

      if (!mounted) return;

      _cronometro
        ..reset()
        ..start();

      setState(() {
        _distanciaMetros = 0;
        _tempo = Duration.zero;
        _corridaIniciada = true;
        _pausada = false;
        _finalizada = false;
        _carregando = false;
      });

      _iniciarAtualizador();
      _mostrarMensagem('Corrida iniciada! Boa corrida!');
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _carregando = false;
      });

      _mostrarMensagem(
        erro.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> _pausarCorrida() async {
    _cronometro.stop();
    _atualizador?.cancel();

    try {
      await _servico.pausarGPS();

      if (!mounted) return;

      setState(() {
        _tempo = _cronometro.elapsed;
        _pausada = true;
      });

      _mostrarMensagem('Corrida pausada.');
    } catch (erro) {
      _mostrarMensagem('Não foi possível pausar: $erro');
    }
  }

  Future<void> _continuarCorrida() async {
    setState(() {
      _carregando = true;
    });

    try {
      await _servico.continuarGPS(
        aoAtualizarDistancia: (distancia) {
          if (!mounted) return;

          setState(() {
            _distanciaMetros = distancia;
          });
        },
        aoErro: (erro) {
          _mostrarMensagem(erro);
        },
      );

      if (!mounted) return;

      _cronometro.start();

      setState(() {
        _pausada = false;
        _carregando = false;
      });

      _iniciarAtualizador();
      _mostrarMensagem('Corrida retomada!');
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _carregando = false;
      });

      _mostrarMensagem(
        erro.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // FINALIZAR E SALVAR CORRIDA NO SQLITE
  Future<void> _finalizarCorrida() async {
    if (_carregando) return;

    _cronometro.stop();
    _atualizador?.cancel();

    setState(() {
      _carregando = true;
      _tempo = _cronometro.elapsed;
    });

    try {
      await _servico.finalizarGPS();

      if (!mounted) return;

      if (widget.usuarioId == null) {
        setState(() {
          _corridaIniciada = false;
          _pausada = false;
          _finalizada = true;
          _carregando = false;
        });

        _mostrarMensagem(
          'Corrida finalizada, mas o usuário não foi identificado.',
        );
        return;
      }

      final int ritmoSegundosKm = _distanciaMetros > 0
          ? (_tempo.inSeconds / _distanciaKm).round()
          : 0;

      await _bancoGet.inserirCorrida(
        usuarioId: widget.usuarioId!,
        distanciaMetros: _distanciaMetros,
        tempoSegundos: _tempo.inSeconds,
        ritmoSegundosKm: ritmoSegundosKm,
        dataHora: DateTime.now(),
      );

      if (!mounted) return;

      setState(() {
        _corridaIniciada = false;
        _pausada = false;
        _finalizada = true;
        _carregando = false;
      });

      _mostrarMensagem('Corrida finalizada e salva com sucesso!');
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _corridaIniciada = false;
        _pausada = false;
        _finalizada = true;
        _carregando = false;
      });

      _mostrarMensagem('Erro ao salvar a corrida: $erro');
    }
  }

  Future<void> _novaCorrida() async {
    await _servico.zerarCorrida();

    if (!mounted) return;

    _cronometro.reset();

    setState(() {
      _distanciaMetros = 0;
      _tempo = Duration.zero;
      _corridaIniciada = false;
      _pausada = false;
      _finalizada = false;
    });
  }

  @override
  void dispose() {
    _atualizador?.cancel();
    _cronometro.stop();
    _servico.dispose();
    super.dispose();
  }

  Widget _cardMedida({
    required String titulo,
    required String valor,
    required String unidade,
    required IconData icone,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: cardFundo,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Icon(icone, color: ciano, size: 25),
            const SizedBox(height: 12),
            Text(
              titulo,
              style: GoogleFonts.poppins(
                color: textoSuave,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              valor,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              unidade,
              style: GoogleFonts.poppins(
                color: textoSuave,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titulo = _finalizada
        ? 'Corrida concluída!'
        : _pausada
            ? 'Corrida pausada'
            : _corridaIniciada
                ? 'Você está correndo!'
                : 'Pronto para correr?';

    final descricao = _finalizada
        ? 'Confira os resultados da sua corrida.'
        : _pausada
            ? 'Descanse um pouco e retome quando quiser.'
            : _corridaIniciada
                ? 'Seu GPS está acompanhando o percurso.'
                : 'Prepare seu tênis e comece uma nova experiência.';

    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: cardFundo,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Nova Corrida',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 15),
              Container(
                width: 115,
                height: 115,
                decoration: BoxDecoration(
                  color: ciano.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ciano.withValues(alpha: 0.30),
                    width: 2,
                  ),
                ),
                child: Icon(
                  _finalizada
                      ? Icons.flag
                      : Icons.directions_run,
                  size: 65,
                  color: ciano,
                ),
              ),
              const SizedBox(height: 25),
              Text(
                titulo,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                descricao,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: textoSuave,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 30),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardFundo,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      color: ciano,
                      size: 28,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'TEMPO DE CORRIDA',
                      style: GoogleFonts.poppins(
                        color: textoSuave,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _formatarTempo(_tempo),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _cardMedida(
                    titulo: 'Distância',
                    valor: _distanciaKm.toStringAsFixed(2),
                    unidade: 'quilômetros',
                    icone: Icons.route,
                  ),
                  const SizedBox(width: 12),
                  _cardMedida(
                    titulo: 'Ritmo',
                    valor: _ritmo,
                    unidade: 'min/km',
                    icone: Icons.speed,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardFundo,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.gps_fixed,
                      color: ciano,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rastreamento GPS',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _corridaIniciada && !_pausada
                                ? 'Acompanhamento ativo'
                                : _pausada
                                    ? 'Acompanhamento pausado'
                                    : _finalizada
                                        ? 'Rastreamento finalizado'
                                        : 'Aguardando início',
                            style: GoogleFonts.poppins(
                              color: textoSuave,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _corridaIniciada && !_pausada
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: _corridaIniciada && !_pausada
                          ? Colors.greenAccent
                          : textoSuave,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              if (!_corridaIniciada && !_finalizada)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _carregando ? null : _iniciarCorrida,
                    icon: _carregando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: fundo,
                            ),
                          )
                        : const Icon(Icons.play_arrow),
                    label: Text(
                      _carregando
                          ? 'Iniciando GPS...'
                          : 'Iniciar Corrida',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ciano,
                      foregroundColor: fundo,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              if (_corridaIniciada && !_pausada) ...[
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _carregando ? null : _pausarCorrida,
                    icon: const Icon(Icons.pause),
                    label: Text(
                      'Pausar Corrida',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ciano,
                      foregroundColor: fundo,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _carregando ? null : _finalizarCorrida,
                    icon: const Icon(Icons.stop),
                    label: const Text('Finalizar Corrida'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ),
              ],
              if (_corridaIniciada && _pausada) ...[
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _carregando ? null : _continuarCorrida,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(
                      _carregando
                          ? 'Retomando GPS...'
                          : 'Continuar Corrida',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ciano,
                      foregroundColor: fundo,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _carregando ? null : _finalizarCorrida,
                    icon: const Icon(Icons.stop),
                    label: const Text('Finalizar Corrida'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ),
              ],
              if (_finalizada)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _novaCorrida,
                    icon: const Icon(Icons.refresh),
                    label: Text(
                      'Nova Corrida',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ciano,
                      foregroundColor: fundo,
                    ),
                  ),
                ),
              const SizedBox(height: 25),
              Text(
                'Ritmo Único • Tecnologia para corredores',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
