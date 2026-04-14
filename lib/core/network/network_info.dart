import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Exposes a [Stream<bool>] indicating whether the device has
/// any network connection (Wi-Fi, mobile, ethernet, VPN).
///
/// Usage:
/// ```dart
/// final isOnline = ref.watch(connectivityProvider).valueOrNull ?? false;
/// ```
final connectivityProvider = StreamProvider<bool>((ref) {
  final connectivity = Connectivity();

  // Map connectivity results to a simple boolean.
  bool hasConnection(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  // Emit the current state first, then listen for changes.
  return connectivity.onConnectivityChanged.map(hasConnection);
});

/// One-shot check — handy for imperative code (services, repos).
Future<bool> checkConnectivity() async {
  final result = await Connectivity().checkConnectivity();
  return result.any((r) => r != ConnectivityResult.none);
}
