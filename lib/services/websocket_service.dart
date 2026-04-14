import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class WebSocketService with ChangeNotifier {
  static const String baseUrl = 'http://192.168.187.136';
  static const Duration pollingInterval = Duration(seconds: 3);
  
  // Disable websocket in development mode to avoid connection errors
  static const bool disableInDevelopment = true;
  
  bool _isConnected = false;
  String? _lastNotificationId;
  Timer? _pollingTimer;
  final StreamController<Map<String, dynamic>> _notificationController = StreamController<Map<String, dynamic>>.broadcast();
  
  Stream<Map<String, dynamic>> get notificationStream => _notificationController.stream;
  bool get isConnected => _isConnected;
  
  WebSocketService() {
    // Only start polling if not disabled
    if (!disableInDevelopment) {
      _startPolling();
    } else {
      debugPrint('WebSocket notifications disabled in development mode');
    }
  }
  
  void _startPolling() {
    _isConnected = true;
    notifyListeners();
    
    // Poll for notifications at regular intervals
    _pollingTimer = Timer.periodic(pollingInterval, (_) => _checkForNotifications());
  }
  
  Future<void> _checkForNotifications() async {
    if (disableInDevelopment) {
      return;
    }
    
    try {
      final response = await http.get(Uri.parse('$baseUrl/notify_clients.php'))
        .timeout(Duration(seconds: 2), onTimeout: () {
          // Silent timeout
          return http.Response('', 408);
        });
      
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        Map<String, dynamic> notification;
        
        try {
          notification = jsonDecode(response.body);
          
          // Check if this is a new notification we haven't processed
          String currentNotificationId = '${notification["type"] ?? "unknown"}-${notification["timestamp"] ?? DateTime.now().toString()}';
          
          if (_lastNotificationId != currentNotificationId) {
            _lastNotificationId = currentNotificationId;
            _notificationController.add(notification);
            debugPrint('New notification received: ${notification["message"] ?? "No message"}');
          }
        } catch (e) {
          // Silently ignore JSON parsing errors
          debugPrint('Notice: Invalid notification format (this is normal in development)');
        }
      }
    } catch (e) {
      // Silently ignore connection errors
      debugPrint('Notice: Notification service not available (this is normal in development)');
    }
  }
  
  void connect() {
    if (!disableInDevelopment && !_isConnected) {
      _startPolling();
    }
  }
  
  void disconnect() {
    _isConnected = false;
    _pollingTimer?.cancel();
    notifyListeners();
  }
  
  @override
  void dispose() {
    disconnect();
    _notificationController.close();
    super.dispose();
  }
} 