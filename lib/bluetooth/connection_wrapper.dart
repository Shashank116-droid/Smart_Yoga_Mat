import 'dart:async';
import 'package:flutter/foundation.dart';

enum ConnectionState {
  disconnected,
  connecting,
  connected, // Make sure this exists
  disconnecting,
  error,
  reconnecting
}

class ConnectionWrapper with ChangeNotifier {
  ConnectionState _state = ConnectionState.disconnected;
  Timer? _reconnectTimer;
  int _retryCount = 0;
  final int maxRetries = 3;
  final Duration reconnectDelay = const Duration(seconds: 5);
  final Duration connectionTimeout = const Duration(seconds: 10);
  Timer? _connectionTimer;

  ConnectionState get state => _state;
  int get retryCount => _retryCount;

  Future<bool> Function()? onConnect;
  Future<void> Function()? onDisconnect;

  void setState(ConnectionState newState) {
    if (_state != newState) {
      _state = newState;
      notifyListeners();
    }
  }

  Future<void> connect() async {
    if (_state == ConnectionState.connected ||
        _state == ConnectionState.connecting) {
      return;
    }

    _cancelTimers();
    setState(ConnectionState.connecting);

    _connectionTimer = Timer(connectionTimeout, () {
      if (_state == ConnectionState.connecting) {
        _onConnectionTimeout();
      }
    });

    try {
      if (onConnect != null) {
        final success = await onConnect!();
        if (success) {
          _onConnectionSuccess();
        } else {
          _onConnectionFailure();
        }
      }
    } catch (e) {
      _onConnectionFailure();
    }
  }

  Future<void> disconnect() async {
    _cancelTimers();
    setState(ConnectionState.disconnecting);

    try {
      if (onDisconnect != null) {
        await onDisconnect!();
      }
    } catch (e) {
      print('Error during disconnect: $e');
    } finally {
      setState(ConnectionState.disconnected);
      _retryCount = 0;
    }
  }

  void _onConnectionSuccess() {
    _cancelTimers();
    setState(ConnectionState.connected);
    _retryCount = 0;
  }

  void _onConnectionFailure() {
    _cancelTimers();
    if (_retryCount < maxRetries) {
      _scheduleReconnect();
    } else {
      setState(ConnectionState.error);
    }
  }

  void _onConnectionTimeout() {
    _cancelTimers();
    _onConnectionFailure();
  }

  void _scheduleReconnect() {
    setState(ConnectionState.reconnecting);
    _retryCount++;

    _reconnectTimer = Timer(reconnectDelay * _retryCount, () {
      if (_state == ConnectionState.reconnecting) {
        connect();
      }
    });
  }

  void _cancelTimers() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _connectionTimer?.cancel();
    _connectionTimer = null;
  }

  void triggerRetry() {
    if (_state == ConnectionState.error) {
      _retryCount = 0;
      connect();
    }
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }
}
