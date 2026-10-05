import 'dart:async';
import 'dart:io';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final _connectionStatusController = StreamController<bool>.broadcast();
  Stream<bool> get onConnectivityChanged => _connectionStatusController.stream;

  bool _isConnected = true;
  bool get isConnected => _isConnected;

  Future<bool> checkConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      _isConnected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      _isConnected = false;
    }
    _connectionStatusController.add(_isConnected);
    return _isConnected;
  }

  void dispose() {
    _connectionStatusController.close();
  }
}
