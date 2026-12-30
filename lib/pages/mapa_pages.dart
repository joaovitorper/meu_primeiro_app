
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'banco_get.dart';

class MapaPage extends StatefulWidget {
  final int? usuarioId;

  const MapaPage({
    super.key,
    this.usuarioId,
  });

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  static const Color fundo = Color(0xFF0B0E17);
  static const Color cardFundo = Color(0xFF131827);
  static const Color ciano = Color(0xFF4FC3F7);
  static const Color textoSuave = Color(0xFF9AA3C7);

  final BancoGet _bancoGet = BancoGet();
  final MapController _mapController = MapController();

  Position? _posicaoAtual;
  Position? _ultimaPosicao;

  StreamSubscription<Position>? _posicaoSubscription;
  Timer? _timer;

  final List<LatLng> _pontosPercorridos = [];

  bool _isCorrendo = false;
  bool _salvandoCorrida = false;
  bool _carregandoLocalizacao = false;
  bool _mapaPronto = false;
  bool _corridaSalva = false;

  double _distanciaMetros = 0;
  Duration _tempoDecorrido = Duration.zero;

  double get _distanciaKm => _distanciaMetros / 1000;

  @override
  void initState() {
    super.initState();
    _obterLocalizacao();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _posicaoSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  // VERIFICAR PERMISSÕES E OBTER LOCALIZAÇÃO
  Future<void> _obterLocalizacao() async {
    if (_carregandoLocalizacao) return;

    setState(() {
      _carregandoLocalizacao = true;
    });

    try {
      final bool servicoAtivo =
          await Geolocator.isLocationServiceEnabled();

      if (!servicoAtivo) {
        throw Exception('Ative o GPS do celular.');
      }

      LocationPermission permissao =
          await Geolocator.checkPermission();

      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }

      if (permissao == LocationPermission.denied) {
        throw Exception(
          'Permissão de localização não concedida.',
        );
      }

      if (permissao == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();

        throw Exception(
          'Libere a localização nas configurações do aplicativo.',
        );
      }

      final Position posicao =
          await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        _posicaoAtual = posicao;
      });

