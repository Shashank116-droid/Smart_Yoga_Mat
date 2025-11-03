import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'ble_service.dart';
import 'classic_bluetooth_service.dart';
import 'connection_wrapper.dart' as connection_wrapper;
import '../models/device_model.dart';

class BluetoothController with ChangeNotifier {
  final BLEService _bleService = BLEService();
  final ClassicBluetoothService _classicService = ClassicBluetoothService();
  final connection_wrapper.ConnectionWrapper _connectionWrapper =
      connection_wrapper.ConnectionWrapper();

  List<BluetoothDevice> _discoveredDevices = [];
  BluetoothDevice? _connectedDevice;
  YogaMatData? _currentData;
  bool _isScanning = false;
  DeviceType _currentConnectionType = DeviceType.ble;
  final List<String> _logMessages = [];

  List<BluetoothDevice> get discoveredDevices => _discoveredDevices;
  BluetoothDevice? get connectedDevice => _connectedDevice;
  YogaMatData? get currentData => _currentData;
  bool get isScanning => _isScanning;
  connection_wrapper.ConnectionState get connectionState =>
      _connectionWrapper.state;
  DeviceType get currentConnectionType => _currentConnectionType;
  List<String> get logMessages => _logMessages;

  BluetoothController() {
    _setupConnectionWrapper();
    _setupDataListeners();
  }

  void _setupConnectionWrapper() {
    _connectionWrapper.onConnect = _performConnection;
    _connectionWrapper.onDisconnect = _performDisconnection;
  }

  void _setupDataListeners() {
    // BLE data
    _bleService.incomingData.listen((YogaMatData data) {
      _currentData = data;
      _addLog('BLE Data: ${data.posture}, ${data.pressure} PSI');
      notifyListeners();
    });

    // Classic Bluetooth data
    _classicService.incomingData.listen((String data) {
      _handleIncomingData(data);
    });

    // BLE devices
    _bleService.availableDevices.listen((List<BluetoothDevice> devices) {
      _updateDiscoveredDevices(devices, DeviceType.ble);
    });

    // Classic Bluetooth devices
    _classicService.scanResults.listen((List<BluetoothDevice> devices) {
      _updateDiscoveredDevices(devices, DeviceType.classic);
    });
  }

  void _updateDiscoveredDevices(
      List<BluetoothDevice> devices, DeviceType type) {
    // Remove old devices of the same type
    _discoveredDevices
        .removeWhere((BluetoothDevice device) => device.type == type);

    // Add new devices
    _discoveredDevices.addAll(devices);
    notifyListeners();
  }

  Future<bool> _performConnection() async {
    if (_connectedDevice == null) return false;

    try {
      bool success = false;

      switch (_currentConnectionType) {
        case DeviceType.ble:
          success = await _bleService.connectToDevice(_connectedDevice!);
          break;
        case DeviceType.classic:
          success = await _classicService.connectToDevice(_connectedDevice!.id);
          break;
        case DeviceType.dual:
          success = await _bleService.connectToDevice(_connectedDevice!);
          if (!success) {
            success =
                await _classicService.connectToDevice(_connectedDevice!.id);
          }
          break;
      }

      if (success) {
        _addLog(
            'Connected to ${_connectedDevice!.name} via ${_currentConnectionType.name}');
        return true;
      }
      _addLog('Failed to connect to ${_connectedDevice!.name}');
      return false;
    } catch (e) {
      _addLog('Connection error: $e');
      return false;
    }
  }

  Future<void> _performDisconnection() async {
    switch (_currentConnectionType) {
      case DeviceType.ble:
        await _bleService.disconnect();
        break;
      case DeviceType.classic:
        await _classicService.disconnect();
        break;
      case DeviceType.dual:
        await _bleService.disconnect();
        await _classicService.disconnect();
        break;
    }

    _connectedDevice = null;
    _currentData = null;
    _addLog('Disconnected from device');
    notifyListeners();
  }

  Future<void> startDeviceScan({DeviceType type = DeviceType.ble}) async {
    _isScanning = true;
    notifyListeners();

    _discoveredDevices.clear();
    _addLog('Starting device scan for ${type.name}...');

    try {
      bool success = false;

      if (type == DeviceType.ble || type == DeviceType.dual) {
        success = await _bleService.startScan();
      }

      if (type == DeviceType.classic || type == DeviceType.dual) {
        final classicSuccess = await _classicService.startScan();
        success = success || classicSuccess;
      }

      if (!success) {
        throw Exception('Failed to start scanning');
      }
    } catch (e) {
      _addLog('Scan error: $e');
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> stopDeviceScan() async {
    _isScanning = false;
    _addLog('Stopped device scan');

    await _bleService.stopScan();
    await _classicService.stopScan();

    notifyListeners();
  }

  Future<void> connectToDevice(BluetoothDevice device, DeviceType type) async {
    _connectedDevice = device;
    _currentConnectionType = type;

    await _connectionWrapper.connect();
    notifyListeners();
  }

  Future<void> disconnect() async {
    await _connectionWrapper.disconnect();
  }

  void _handleIncomingData(String data) {
    try {
      _addLog('Received data: $data');

      // Try to parse as JSON first
      try {
        final Map<String, dynamic> jsonData = json.decode(data);
        _currentData = YogaMatData.fromJson(jsonData);
      } catch (e) {
        // If not JSON, try to parse as raw bytes
        final List<int> bytes = utf8.encode(data);
        _currentData = ESP32DataParser.parseFromBytes(bytes);
      }

      notifyListeners();
    } catch (e) {
      _addLog('Data parsing error: $e');
    }
  }

  Future<void> sendControlCommand(String command) async {
    if (_connectedDevice == null) return;

    try {
      bool success = false;

      switch (_currentConnectionType) {
        case DeviceType.ble:
          await _bleService.writeControlCommand(command);
          success = true;
          break;
        case DeviceType.classic:
          final String formattedCommand = _formatCommandForClassic(command);
          success = await _classicService.sendData(formattedCommand);
          break;
        case DeviceType.dual:
          await _bleService.writeControlCommand(command);
          final String formattedCommand = _formatCommandForClassic(command);
          success = await _classicService.sendData(formattedCommand);
          break;
      }

      if (success) {
        _addLog('Command sent: $command');
      } else {
        _addLog('Failed to send command: $command');
      }
    } catch (e) {
      _addLog('Command send error: $e');
    }
  }

  String _formatCommandForClassic(String command) {
    switch (command) {
      case 'START_SESSION':
        return 'START\n';
      case 'CALIBRATE':
        return 'CALIBRATE\n';
      case 'GET_STATUS':
        return 'STATUS\n';
      case 'STOP_SESSION':
        return 'STOP\n';
      default:
        return '$command\n';
    }
  }

  void retryConnection() {
    _connectionWrapper.triggerRetry();
    _addLog('Retrying connection...');
  }

  void _addLog(String message) {
    _logMessages.add('${DateTime.now().toString().split('.').first}: $message');
    if (_logMessages.length > 50) {
      _logMessages.removeAt(0);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _connectionWrapper.dispose();
    _classicService.dispose();
    _bleService.dispose();
    super.dispose();
  }
}
