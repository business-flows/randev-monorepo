import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:logger/logger.dart';

/// Service monitoring network connectivity status
class ConnectivityService extends GetxService {
  final Logger _logger = Logger();
  final Connectivity _connectivity = Connectivity();

  final RxBool isConnected = true.obs;
  final RxBool hasInternetAccess = true.obs;
  final Rx<ConnectionType> connectionType = ConnectionType.unknown.obs;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<ConnectivityService> init() async {
    // Check initial state
    await _checkConnection();

    // Listen to changes
    _subscription = _connectivity.onConnectivityChanged.listen(
      (results) => _handleChange(results),
    );

    _logger.i('ConnectivityService initialized: connected=$isConnected');
    return this;
  }

  Future<void> _checkConnection() async {
    try {
      final results = await _connectivity.checkConnectivity();
      await _handleChange(results);
    } catch (e) {
      _logger.e('Connection check failed: $e');
      isConnected.value = false;
      hasInternetAccess.value = false;
    }
  }

  Future<void> _handleChange(List<ConnectivityResult> results) async {
    final result = results.isNotEmpty ? results.first : ConnectivityResult.none;

    connectionType.value = _mapConnectionType(result);
    isConnected.value = result != ConnectivityResult.none;

    if (isConnected.value) {
      // Verify actual internet access
      hasInternetAccess.value = await InternetConnectionChecker().hasConnection;
    } else {
      hasInternetAccess.value = false;
    }

    _logger.i(
      'Connection changed: type=${connectionType.value}, connected=$isConnected, internet=$hasInternetAccess',
    );
  }

  ConnectionType _mapConnectionType(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
        return ConnectionType.wifi;
      case ConnectivityResult.mobile:
        return ConnectionType.mobile;
      case ConnectivityResult.ethernet:
        return ConnectionType.ethernet;
      case ConnectivityResult.vpn:
        return ConnectionType.vpn;
      case ConnectivityResult.bluetooth:
        return ConnectionType.bluetooth;
      default:
        return ConnectionType.none;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}

enum ConnectionType {
  wifi,
  mobile,
  ethernet,
  vpn,
  bluetooth,
  none,
  unknown;

  bool get hasConnection => this != ConnectionType.none && this != ConnectionType.unknown;
}
