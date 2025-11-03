import 'dart:async';
import 'dart:convert';
import '../models/device_model.dart';

class BLEService {
  static final BLEService _instance = BLEService._internal();
  factory BLEService() => _instance;
  BLEService._internal();

  final List<BluetoothDevice> _availableDevices = [];
  final StreamController<List<BluetoothDevice>> _scanResultsController =
      StreamController<List<BluetoothDevice>>.broadcast();
  final StreamController<YogaMatData> _dataController =
      StreamController<YogaMatData>.broadcast();

  bool _isScanning = false;
  bool _isConnected = false;
  Timer? _scanTimer;
  Timer? _dataTimer;

  Stream<List<BluetoothDevice>> get availableDevices =>
      _scanResultsController.stream;
  Stream<YogaMatData> get incomingData => _dataController.stream;
  bool get isScanning => _isScanning;
  bool get isConnected => _isConnected;

  Future<bool> startScan(
      {Duration timeout = const Duration(seconds: 10)}) async {
    try {
      _isScanning = true;
      _availableDevices.clear();

      print('Starting BLE device scan...');

      // Simulate BLE device discovery
      _scanTimer = Timer(const Duration(seconds: 2), () {
        _availableDevices.addAll([
          BluetoothDevice(
            id: 'AA:BB:CC:DD:EE:FF',
            name: 'SmartYogaMat-BLE',
            type: DeviceType.ble,
          ),
          BluetoothDevice(
            id: '11:22:33:44:55:66',
            name: 'YogaPro-ESP32',
            type: DeviceType.ble,
          ),
        ]);

        _scanResultsController.add(List.from(_availableDevices));
        _isScanning = false;
        print('BLE scan completed. Found ${_availableDevices.length} devices.');
      });

      return true;
    } catch (e) {
      print('BLE Scan error: $e');
      _isScanning = false;
      return false;
    }
  }

  Future<void> stopScan() async {
    _isScanning = false;
    _scanTimer?.cancel();
    _scanTimer = null;
    print('BLE scanning stopped');
  }

  Future<bool> connectToDevice(BluetoothDevice device) async {
    try {
      print('Connecting to BLE device: ${device.name}');

      // Simulate connection process
      await Future.delayed(const Duration(seconds: 2));

      _isConnected = true;

      // Start simulating data stream
      _startDataSimulation();

      print('Successfully connected to BLE device: ${device.name}');
      return true;
    } catch (e) {
      print('BLE Connection error: $e');
      return false;
    }
  }

  void _startDataSimulation() {
    // Simulate real-time data from ESP32
    _dataTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!_isConnected) {
        timer.cancel();
        return;
      }

      // Generate realistic yoga mat data
      final yogaMatData = YogaMatData(
        pressure: 20.0 + (DateTime.now().millisecond % 30),
        posture: _getRandomPosture(),
        heartRate: 60 + (DateTime.now().second % 40),
        temperature: 25.0 + (DateTime.now().millisecond % 10) / 10,
        timestamp: DateTime.now(),
      );

      _dataController.add(yogaMatData);
      print('Simulated BLE Data: $yogaMatData');
    });
  }

  String _getRandomPosture() {
    final postures = [
      'Mountain Pose',
      'Downward Dog',
      'Warrior II',
      'Tree Pose',
      'Child Pose'
    ];
    return postures[DateTime.now().millisecond % postures.length];
  }

  Future<void> writeControlCommand(String command) async {
    if (!_isConnected) {
      print('Not connected to any BLE device');
      return;
    }

    try {
      print('BLE Command sent: $command');

      // Simulate command processing
      switch (command) {
        case 'START_SESSION':
          print('Starting yoga session on ESP32...');
          break;
        case 'CALIBRATE':
          print('Calibrating yoga mat sensors...');
          break;
        case 'GET_STATUS':
          print('Requesting device status...');
          break;
        case 'STOP_SESSION':
          print('Stopping yoga session...');
          break;
      }

      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      print('BLE Write error: $e');
    }
  }

  Future<void> disconnect() async {
    try {
      await stopScan();
      _isConnected = false;
      _dataTimer?.cancel();
      _dataTimer = null;
      print('BLE Disconnected');
    } catch (e) {
      print('BLE Disconnect error: $e');
    }
  }

  void dispose() {
    _scanTimer?.cancel();
    _dataTimer?.cancel();
    _scanResultsController.close();
    _dataController.close();
  }
}
