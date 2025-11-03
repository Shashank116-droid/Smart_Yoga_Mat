import 'dart:async';
import '../models/device_model.dart';

class ClassicBluetoothService {
  final List<BluetoothDevice> _availableDevices = [];
  final StreamController<List<BluetoothDevice>> _scanResultsController =
      StreamController<List<BluetoothDevice>>.broadcast();
  final StreamController<String> _dataController =
      StreamController<String>.broadcast();
  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  bool _isScanning = false;
  bool _isConnected = false;
  Timer? _scanTimer;
  Timer? _dataTimer;

  Stream<List<BluetoothDevice>> get scanResults =>
      _scanResultsController.stream;
  Stream<String> get incomingData => _dataController.stream;
  Stream<bool> get connectionState => _connectionController.stream;
  bool get isScanning => _isScanning;
  bool get isConnected => _isConnected;

  Future<bool> startScan() async {
    try {
      _isScanning = true;
      _availableDevices.clear();

      print('Starting Classic Bluetooth device scan...');

      // Simulate classic Bluetooth device discovery
      _scanTimer = Timer(const Duration(seconds: 3), () {
        _availableDevices.addAll([
          BluetoothDevice(
            id: '00:11:22:33:44:55',
            name: 'YogaMat-Classic',
            type: DeviceType.classic,
          ),
          BluetoothDevice(
            id: '66:77:88:99:AA:BB',
            name: 'ESP32-SPP',
            type: DeviceType.classic,
          ),
        ]);

        _scanResultsController.add(List.from(_availableDevices));
        _isScanning = false;
        print(
            'Classic Bluetooth scan completed. Found ${_availableDevices.length} devices.');
      });

      return true;
    } catch (e) {
      print('Classic BT Scan error: $e');
      _isScanning = false;
      return false;
    }
  }

  Future<void> stopScan() async {
    _isScanning = false;
    _scanTimer?.cancel();
    _scanTimer = null;
    print('Classic Bluetooth scanning stopped');
  }

  Future<bool> connectToDevice(String deviceId) async {
    try {
      print('Connecting to Classic Bluetooth device: $deviceId');

      // Simulate connection process
      await Future.delayed(const Duration(seconds: 2));

      _isConnected = true;
      _connectionController.add(true);

      // Start simulating SPP data stream
      _startSppDataSimulation();

      print('Successfully connected to Classic Bluetooth device');
      return true;
    } catch (e) {
      print('Classic BT Connection error: $e');
      return false;
    }
  }

  void _startSppDataSimulation() {
    // Simulate SPP data stream
    _dataTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_isConnected) {
        timer.cancel();
        return;
      }

      // Simulate SPP data format
      final sppData = '''
      {
        "pressure": ${25.0 + (DateTime.now().millisecond % 20)},
        "posture": "Downward Dog",
        "heart_rate": ${65 + (DateTime.now().second % 35)},
        "temperature": ${26.0 + (DateTime.now().millisecond % 8) / 10},
        "timestamp": "${DateTime.now().toIso8601String()}"
      }
      ''';

      _dataController.add(sppData);
      print('Simulated SPP Data: $sppData');
    });
  }

  Future<bool> sendData(String data) async {
    if (!_isConnected) {
      print('Not connected to any Classic Bluetooth device');
      return false;
    }

    try {
      print('Classic BT Command sent: $data');

      // Simulate SPP command processing
      await Future.delayed(const Duration(milliseconds: 300));
      return true;
    } catch (e) {
      print('Classic BT Send error: $e');
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      await stopScan();
      _isConnected = false;
      _dataTimer?.cancel();
      _dataTimer = null;
      _connectionController.add(false);
      print('Classic Bluetooth Disconnected');
    } catch (e) {
      print('Classic BT Disconnect error: $e');
    }
  }

  void dispose() {
    _scanTimer?.cancel();
    _dataTimer?.cancel();
    _scanResultsController.close();
    _dataController.close();
    _connectionController.close();
  }
}