      if (_mapaPronto) {
        _mapController.move(
          LatLng(posicao.latitude, posicao.longitude),
          16,
        );
      }
    } catch (erro) {
      _mostrarMensagem(
        erro.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          _carregandoLocalizacao = false;
        });
      }
    }
  }

  // INICIAR CORRIDA
  Future<void> _iniciarCorrida() async {
    if (_isCorrendo || _salvandoCorrida) return;

    if (widget.usuarioId == null) {
      _mostrarMensagem('Usuário não identificado.');
      return;
    }

    await _obterLocalizacao();

    if (!mounted || _posicaoAtual == null) return;

    await _posicaoSubscription?.cancel();
    _timer?.cancel();

    final posicaoInicial = _posicaoAtual!;

    setState(() {
      _isCorrendo = true;
      _corridaSalva = false;
      _distanciaMetros = 0;
      _tempoDecorrido = Duration.zero;
      _pontosPercorridos.clear();
      _ultimaPosicao = posicaoInicial;

      _pontosPercorridos.add(
        LatLng(
          posicaoInicial.latitude,
          posicaoInicial.longitude,
        ),
      );
    });

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (!mounted || !_isCorrendo) return;

        setState(() {
          _tempoDecorrido += const Duration(seconds: 1);
        });
      },
    );

    const configuracaoGPS = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 3,
    );

    try {
      _posicaoSubscription =
          Geolocator.getPositionStream(
        locationSettings: configuracaoGPS,
      ).listen(
        _atualizarPosicao,
        onError: (Object erro) {
          _tratarErroGPS(erro);
        },
      );

      _mostrarMensagem('Corrida iniciada! Boa corrida!');
    } catch (erro) {
      await _tratarErroGPS(erro);
    }
  }

  // ATUALIZAR POSIÇÃO E DISTÂNCIA
  void _atualizarPosicao(Position posicao) {
    if (!_isCorrendo || !mounted) return;

    // Ignorar posições muito imprecisas.
    if (posicao.accuracy <= 0 || posicao.accuracy > 25) {
      return;
    }

    final anterior = _ultimaPosicao;

    if (anterior != null) {
      final double distancia = Geolocator.distanceBetween(
        anterior.latitude,
        anterior.longitude,
        posicao.latitude,
        posicao.longitude,
      );

      final double segundos = posicao.timestamp
              .difference(anterior.timestamp)
              .inMilliseconds /
          1000;

      // Evitar registrar saltos improváveis do GPS.
      final double distanciaMaxima =
          segundos > 0 ? (segundos * 15) + 5 : 100;

      if (distancia < 3 || distancia > distanciaMaxima) {
        return;
      }

      _distanciaMetros += distancia;
    }

    _ultimaPosicao = posicao;

    final novaPosicao = LatLng(
      posicao.latitude,
      posicao.longitude,
    );

    setState(() {
      _posicaoAtual = posicao;
      _pontosPercorridos.add(novaPosicao);
    });

    if (_mapaPronto) {
      _mapController.move(novaPosicao, 17);
    }
  }

  // TRATAR ERROS DO GPS
  Future<void> _tratarErroGPS(Object erro) async {
    _timer?.cancel();

    await _posicaoSubscription?.cancel();
    _posicaoSubscription = null;

    if (!mounted) return;

    setState(() {
      _isCorrendo = false;
    });

    _mostrarMensagem(
      'O rastreamento GPS foi interrompido: $erro',
    );
  }

  // SALVAR CORRIDA NO SQLITE
  Future<void> _salvarCorrida() async {
    if (_salvandoCorrida || _corridaSalva) return;

    if (widget.usuarioId == null) {
      _mostrarMensagem('Usuário não identificado.');
      return;
    }

    if (_distanciaMetros <= 0 ||
        _tempoDecorrido.inSeconds <= 0) {
      _mostrarMensagem(
        'Distância ou tempo insuficiente para salvar.',
      );
      return;
    }

    setState(() {
      _salvandoCorrida = true;
    });

    try {
      final double ritmoSegundosKm =
          _tempoDecorrido.inSeconds / _distanciaKm;

      await _bancoGet.inserirCorrida(
        usuarioId: widget.usuarioId!,
        distanciaMetros: _distanciaMetros,
        tempoSegundos: _tempoDecorrido.inSeconds,
        ritmoSegundosKm: ritmoSegundosKm,
        dataHora: DateTime.now(),
      );

      if (!mounted) return;

      setState(() {
        _corridaSalva = true;
      });

      _mostrarMensagem('Corrida salva com sucesso!');
    } catch (erro) {
      _mostrarMensagem('Erro ao salvar corrida: $erro');
    } finally {
      if (mounted) {
        setState(() {
          _salvandoCorrida = false;
        });
      }
    }
  }

  // FINALIZAR CORRIDA
  Future<void> _finalizarCorrida() async {
    if (!_isCorrendo || _salvandoCorrida) return;

    _timer?.cancel();

    await _posicaoSubscription?.cancel();
    _posicaoSubscription = null;

    if (!mounted) return;

    setState(() {
      _isCorrendo = false;
    });

    await _salvarCorrida();
  }

  // DESCARTAR E REINICIAR CORRIDA
  Future<void> _reiniciarCorrida() async {
    if (_salvandoCorrida) return;

    _timer?.cancel();

    await _posicaoSubscription?.cancel();
    _posicaoSubscription = null;

    if (!mounted) return;

    setState(() {
      _isCorrendo = false;
      _corridaSalva = false;
      _distanciaMetros = 0;
      _tempoDecorrido = Duration.zero;
      _pontosPercorridos.clear();
      _ultimaPosicao = _posicaoAtual;
    });

    _mostrarMensagem('Dados da corrida reiniciados.');
  }

  // FORMATAR TEMPO
  String _formatarTempo(Duration tempo) {
    final horas =
        tempo.inHours.toString().padLeft(2, '0');

    final minutos =
        (tempo.inMinutes % 60).toString().padLeft(2, '0');

    final segundos =
        (tempo.inSeconds % 60).toString().padLeft(2, '0');

    return '$horas:$minutos:$segundos';
  }

  // FORMATAR DISTÂNCIA
  String _formatarDistancia() {
    return _distanciaKm.toStringAsFixed(2);
  }

  // FORMATAR RITMO
  String _formatarRitmo() {
    if (_distanciaKm <= 0) return '--:--';

    final int segundosPorKm =
        (_tempoDecorrido.inSeconds / _distanciaKm).round();

    final int minutos = segundosPorKm ~/ 60;
    final int segundos = segundosPorKm % 60;

    return '$minutos:${segundos.toString().padLeft(2, '0')}';
  }

  // MOSTRAR MENSAGEM
  void _mostrarMensagem(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cardFundo,
      ),
    );
  }

  // CARD DE MÉTRICA
  Widget _cardMetrica(
    String titulo,
    String valor,
    String unidade,
    IconData icone,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardFundo,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ciano.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: ciano, size: 23),
          const SizedBox(height: 12),
          Text(
            titulo,
            style: const TextStyle(
              color: textoSuave,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            valor,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            unidade,
            style: const TextStyle(
              color: textoSuave,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LatLng centroMapa = _posicaoAtual != null
        ? LatLng(
            _posicaoAtual!.latitude,
            _posicaoAtual!.longitude,
          )
        : const LatLng(-23.0, -45.5);

    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: fundo,
        foregroundColor: Colors.white,
        title: const Text(
          'Minha Corrida',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _carregandoLocalizacao
                ? null
                : _obterLocalizacao,
            icon: const Icon(
              Icons.my_location,
              color: ciano,
            ),
            tooltip: 'Atualizar localização',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // MAPA
            Expanded(
              flex: 5,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: centroMapa,
                    initialZoom: 15,
                    onMapReady: () {
                      _mapaPronto = true;

                      if (_posicaoAtual != null) {
                        _mapController.move(
                          LatLng(
                            _posicaoAtual!.latitude,
                            _posicaoAtual!.longitude,
                          ),
                          16,
                        );
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.example.meu_primeiro_app',
                    ),

                    if (_pontosPercorridos.length > 1)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _pontosPercorridos,
                            strokeWidth: 5,
                            color: ciano,
                          ),
                        ],
                      ),

                    if (_posicaoAtual != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(
                              _posicaoAtual!.latitude,
                              _posicaoAtual!.longitude,
                            ),
                            width: 45,
                            height: 45,
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                        ],
                      ),

                    SimpleAttributionLayer.singleLink(
                      text: '© OpenStreetMap contributors',
                      showFlutterMapPrefix: false,
                    ),
                  ],
                ),
              ),
            ),

            // INFORMAÇÕES DA CORRIDA
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardFundo,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'TEMPO DE CORRIDA',
                            style: TextStyle(
                              color: textoSuave,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _formatarTempo(_tempoDecorrido),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isCorrendo
                                ? 'Corrida em andamento'
                                : _corridaSalva
                                    ? 'Corrida salva com sucesso'
                                    : 'Pronto para correr?',
                            style: const TextStyle(
                              color: ciano,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: _cardMetrica(
                            'Distância',
                            _formatarDistancia(),
                            'quilômetros',
                            Icons.route,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _cardMetrica(
                            'Ritmo',
                            _formatarRitmo(),
                            'min/km',
                            Icons.speed,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // BOTÃO INICIAR
                    if (!_isCorrendo &&
                        _tempoDecorrido.inSeconds == 0)
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: _salvandoCorrida ||
                                  _carregandoLocalizacao
                              ? null
                              : _iniciarCorrida,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('INICIAR CORRIDA'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ciano,
                            foregroundColor: fundo,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),

                    // BOTÃO FINALIZAR
                    if (_isCorrendo)
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: _salvandoCorrida
                              ? null
                              : _finalizarCorrida,
                          icon: const Icon(Icons.stop),
                          label: const Text('FINALIZAR CORRIDA'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),

                    // TENTAR SALVAR NOVAMENTE
                    if (!_isCorrendo &&
                        !_corridaSalva &&
                        _tempoDecorrido.inSeconds > 0)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed:
                              _salvandoCorrida ? null : _salvarCorrida,
                          icon: const Icon(Icons.save),
                          label: const Text('SALVAR CORRIDA'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ciano,
                            foregroundColor: fundo,
                          ),
                        ),
                      ),

                    const SizedBox(height: 10),

                    // NOVA CORRIDA
                    if (!_isCorrendo &&
                        _tempoDecorrido.inSeconds > 0)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _salvandoCorrida
                              ? null
                              : _reiniciarCorrida,
                          icon: const Icon(Icons.refresh),
                          label: const Text('NOVA CORRIDA'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ciano,
                            side: const BorderSide(
                              color: ciano,
                            ),
                          ),
                        ),
                      ),

                    if (_carregandoLocalizacao) ...[
                      const SizedBox(height: 12),
                      const CircularProgressIndicator(
                        color: ciano,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Obtendo localização...',
                        style: TextStyle(color: textoSuave),
                      ),
                    ],

                    if (_salvandoCorrida) ...[
                      const SizedBox(height: 12),
                      const CircularProgressIndicator(
                        color: ciano,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Salvando corrida...',
                        style: TextStyle(color: textoSuave),
                      ),
                    ],

                    const SizedBox(height: 15),

                    const Text(
                      'Ritmo Único • Tecnologia para corredores',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: textoSuave,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
