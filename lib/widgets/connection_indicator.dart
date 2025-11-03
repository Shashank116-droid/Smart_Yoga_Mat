import 'package:flutter/material.dart';
import '../bluetooth/connection_wrapper.dart' as connection_wrapper;

class ConnectionIndicator extends StatelessWidget {
  final connection_wrapper.ConnectionState state;
  final String deviceName;
  final VoidCallback onRetry;

  const ConnectionIndicator({
    super.key,
    required this.state,
    required this.deviceName,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final (color, icon, text) = _getConnectionInfo();

    return Container(
      padding: const EdgeInsets.all(16),
      color: color.withOpacity(0.1),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deviceName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  text,
                  style: TextStyle(color: color),
                ),
                if (state == connection_wrapper.ConnectionState.reconnecting)
                  const LinearProgressIndicator(),
              ],
            ),
          ),
          if (state == connection_wrapper.ConnectionState.error)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: onRetry,
            ),
        ],
      ),
    );
  }

  (Color, IconData, String) _getConnectionInfo() {
    switch (state) {
      case connection_wrapper.ConnectionState.connected:
        return (Colors.green, Icons.check_circle, 'Connected');
      case connection_wrapper.ConnectionState.connecting:
        return (Colors.blue, Icons.bluetooth, 'Connecting...');
      case connection_wrapper.ConnectionState.reconnecting:
        return (Colors.orange, Icons.refresh, 'Reconnecting...');
      case connection_wrapper.ConnectionState.disconnected:
        return (Colors.grey, Icons.bluetooth_disabled, 'Disconnected');
      case connection_wrapper.ConnectionState.disconnecting:
        return (Colors.orange, Icons.bluetooth_disabled, 'Disconnecting...');
      case connection_wrapper.ConnectionState.error:
        return (Colors.red, Icons.error, 'Connection Error');
    }
  }
}
