import 'package:flutter/material.dart';
import 'package:smart_yoga_mat/models/device_model.dart';
import '../bluetooth/bluetooth_controller.dart';
import '../bluetooth/connection_wrapper.dart' as connection_wrapper;
import '../widgets/connection_indicator.dart';

class DeviceControlScreen extends StatefulWidget {
  final BluetoothController bluetoothController;

  const DeviceControlScreen({super.key, required this.bluetoothController});

  @override
  State<DeviceControlScreen> createState() => _DeviceControlScreenState();
}

class _DeviceControlScreenState extends State<DeviceControlScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yoga Mat Control'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bluetooth_disabled),
            onPressed: () {
              widget.bluetoothController.disconnect();
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.bluetoothController,
        builder: (context, child) {
          final connectedDevice = widget.bluetoothController.connectedDevice;
          final connectionState = widget.bluetoothController.connectionState;
          final currentData = widget.bluetoothController.currentData;

          return Column(
            children: [
              // Connection Status
              ConnectionIndicator(
                state: connectionState,
                deviceName: connectedDevice?.name ?? 'Unknown Device',
                onRetry: () {
                  widget.bluetoothController.retryConnection();
                },
              ),

              // Yoga Mat Data Display
              if (currentData != null) _buildDataDisplay(currentData),

              // Control Buttons
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: [
                    ElevatedButton(
                      onPressed: connectionState ==
                              connection_wrapper.ConnectionState.connected
                          ? () {
                              widget.bluetoothController
                                  .sendControlCommand('START_SESSION');
                            }
                          : null,
                      child: const Text('Start Session'),
                    ),
                    ElevatedButton(
                      onPressed: connectionState ==
                              connection_wrapper.ConnectionState.connected
                          ? () {
                              widget.bluetoothController
                                  .sendControlCommand('CALIBRATE');
                            }
                          : null,
                      child: const Text('Calibrate'),
                    ),
                    ElevatedButton(
                      onPressed: connectionState ==
                              connection_wrapper.ConnectionState.connected
                          ? () {
                              widget.bluetoothController
                                  .sendControlCommand('GET_STATUS');
                            }
                          : null,
                      child: const Text('Get Status'),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        widget.bluetoothController.retryConnection();
                      },
                      child: const Text('Force Reconnect'),
                    ),
                  ],
                ),
              ),

              // Log
              Expanded(
                child: Card(
                  margin: const EdgeInsets.all(16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            'Connection Log',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            reverse: true,
                            itemCount:
                                widget.bluetoothController.logMessages.length,
                            itemBuilder: (context, index) {
                              final messages =
                                  widget.bluetoothController.logMessages;
                              final message = messages.reversed.toList()[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 2.0, horizontal: 8.0),
                                child: Text(
                                  message,
                                  style: const TextStyle(
                                      fontFamily: 'Monospace', fontSize: 12),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDataDisplay(dynamic currentData) {
    // Handle both YogaMatData and simulated data
    double pressure;
    String posture;
    int heartRate;
    double temperature;

    if (currentData is YogaMatData) {
      pressure = currentData.pressure;
      posture = currentData.posture;
      heartRate = currentData.heartRate;
      temperature = currentData.temperature;
    } else {
      // Default values for simulation
      pressure = 25.5;
      posture = 'Mountain Pose';
      heartRate = 72;
      temperature = 26.0;
    }

    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Yoga Mat Data',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDataItem(
                    'Pressure', '${pressure.toStringAsFixed(1)} PSI'),
                _buildDataItem('Posture', posture),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDataItem('Heart Rate', '$heartRate BPM'),
                _buildDataItem(
                    'Temperature', '${temperature.toStringAsFixed(1)}°C'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
