import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SyncStatus { pending, uploading, serverConfirmed, synced, failed, blocked }

class SyncQueueItem {
  SyncQueueItem({
    required this.clientRequestId,
    required this.entityType,
    required this.payload,
    this.status = SyncStatus.pending,
    DateTime? createdAt,
    this.retryCount = 0,
    this.failureReason,
  }) : createdAt = createdAt ?? DateTime.now();

  final String clientRequestId;
  final String entityType;
  final Map<String, dynamic> payload;
  SyncStatus status;
  final DateTime createdAt;
  int retryCount;
  String? failureReason;

  Map<String, dynamic> toJson() => {
    'clientRequestId': clientRequestId,
    'entityType': entityType,
    'payload': payload,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'retryCount': retryCount,
    'failureReason': failureReason,
  };

  factory SyncQueueItem.fromJson(Map<String, dynamic> json) => SyncQueueItem(
    clientRequestId: json['clientRequestId'] as String,
    entityType: json['entityType'] as String,
    payload: Map<String, dynamic>.from(json['payload'] as Map),
    status: SyncStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => SyncStatus.pending,
    ),
    createdAt: DateTime.parse(json['createdAt'] as String),
    retryCount: (json['retryCount'] as int?) ?? 0,
    failureReason: json['failureReason'] as String?,
  );
}

class OfflineSyncService extends ChangeNotifier {
  static final OfflineSyncService _instance = OfflineSyncService._internal();
  factory OfflineSyncService() => _instance;
  OfflineSyncService._internal();

  static const _syncKey = 'pashuarogya_offline_sync_queue';
  final List<SyncQueueItem> _queue = [];

  List<SyncQueueItem> get queue => List.unmodifiable(_queue);
  int get pendingCount => _queue.where((i) => i.status != SyncStatus.synced).length;

  @visibleForTesting
  void clearForTesting() {
    _queue.clear();
    _isSyncing = false;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_syncKey);
    if (raw != null) {
      _queue.clear();
      for (final itemStr in raw) {
        try {
          _queue.add(SyncQueueItem.fromJson(jsonDecode(itemStr) as Map<String, dynamic>));
        } catch (_) {}
      }
      notifyListeners();
    }
  }

  Future<SyncQueueItem> enqueue({
    required String entityType,
    required Map<String, dynamic> payload,
  }) async {
    final clientRequestId = 'REQ-${DateTime.now().millisecondsSinceEpoch}-${_queue.length + 1}';
    final item = SyncQueueItem(
      clientRequestId: clientRequestId,
      entityType: entityType,
      payload: payload,
      status: SyncStatus.pending,
    );

    _queue.insert(0, item);
    await _persist();
    notifyListeners();

    return item;
  }

  bool _isSyncing = false;

  Future<void> triggerSync() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final pending = _queue
          .where(
            (item) =>
                item.status == SyncStatus.pending ||
                item.status == SyncStatus.failed,
          )
          .toList();
      if (pending.isEmpty) return;

      for (final item in pending) {
        item.status = SyncStatus.blocked;
        item.failureReason =
            'No backend synchronization adapter is configured for this operation.';
      }
      await _persist();
      notifyListeners();
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final serialized = _queue.map((i) => jsonEncode(i.toJson())).toList();
    await prefs.setStringList(_syncKey, serialized);
  }
}
