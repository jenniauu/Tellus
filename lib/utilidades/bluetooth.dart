import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fb;

class BluetoothService {
  fb.BluetoothDevice? _device;
  List<fb.BluetoothCharacteristic>? _characteristics;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  Future<bool> isBluetoothOn() async {
    return await fb.FlutterBluePlus.adapterState.first ==
        fb.BluetoothAdapterState.on;
  }

  Future<void> scanAndConnect() async {
    if (await fb.FlutterBluePlus.isSupported == false) {
      throw Exception('Bluetooth não suportado neste dispositivo');
    }

    await fb.FlutterBluePlus.stopScan();

    await fb.FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 15),
      androidUsesFineLocation: true,
    );

    debugPrint('🔍 Escaneando dispositivos BLE...');

    final completer = Completer<void>();
    StreamSubscription? subscription;

    subscription = fb.FlutterBluePlus.scanResults.listen((results) {
      for (var result in results) {
        final device = result.device;
        final name = device.platformName;
        debugPrint('📱 Dispositivo encontrado: "$name" (${device.remoteId})');

        if (name.contains('ESP32-NPK') || name.contains('ESP32')) {
          debugPrint('✅ ESP32 encontrado! Conectando...');
          fb.FlutterBluePlus.stopScan();
          subscription?.cancel();
          _connectToDevice(device, completer);
          return;
        }
      }
    });

    Future.delayed(const Duration(seconds: 16), () {
      if (!completer.isCompleted) {
        fb.FlutterBluePlus.stopScan();
        subscription?.cancel();
        completer.completeError(
            'Nenhum dispositivo ESP32 encontrado. Verifique se o sensor está ligado.');
      }
    });

    return completer.future;
  }

  Future<void> _connectToDevice(
      fb.BluetoothDevice device, Completer<void> completer) async {
    try {
      await device.connect(autoConnect: false);
      _device = device;
      _isConnected = true;
      debugPrint('🔗 Conectado ao ${device.platformName}');
      await _discoverServices();
      completer.complete();
    } catch (e) {
      debugPrint('❌ Erro na conexão: $e');
      completer.completeError('Falha na conexão: $e');
    }
  }

  Future<void> _discoverServices() async {
    if (_device == null) return;
    List<fb.BluetoothService> services = await _device!.discoverServices();
    for (fb.BluetoothService service in services) {
      for (fb.BluetoothCharacteristic characteristic
          in service.characteristics) {
        if (characteristic.properties.notify ||
            characteristic.properties.read) {
          _characteristics ??= [];
          _characteristics!.add(characteristic);
          debugPrint('📡 Característica encontrada: ${characteristic.uuid}');
        }
      }
    }
  }

  /// Escuta as notificações do ESP32 (dados enviados via NOTIFY)
  Stream<Map<String, dynamic>> listenToSensorData() async* {
    if (_device == null || _characteristics == null) return;

    fb.BluetoothCharacteristic? notifyChar;
    for (var c in _characteristics!) {
      if (c.uuid.toString().toLowerCase().contains('6e400003')) {
        notifyChar = c;
        break;
      }
    }

    if (notifyChar == null) {
      debugPrint('⚠️ Característica de notificação não encontrada');
      return;
    }

    await notifyChar.setNotifyValue(true);
    debugPrint('📡 Notificações ativadas na característica');

    await for (List<int> bytes in notifyChar.onValueReceived) {
      debugPrint('📨 Bytes brutos recebidos (Notify): $bytes');
      if (bytes.isNotEmpty) {
        yield _parseRawBytes(bytes);
      }
    }
  }

  /// Faz o parsing dos 14 bytes recebidos do sensor
  Map<String, dynamic> _parseRawBytes(List<int> bytes) {
    if (bytes.length < 14) {
      debugPrint('⚠️ Bytes insuficientes: ${bytes.length}');
      return {'N': 0, 'P': 0, 'K': 0, 'pH': 7.0, 'EC': 0, 'T': 0.0, 'H': 0.0};
    }

    double moisture = ((bytes[0] << 8) | bytes[1]) * 0.1;
    double temp = ((bytes[2] << 8) | bytes[3]) * 0.1;
    int ec = (bytes[4] << 8) | bytes[5];
    double ph = ((bytes[6] << 8) | bytes[7]) * 0.1;
    int n = (bytes[8] << 8) | bytes[9];
    int p = (bytes[10] << 8) | bytes[11];
    int k = (bytes[12] << 8) | bytes[13];

    return {
      'N': n,
      'P': p,
      'K': k,
      'pH': double.parse(ph.toStringAsFixed(1)),
      'EC': ec,
      'T': double.parse(temp.toStringAsFixed(1)),
      'H': double.parse(moisture.toStringAsFixed(1)),
    };
  }

  Future<void> disconnect() async {
    if (_device != null) {
      await _device!.disconnect();
      _isConnected = false;
      _device = null;
      _characteristics = null;
      debugPrint('🔌 Desconectado');
    }
  }
}