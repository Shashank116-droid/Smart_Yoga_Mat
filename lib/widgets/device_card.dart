import 'package:flutter/material.dart';
import '../models/device_model.dart';

class DeviceCard extends StatelessWidget {
  final BluetoothDevice device;
  final VoidCallback onTap;

  const DeviceCard({
    super.key,
    required this.device,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(
          device.type == DeviceType.ble
              ? Icons.bluetooth
              : Icons.bluetooth_connected,
          color: Theme.of(context).primaryColor,
        ),
        title: Text(device.name),
        subtitle: Text(
          device.type == DeviceType.ble ? 'BLE Device' : 'Classic Bluetooth',
        ),
        trailing: device.isConnected
            ? const Icon(Icons.check_circle, color: Colors.green)
            : const Icon(Icons.radio_button_unchecked),
        onTap: onTap,
      ),
    );
  }
}
