import 'socket_service.dart';
import 'storage_service.dart';
import '../network/network_caller.dart';

class ServiceLocator {
  ServiceLocator._();

  static final StorageService storageService = StorageService();
  static final NetworkCaller networkCaller = NetworkCaller(
    storageService: storageService,
  );
  static final SocketService socketService = SocketService();

  static Future<void> init() async {
    await storageService.init();
    if (storageService.hasToken) {
      socketService.connect();
    }
  }
}
