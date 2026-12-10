import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

bool resultsIndicateOffline(List<ConnectivityResult> results) {
  return results.isEmpty || results.every((r) => r == ConnectivityResult.none);
}

final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

/// Emits true when the device has no active network interface.
final isOfflineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = ref.watch(connectivityProvider);
  try {
    final initial = await connectivity.checkConnectivity();
    yield resultsIndicateOffline(initial);
  } catch (_) {
    yield false;
  }

  yield* connectivity.onConnectivityChanged
      .map(resultsIndicateOffline)
      .distinct();
});
