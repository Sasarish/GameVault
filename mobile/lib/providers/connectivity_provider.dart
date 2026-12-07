// This provider will the mobile's network connection status
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityProvider extends ChangeNotifier {
  bool _isOnline = true;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final List<VoidCallback> _reconnectListeners = [];

  ConnectivityProvider() {
    _start();
  }

  bool get isOnline => _isOnline;

  bool _hasConnection(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  Future<void> _start() async {
    final connectivity = Connectivity();
    _isOnline = _hasConnection(await connectivity.checkConnectivity());
    notifyListeners();

    // This function will called every time the connection changes
    _subscription = connectivity.onConnectivityChanged.listen((results) {
      final nowOnline = _hasConnection(results);
      final regained = nowOnline && !_isOnline;

      if (nowOnline != _isOnline) {
        _isOnline = nowOnline;
        notifyListeners();
      }
      if (regained) {
        for (final listener in List.of(_reconnectListeners)) {
          listener();
        }
      }
    });
  }

  void addReconnectListener(VoidCallback listener) => _reconnectListeners.add(listener);
  void removeReconnectListener(VoidCallback listener) => _reconnectListeners.remove(listener);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}