import 'dart:convert';

class BluetoothDevice {
  final String id;
  final String name;
  final DeviceType type;
  final bool isConnected;

  BluetoothDevice({
    required this.id,
    required this.name,
    required this.type,
    this.isConnected = false,
  });

  BluetoothDevice copyWith({
    String? id,
    String? name,
    DeviceType? type,
    bool? isConnected,
  }) {
    return BluetoothDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}

enum DeviceType {
  classic,
  ble,
  dual,
}

class YogaMatData {
  final double pressure;
  final String posture;
  final int heartRate;
  final double temperature;
  final DateTime timestamp;

  YogaMatData({
    required this.pressure,
    required this.posture,
    required this.heartRate,
    required this.temperature,
    required this.timestamp,
  });

  factory YogaMatData.fromJson(Map<String, dynamic> json) {
    return YogaMatData(
      pressure: (json['pressure'] as num).toDouble(),
      posture: json['posture'] as String,
      heartRate: json['heart_rate'] as int,
      temperature: (json['temperature'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pressure': pressure,
      'posture': posture,
      'heart_rate': heartRate,
      'temperature': temperature,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'YogaMatData(pressure: $pressure, posture: $posture, heartRate: $heartRate, temperature: $temperature)';
  }
}

class ESP32DataParser {
  static YogaMatData parseFromBytes(List<int> data) {
    try {
      if (data.isEmpty) {
        return YogaMatData(
          pressure: 0.0,
          posture: 'Unknown',
          heartRate: 0,
          temperature: 0.0,
          timestamp: DateTime.now(),
        );
      }

      // Simple parsing logic - adjust based on your ESP32 data format
      double pressure;
      String posture;
      int heartRate;
      double temperature;

      if (data.length >= 5) {
        // Example format: [pressure_high, pressure_low, posture_code, heart_rate, temperature]
        pressure = (data[0] << 8 | data[1]) / 100.0;
        final postureCode = data[2];
        heartRate = data[3];
        temperature = data[4] / 10.0;

        switch (postureCode) {
          case 1:
            posture = 'Mountain Pose';
            break;
          case 2:
            posture = 'Downward Dog';
            break;
          case 3:
            posture = 'Warrior Pose';
            break;
          case 4:
            posture = 'Tree Pose';
            break;
          case 5:
            posture = 'Child Pose';
            break;
          default:
            posture = 'Unknown Pose';
        }
      } else {
        // Fallback for simple data format
        pressure = data.isNotEmpty ? data[0].toDouble() : 0.0;
        posture = 'Calibrating';
        heartRate = data.length > 1 ? data[1] : 0;
        temperature = data.length > 2 ? data[2].toDouble() : 0.0;
      }

      return YogaMatData(
        pressure: pressure,
        posture: posture,
        heartRate: heartRate,
        temperature: temperature,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      print('Error parsing ESP32 data: $e');
      return YogaMatData(
        pressure: 0.0,
        posture: 'Error',
        heartRate: 0,
        temperature: 0.0,
        timestamp: DateTime.now(),
      );
    }
  }

  static List<int> commandToBytes(String command) {
    switch (command) {
      case 'START_SESSION':
        return [0x53, 0x54, 0x41, 0x52, 0x54]; // 'START' in ASCII
      case 'CALIBRATE':
        return [0x43, 0x41, 0x4C, 0x49, 0x42]; // 'CALIB' in ASCII
      case 'GET_STATUS':
        return [0x53, 0x54, 0x41, 0x54, 0x55, 0x53]; // 'STATUS' in ASCII
      case 'STOP_SESSION':
        return [0x53, 0x54, 0x4F, 0x50]; // 'STOP' in ASCII
      default:
        return utf8.encode(command);
    }
  }
}
