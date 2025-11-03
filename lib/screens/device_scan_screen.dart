import 'package:flutter/material.dart';
import '../bluetooth/bluetooth_controller.dart';
import '../models/device_model.dart';
import '../widgets/device_card.dart';

class DeviceScanScreen extends StatefulWidget {
  final BluetoothController bluetoothController;

  const DeviceScanScreen({super.key, required this.bluetoothController});

  @override
  State<DeviceScanScreen> createState() => _DeviceScanScreenState();
}

class _DeviceScanScreenState extends State<DeviceScanScreen> {
  DeviceType _selectedType = DeviceType.ble;

  @override
  void initState() {
    super.initState();
    _startScanning();
  }

  void _startScanning() {
    widget.bluetoothController.startDeviceScan(type: _selectedType);
  }

  void _stopScanning() {
    widget.bluetoothController.stopDeviceScan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Yoga Mat Devices'),
        actions: [
          IconButton(
            icon: Icon(widget.bluetoothController.isScanning
                ? Icons.stop
                : Icons.search),
            onPressed: () {
              if (widget.bluetoothController.isScanning) {
                _stopScanning();
              } else {
                _startScanning();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Connection Type Selector
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SegmentedButton<DeviceType>(
              segments: const [
                ButtonSegment<DeviceType>(
                  value: DeviceType.ble,
                  label: Text('BLE'),
                  icon: Icon(Icons.bluetooth),
                ),
                ButtonSegment<DeviceType>(
                  value: DeviceType.classic,
                  label: Text('Classic'),
                  icon: Icon(Icons.bluetooth_connected),
                ),
              ],
              selected: {_selectedType},
              onSelectionChanged: (Set<DeviceType> newSelection) {
                setState(() {
                  _selectedType = newSelection.first;
                  _stopScanning();
                  _startScanning();
                });
              },
            ),
          ),

          // Scanning Indicator
          if (widget.bluetoothController.isScanning)
            const LinearProgressIndicator(),

          // Devices List
          Expanded(
            child: AnimatedBuilder(
              animation: widget.bluetoothController,
              builder: (context, child) {
                final devices = widget.bluetoothController.discoveredDevices;

                if (devices.isEmpty && !widget.bluetoothController.isScanning) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bluetooth_disabled,
                            size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No devices found',
                          style: TextStyle(color: Colors.grey),
                        ),
                        Text(
                          'Make sure your yoga mat is in pairing mode',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    return DeviceCard(
                      device: device,
                      onTap: () {
                        widget.bluetoothController.connectToDevice(
                          device,
                          _selectedType,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _stopScanning();
    super.dispose();
  }
}
