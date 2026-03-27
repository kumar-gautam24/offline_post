// lib/core/network/network_info.dart

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:rxdart/rxdart.dart';

/// Contract for network connectivity information.
abstract class NetworkInfo {
  /// Whether the device currently has network access.
  Future<bool> get isConnected;

  /// Emits `true` when connectivity transitions from offline to online.
  Stream<bool> get onConnectionRestored;
}

/// Implementation using [connectivity_plus] with debounce to avoid
/// rapid toggling and false positives.
class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;
  bool _wasDisconnected = false;
  late final Stream<bool> _restoredStream;

  NetworkInfoImpl(this._connectivity) {
    _restoredStream = _connectivity.onConnectivityChanged
        .skip(1) // Skip initial emission on subscribe
        .debounceTime(const Duration(seconds: 2))
        .map(_isConnectedFromResults)
        .distinct()
        .map((isConnected) {
          if (isConnected && _wasDisconnected) {
            _wasDisconnected = false;
            return true;
          }
          if (!isConnected) {
            _wasDisconnected = true;
          }
          return false;
        })
        .where((restored) => restored)
        .asBroadcastStream();
  }

  @override
  Future<bool> get isConnected async {
    final results = await _connectivity.checkConnectivity();
    return _isConnectedFromResults(results);
  }

  @override
  Stream<bool> get onConnectionRestored => _restoredStream;

  bool _isConnectedFromResults(List<ConnectivityResult> results) {
    return results.isNotEmpty &&
        !results.every((r) => r == ConnectivityResult.none);
  }
}
