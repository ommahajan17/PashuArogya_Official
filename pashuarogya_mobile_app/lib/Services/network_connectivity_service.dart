import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'offline_sync_service.dart';

typedef ConnectivityProbe = Future<bool> Function();

/// Live network & Wi-Fi connectivity monitor for PashuArogya.
///
/// Automatically detects when the device loses both Wi-Fi and mobile internet
/// connectivity and notifies the root [AppConnectivityGuard] so the offline
/// banner appears seamlessly across every page in the app.
///
/// Uses lightweight pure-Dart interface + DNS/socket probes so it works
/// reliably across Android, iOS, and desktop without native plugin fragility,
/// and stays deterministic (and timer-leak free) under Flutter widget tests.
class NetworkConnectivityService extends ChangeNotifier
    with WidgetsBindingObserver {
  NetworkConnectivityService._internal();

  static final NetworkConnectivityService instance =
      NetworkConnectivityService._internal();

  bool _isOffline = false;
  bool _isChecking = false;
  bool _isMonitoring = false;
  Timer? _pollTimer;
  ConnectivityProbe? _probeOverride;

  /// True when the device currently has no active internet or Wi-Fi connection.
  bool get isOffline => _isOffline;

  /// True when the device has an active internet connection.
  bool get isOnline => !_isOffline;

  /// True while a connectivity verification check is currently in flight.
  bool get isChecking => _isChecking;

  /// Detects if we are running inside a Flutter automated test binding.
  bool get _isRunningInTestBinding {
    try {
      final name = WidgetsBinding.instance.runtimeType.toString();
      return name.contains('Test');
    } catch (_) {
      return false;
    }
  }

  /// Starts monitoring network state when the app launches.
  /// Safe to call multiple times; registers lifecycle observer + periodic probe.
  void startMonitoring({Duration interval = const Duration(seconds: 4)}) {
    if (_isMonitoring) return;
    _isMonitoring = true;

    // Never spawn background periodic timers or live DNS probes during unit/widget
    // tests unless explicitly driven via [checkNow] or [setOfflineForTesting].
    if (_isRunningInTestBinding && _probeOverride == null) {
      return;
    }

    try {
      WidgetsBinding.instance.addObserver(this);
    } catch (_) {}

    // Perform an immediate check, then monitor periodically.
    unawaited(checkNow());
    _pollTimer = Timer.periodic(interval, (_) {
      unawaited(checkNow());
    });
  }

  /// Stops monitoring and cleans up timers & lifecycle observers.
  void stopMonitoring() {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (_isMonitoring) {
      _isMonitoring = false;
      try {
        WidgetsBinding.instance.removeObserver(this);
      } catch (_) {}
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(checkNow());
    }
  }

  /// Runs an immediate connectivity check and updates [isOffline].
  Future<bool> checkNow() async {
    if (_isChecking) return !_isOffline;
    _isChecking = true;
    // Only notify listeners for the spinner state when the offline banner is
    // actually visible; avoids rebuilding MaterialApp.builder every 4s online.
    if (_isOffline) {
      notifyListeners();
    }

    bool online;
    try {
      if (_probeOverride != null) {
        online = await _probeOverride!.call();
      } else if (kIsWeb || _isRunningInTestBinding) {
        online = true;
      } else {
        online = await _probeDeviceConnectivity();
      }
    } catch (_) {
      online = false;
    } finally {
      _isChecking = false;
    }

    final wasOffline = _isOffline;
    final nextOffline = !online;
    _isOffline = nextOffline;
    if (wasOffline != nextOffline || wasOffline) {
      notifyListeners();
    }

    // If connection just came back online, flush any queued offline sync records.
    if (wasOffline && online) {
      unawaited(OfflineSyncService().triggerSync());
    }

    return online;
  }

  /// Checks active non-loopback interfaces first (instant <5ms detection when
  /// Wi-Fi & mobile data are off), then verifies real DNS/socket reachability.
  Future<bool> _probeDeviceConnectivity() async {
    // 1. Fast check: verify at least one non-loopback network interface is up.
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        includeLinkLocal: false,
      ).timeout(const Duration(seconds: 2));
      if (interfaces.isEmpty) {
        return false;
      }
    } catch (_) {
      // Some restricted platforms deny NetworkInterface.list; fall through to DNS.
    }

    // 2. Real internet reachability check via DNS lookup on lightweight hosts.
    const hosts = ['clients3.google.com', 'dns.google', 'cloudflare.com'];
    for (final host in hosts) {
      try {
        final result = await InternetAddress.lookup(host)
            .timeout(const Duration(seconds: 2));
        if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
          return true;
        }
      } on SocketException {
        // Try next host
      } on TimeoutException {
        // Try next host
      } catch (_) {
        // Try next host
      }
    }

    // 3. Fallback direct TCP connect to 1.1.1.1:53 (handles DNS-blocked Wi-Fi).
    try {
      final socket = await Socket.connect(
        '1.1.1.1',
        53,
        timeout: const Duration(seconds: 2),
      );
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Directly sets offline state (useful for tests or manual network error reporting).
  void reportConnectivityResult({required bool isOnline}) {
    final nextOffline = !isOnline;
    if (_isOffline == nextOffline) return;
    final wasOffline = _isOffline;
    _isOffline = nextOffline;
    notifyListeners();
    if (wasOffline && isOnline) {
      unawaited(OfflineSyncService().triggerSync());
    }
  }

  @visibleForTesting
  void setProbeForTesting(ConnectivityProbe? probe) {
    _probeOverride = probe;
  }

  @visibleForTesting
  void setOfflineForTesting(bool offline) {
    _isOffline = offline;
    _isChecking = false;
    notifyListeners();
  }

  @visibleForTesting
  void resetForTesting() {
    stopMonitoring();
    _probeOverride = null;
    _isOffline = false;
    _isChecking = false;
    notifyListeners();
  }
}
