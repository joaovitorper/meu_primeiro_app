
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';


class CorridaService {
  StreamSubscription<Position>? _assinaturaGPS;

  Position? _ultimaPosicao;

  double _distanciaMetros = 0;

  bool _corridaAtiva = false;

  double get distanciaMetros => _distanciaMetros;

  bool get corridaAtiva => _corridaAtiva;

  // Verifica GPS e permissões do celular.
  Future<void> verificarPermissoes() async {
    final gpsLigado =
        await Geolocator.isLocationServiceEnabled();

    if (!gpsLigado) {
      throw Exception(
        'Ative a localização do celular para iniciar a corrida.',
      );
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

    if (defaultTargetPlatform == TargetPlatform.android &&
        permissao != LocationPermission.always) {
      await Geolocator.openAppSettings();

      throw Exception(
        'Para acompanhar a corrida com a tela bloqueada, '
        'permita a localização o tempo todo nas configurações.',
      );
    }
  }

  // Configuração de localização.
  LocationSettings _configuracaoGPS() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 3,
        intervalDuration: const Duration(seconds: 2),
        foregroundNotificationConfig:
            const ForegroundNotificationConfig(
          notificationTitle: 'Ritmo Único',
          notificationText:
              'Sua corrida está sendo acompanhada pelo GPS.',
          enableWakeLock: true,
          setOngoing: true,
        ),
      );
    }

    return const LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 3,
    );
  }

  // Iniciar ou retomar o GPS.
  Future<void> iniciarGPS({
    required Function(double distancia) aoAtualizarDistancia,
    Function(String erro)? aoErro,
  }) async {
    await verificarPermissoes();

    await _assinaturaGPS?.cancel();

    // Não zerar a distância ao retomar.
    _ultimaPosicao = null;
    _corridaAtiva = true;

    _assinaturaGPS = Geolocator.getPositionStream(
      locationSettings: _configuracaoGPS(),
    ).listen(
      (Position posicao) {
        if (!_corridaAtiva) return;

        // Ignorar localização muito imprecisa.
        if (posicao.accuracy <= 0 ||
            posicao.accuracy > 25) {
          return;
        }

        final anterior = _ultimaPosicao;

        _ultimaPosicao = posicao;

        if (anterior == null) {
          aoAtualizarDistancia(_distanciaMetros);
          return;
        }

        final distancia = Geolocator.distanceBetween(
          anterior.latitude,
          anterior.longitude,
          posicao.latitude,
          posicao.longitude,
        );

        final segundos = posicao.timestamp
                .difference(anterior.timestamp)
                .inMilliseconds /
            1000;

        // Evitar somar saltos improváveis do GPS.
        final distanciaMaxima = (segundos * 15) + 5;

        if (distancia >= 3 &&
            distancia <= distanciaMaxima) {
          _distanciaMetros += distancia;

          aoAtualizarDistancia(_distanciaMetros);
        }
      },
      onError: (Object erro) {
        aoErro?.call(
          'Erro ao receber localização: $erro',
        );
      },
    );
  }

  // Pausar a corrida.
  Future<void> pausarGPS() async {
    _corridaAtiva = false;

    await _assinaturaGPS?.cancel();

    _assinaturaGPS = null;
    _ultimaPosicao = null;
  }

  // Retomar sem perder a distância acumulada.
  Future<void> continuarGPS({
    required Function(double distancia) aoAtualizarDistancia,
    Function(String erro)? aoErro,
  }) async {
    await iniciarGPS(
      aoAtualizarDistancia: aoAtualizarDistancia,
      aoErro: aoErro,
    );
  }

  // Finalizar o rastreamento.
  Future<void> finalizarGPS() async {
    _corridaAtiva = false;

    await _assinaturaGPS?.cancel();

    _assinaturaGPS = null;
    _ultimaPosicao = null;
  }

  // Zerar os dados para uma nova corrida.
  Future<void> zerarCorrida() async {
    await finalizarGPS();

    _distanciaMetros = 0;
  }

  // Liberar recursos.
  Future<void> dispose() async {
    await finalizarGPS();
  }
}
