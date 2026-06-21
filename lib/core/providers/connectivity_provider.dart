import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/network_info.dart';

final connectivityPluginProvider = Provider<Connectivity>((ref) => Connectivity());

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return NetworkInfoImpl(ref.watch(connectivityPluginProvider));
});

/// Live connectivity stream (true = online). Widgets like [OfflineBanner]
/// and repositories watch this to decide whether to hit the network or
/// fall back to the local Hive cache.
final connectivityProvider = StreamProvider<bool>((ref) {
  final info = ref.watch(networkInfoProvider);
  return info.onConnectivityChanged;
});
