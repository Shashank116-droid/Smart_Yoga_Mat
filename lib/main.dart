import 'package:flutter/material.dart';
import 'bluetooth/bluetooth_controller.dart';
import 'screens/device_scan_screen.dart';
import 'screens/device_control_screen.dart';

void main() {
  runApp(const SmartYogaMatApp());
}

class SmartYogaMatApp extends StatelessWidget {
  const SmartYogaMatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Yoga Mat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MainAppScreen(),
    );
  }
}

class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  final BluetoothController bluetoothController = BluetoothController();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          DeviceScanScreen(bluetoothController: bluetoothController),
          DeviceControlScreen(bluetoothController: bluetoothController),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.control_camera),
            label: 'Control',
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    bluetoothController.dispose();
    super.dispose();
  }
}
