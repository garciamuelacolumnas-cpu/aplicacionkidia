import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final _connectivity = Connectivity();
  final _controller = StreamController<bool>.broadcast();

  ConnectivityService() {
    // escucha cambios
    _connectivity.onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final online = _isOnline(results);
      _controller.add(online);
    });
    // estado inicial
    _connectivity.checkConnectivity().then((List<ConnectivityResult> results) {
      final online = _isOnline(results);
      _controller.add(online);
    });
  }

  bool _isOnline(List<ConnectivityResult> results) {
    return results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.mobile);
  }

  Stream<bool> get onStatusChange => _controller.stream;
  Future<bool> get isOnline async {
    final results = await _connectivity.checkConnectivity();
    return _isOnline(results);
  }

  void dispose() => _controller.close();
}
