import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
  Future<ConnectivityResult> get connectionType;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;
  final InternetConnectionChecker _connectionChecker;

  NetworkInfoImpl({
    Connectivity? connectivity,
    InternetConnectionChecker? connectionChecker,
  })  : _connectivity = connectivity ?? Connectivity(),
        _connectionChecker = connectionChecker ?? InternetConnectionChecker();

  @override
  Future<bool> get isConnected async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();

      // Si no hay conexión de red, retorna false
      if (connectivityResult == ConnectivityResult.none) {
        return false;
      }

      // Verifica si realmente hay conexión a internet
      return await _connectionChecker.hasConnection;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<ConnectivityResult> get connectionType async {
    try {
      return await _connectivity.checkConnectivity();
    } catch (e) {
      return ConnectivityResult.none;
    }
  }

  // Stream para monitorear cambios de conectividad
  Stream<ConnectivityResult> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged;
  }

  // Verifica si la conexión es wifi
  Future<bool> get isWifi async {
    final result = await connectionType;
    return result == ConnectivityResult.wifi;
  }

  // Verifica si la conexión es móvil
  Future<bool> get isMobile async {
    final result = await connectionType;
    return result == ConnectivityResult.mobile;
  }
}