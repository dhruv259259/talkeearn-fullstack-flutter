import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../core/constants/app_constants.dart';
import '../../core/storage/secure_storage_service.dart';

class SocketService {
  final SecureStorageService _storage;
  io.Socket? _socket;
  
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  final _balanceController = StreamController<double>.broadcast();
  final _statusController = StreamController<Map<String, dynamic>>.broadcast();
  final _callController = StreamController<Map<String, dynamic>>.broadcast();
  final _billingController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  Stream<double> get balanceStream => _balanceController.stream;
  Stream<Map<String, dynamic>> get statusStream => _statusController.stream;
  Stream<Map<String, dynamic>> get callStream => _callController.stream;
  Stream<Map<String, dynamic>> get billingStream => _billingController.stream;

  SocketService(this._storage);

  Future<void> connect() async {
    if (_socket?.connected ?? false) return;

    final token = await _storage.getToken();
    
    _socket = io.io(
      AppConstants.baseUrl.replaceAll('/v1', ''), // Socket usually on root
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint('Socket Connected');
    });

    _socket!.on('message_received', (data) {
      _messageController.add(data as Map<String, dynamic>);
    });

    _socket!.on('updated_balance', (data) {
      final balance = (data as Map<String, dynamic>)['balance'];
      if (balance != null) {
        _balanceController.add((balance as num).toDouble());
      }
    });

    _socket!.on('message_status_update', (data) {
      _statusController.add(data as Map<String, dynamic>);
    });

    // Call Signaling Events
    final callEvents = [
      'incoming_call',
      'call_ringing',
      'call_accepted',
      'call_declined',
      'call_ended',
      'call_expired',
    ];

    for (final event in callEvents) {
      _socket!.on(event, (data) {
        _callController.add(data as Map<String, dynamic>);
      });
    }

    // Billing & Lifecycle Events
    final billingEvents = [
      'billing_tick',
      'low_balance_warning',
      'host_earnings_updated',
      'auto_call_end_zero_balance',
      'upgrade_request',
      'upgrade_accepted',
      'upgrade_declined',
      'video_toggle',
    ];

    for (final event in billingEvents) {
      _socket!.on(event, (data) {
        _billingController.add(data as Map<String, dynamic>);
      });
    }

    _socket!.onDisconnect((_) => debugPrint('Socket Disconnected'));
  }

  void emit(String event, dynamic data) {
    _socket?.emit(event, data);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  void dispose() {
    _messageController.close();
    _balanceController.close();
    _statusController.close();
    _callController.close();
    _billingController.close();
    disconnect();
  }
}
