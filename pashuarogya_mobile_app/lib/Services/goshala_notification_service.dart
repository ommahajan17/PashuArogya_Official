import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum GoshalaNotificationCategory {
  adoption,
  transfer,
  dailyCare,
  shelterRequest,
  supplyShortage,
  delivery,
}

extension GoshalaNotificationCategoryMeta on GoshalaNotificationCategory {
  String get label => switch (this) {
        GoshalaNotificationCategory.adoption => 'Adoption',
        GoshalaNotificationCategory.transfer => 'Transfer',
        GoshalaNotificationCategory.dailyCare => 'Daily Care',
        GoshalaNotificationCategory.shelterRequest => 'Shelter',
        GoshalaNotificationCategory.supplyShortage => 'Stock Alert',
        GoshalaNotificationCategory.delivery => 'Delivery',
      };

  String get androidChannelId => switch (this) {
        GoshalaNotificationCategory.dailyCare =>
          'pashuarogya_goshala_reminders',
        GoshalaNotificationCategory.delivery => 'pashuarogya_goshala_orders',
        _ => 'pashuarogya_goshala_alerts',
      };

  IconData get icon => switch (this) {
        GoshalaNotificationCategory.adoption =>
          Icons.volunteer_activism_rounded,
        GoshalaNotificationCategory.transfer => Icons.swap_horiz_rounded,
        GoshalaNotificationCategory.dailyCare => Icons.fact_check_rounded,
        GoshalaNotificationCategory.shelterRequest => Icons.cottage_rounded,
        GoshalaNotificationCategory.supplyShortage =>
          Icons.warning_amber_rounded,
        GoshalaNotificationCategory.delivery => Icons.local_shipping_rounded,
      };

  Color get color => switch (this) {
        GoshalaNotificationCategory.adoption => const Color(0xFF15803D),
        GoshalaNotificationCategory.transfer => const Color(0xFF0284C7),
        GoshalaNotificationCategory.dailyCare => const Color(0xFF7C3AED),
        GoshalaNotificationCategory.shelterRequest => const Color(0xFFEA580C),
        GoshalaNotificationCategory.supplyShortage => const Color(0xFFDC2626),
        GoshalaNotificationCategory.delivery => const Color(0xFF059669),
      };
}

class GoshalaNotificationItem {
  GoshalaNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.createdAtIso,
    required this.actionRoute,
    this.payloadId,
    this.isRead = false,
    this.isUrgent = false,
  });

  final String id;
  final String title;
  final String body;
  final GoshalaNotificationCategory category;
  final String createdAtIso;
  final String actionRoute;
  final String? payloadId;
  bool isRead;
  final bool isUrgent;

  DateTime get createdAt =>
      DateTime.tryParse(createdAtIso) ?? DateTime.now();

  String get relativeTimeLabel {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category.name,
        'createdAtIso': createdAtIso,
        'actionRoute': actionRoute,
        'payloadId': payloadId,
        'isRead': isRead,
        'isUrgent': isUrgent,
      };

  factory GoshalaNotificationItem.fromJson(Map<String, dynamic> json) {
    final rawCat = json['category']?.toString() ?? 'shelterRequest';
    final category = GoshalaNotificationCategory.values.firstWhere(
      (c) => c.name == rawCat,
      orElse: () => GoshalaNotificationCategory.shelterRequest,
    );
    return GoshalaNotificationItem(
      id: json['id']?.toString() ?? 'NOTIF-0',
      title: json['title']?.toString() ?? 'PashuArogya Alert',
      body: json['body']?.toString() ?? '',
      category: category,
      createdAtIso:
          json['createdAtIso']?.toString() ?? DateTime.now().toIso8601String(),
      actionRoute: json['actionRoute']?.toString() ?? 'shelter_requests',
      payloadId: json['payloadId']?.toString(),
      isRead: json['isRead'] == true,
      isUrgent: json['isUrgent'] == true,
    );
  }
}

/// Unified Goshala Notification Service:
/// 1. Posts real OS-level Android notifications outside the application via
///    MethodChannel("com.pashuarogya/local_notifications") + AlarmManager.
/// 2. Persists every notification inside the application's Notifications Center.
/// 3. Emits live in-app top heads-up banner alerts when notifications fire.
class GoshalaNotificationService extends ChangeNotifier {
  GoshalaNotificationService._() {
    _seedDefaults();
    _loadFromStorage();
  }

  static final GoshalaNotificationService instance =
      GoshalaNotificationService._();

  static const MethodChannel _channel =
      MethodChannel('com.pashuarogya/local_notifications');

  static const String _itemsStorageKey = 'goshala_notifications_v1';
  static const String _reminderEnabledKey = 'goshala_daily_reminder_enabled_v1';
  static const String _reminderHourKey = 'goshala_daily_reminder_hour_v1';
  static const String _reminderMinuteKey = 'goshala_daily_reminder_minute_v1';
  static const String _lastReminderDateKey = 'goshala_daily_reminder_last_date_v1';

  final List<GoshalaNotificationItem> _items = [];
  final ValueNotifier<GoshalaNotificationItem?> activeBanner =
      ValueNotifier<GoshalaNotificationItem?>(null);

  bool _dailyReminderEnabled = true;
  int _dailyReminderHour = 8;
  int _dailyReminderMinute = 0;
  String? _lastDailyReminderDateKey;
  Timer? _reminderClockTimer;
  Timer? _bannerDismissTimer;
  bool _permissionRequested = false;
  bool _suppressTimersForTesting = false;
  int _nativeNotificationCount = 0;

  List<GoshalaNotificationItem> get notifications => List.unmodifiable(_items);
  int get unreadCount => _items.where((n) => !n.isRead).length;
  bool get dailyReminderEnabled => _dailyReminderEnabled;
  int get dailyReminderHour => _dailyReminderHour;
  int get dailyReminderMinute => _dailyReminderMinute;
  TimeOfDay get dailyReminderTime =>
      TimeOfDay(hour: _dailyReminderHour, minute: _dailyReminderMinute);

  @visibleForTesting
  int get nativeNotificationDispatchCount => _nativeNotificationCount;

  String get formattedDailyReminderTime {
    final hour12 = _dailyReminderHour % 12 == 0 ? 12 : _dailyReminderHour % 12;
    final minStr = _dailyReminderMinute.toString().padLeft(2, '0');
    final period = _dailyReminderHour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minStr $period';
  }

  /// Starts notification permissions, schedules OS daily care log reminder,
  /// and monitors the daily log update clock while the app is open.
  Future<void> initializeForGoshala() async {
    if (_suppressTimersForTesting) return;
    await _ensureNotificationPermission();
    if (_dailyReminderEnabled) {
      await _scheduleNativeDailyAlarm();
    }
    _startInAppReminderClock();
  }

  Future<void> _ensureNotificationPermission() async {
    if (_permissionRequested || kIsWeb) return;
    _permissionRequested = true;
    try {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }
    } catch (_) {
      // Safe no-op in tests or unsupported platforms
    }
  }

  void _startInAppReminderClock() {
    if (_suppressTimersForTesting) return;
    _reminderClockTimer?.cancel();
    _reminderClockTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => checkDailyLogReminderNow(),
    );
  }

  /// Checks whether the current wall-clock time has reached the configured
  /// Daily Care Log update time (once per calendar day) and fires the alert.
  Future<bool> checkDailyLogReminderNow({DateTime? now}) async {
    if (!_dailyReminderEnabled) return false;
    final current = now ?? DateTime.now();
    final todayKey =
        '${current.year}-${current.month.toString().padLeft(2, '0')}-${current.day.toString().padLeft(2, '0')}';
    if (_lastDailyReminderDateKey == todayKey) return false;

    final scheduledToday = DateTime(
      current.year,
      current.month,
      current.day,
      _dailyReminderHour,
      _dailyReminderMinute,
    );
    if (current.isBefore(scheduledToday)) return false;

    _lastDailyReminderDateKey = todayKey;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastReminderDateKey, todayKey);
    } catch (_) {}

    await notifyDailyLogReminder();
    return true;
  }

  Future<void> setDailyLogReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    _dailyReminderEnabled = enabled;
    _dailyReminderHour = hour.clamp(0, 23);
    _dailyReminderMinute = minute.clamp(0, 59);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_reminderEnabledKey, _dailyReminderEnabled);
      await prefs.setInt(_reminderHourKey, _dailyReminderHour);
      await prefs.setInt(_reminderMinuteKey, _dailyReminderMinute);
    } catch (_) {}

    if (_dailyReminderEnabled) {
      await _scheduleNativeDailyAlarm();
    } else {
      await _cancelNativeDailyAlarm();
    }
  }

  Future<void> _scheduleNativeDailyAlarm() async {
    if (_suppressTimersForTesting) return;
    try {
      await _channel.invokeMethod<bool>('scheduleDailyReminder', {
        'requestCode': 4001,
        'hour': _dailyReminderHour,
        'minute': _dailyReminderMinute,
        'title': 'Daily Care Log Reminder',
        'body':
            'It is $formattedDailyReminderTime — time to update feed, water, shelter cleaning & health logs for your Goshala animals.',
      });
    } catch (_) {
      // Safe fallback when native channel isn't attached (tests / hot reload)
    }
  }

  Future<void> _cancelNativeDailyAlarm() async {
    if (_suppressTimersForTesting) return;
    try {
      await _channel.invokeMethod<bool>('cancelDailyReminder', {
        'requestCode': 4001,
      });
    } catch (_) {}
  }

  Future<void> _dispatch({
    required String title,
    required String body,
    required GoshalaNotificationCategory category,
    required String actionRoute,
    String? payloadId,
    bool isUrgent = false,
  }) async {
    final now = DateTime.now();
    final item = GoshalaNotificationItem(
      id: 'GN-${now.millisecondsSinceEpoch}-${_items.length}',
      title: title,
      body: body,
      category: category,
      createdAtIso: now.toIso8601String(),
      actionRoute: actionRoute,
      payloadId: payloadId,
      isRead: false,
      isUrgent: isUrgent,
    );

    _items.insert(0, item);
    if (_items.length > 60) {
      _items.removeRange(60, _items.length);
    }
    notifyListeners();
    await _persistItems();

    // 1. Trigger in-app top heads-up alert banner (skipped in unit tests to avoid lingering timers)
    if (!_suppressTimersForTesting) {
      activeBanner.value = item;
      _bannerDismissTimer?.cancel();
      _bannerDismissTimer = Timer(const Duration(seconds: 4), () {
        if (activeBanner.value?.id == item.id) {
          activeBanner.value = null;
        }
      });
    }

    // 2. Trigger real outside-the-app OS notification via native Android channel
    _nativeNotificationCount++;
    if (!_suppressTimersForTesting) {
      unawaited(
        _postNativeNotification(
          id: now.millisecondsSinceEpoch % 100000,
          channelId: category.androidChannelId,
          title: title,
          body: body,
        ),
      );
    }
  }

  Future<void> _postNativeNotification({
    required int id,
    required String channelId,
    required String title,
    required String body,
  }) async {
    try {
      await _ensureNotificationPermission();
      await _channel.invokeMethod<bool>('showNotification', {
        'id': id,
        'channelId': channelId,
        'title': title,
        'body': body,
      });
    } catch (_) {
      // Graceful fallback on platforms without the native plugin bound
    }
  }

  void dismissBanner() {
    _bannerDismissTimer?.cancel();
    activeBanner.value = null;
  }

  // ---------------------------------------------------------------------------
  // Typed Goshala Notification Triggers (All 6 Requested Events)
  // ---------------------------------------------------------------------------

  /// 1. Adoption Request received by Goshala owner
  Future<void> notifyAdoptionRequest({
    required String farmerName,
    required String animalName,
    String? village,
    String? requestId,
  }) {
    final loc = (village != null && village.trim().isNotEmpty)
        ? ' from ${village.trim()}'
        : '';
    return _dispatch(
      title: 'New Adoption Request — $animalName',
      body: '$farmerName$loc applied to adopt $animalName. Review & approve in Adoption Requests.',
      category: GoshalaNotificationCategory.adoption,
      actionRoute: 'adoption',
      payloadId: requestId,
    );
  }

  /// 2. Transfer Request occurred (Incoming or Outgoing)
  Future<void> notifyTransferRequest({
    required bool isIncoming,
    required String partnerName,
    required int animalCount,
    required String summary,
    String? transferId,
  }) {
    final title = isIncoming
        ? 'Incoming Transfer Request — $partnerName'
        : 'Outgoing Transfer Initiated — $partnerName';
    final body = isIncoming
        ? '$partnerName requested to transfer $animalCount animal${animalCount == 1 ? '' : 's'} ($summary). Tap to review.'
        : 'Transfer of $animalCount animal${animalCount == 1 ? '' : 's'} ($summary) to $partnerName is now active.';
    return _dispatch(
      title: title,
      body: body,
      category: GoshalaNotificationCategory.transfer,
      actionRoute: 'transfer',
      payloadId: transferId,
    );
  }

  /// 3. Daily Care Log update time reminder
  Future<void> notifyDailyLogReminder({String? customNote}) {
    return _dispatch(
      title: 'Daily Care Log Reminder ($formattedDailyReminderTime)',
      body: customNote ??
          'Time to update daily feed, water, shelter cleaning & health logs for your Goshala animals.',
      category: GoshalaNotificationCategory.dailyCare,
      actionRoute: 'daily_care',
    );
  }

  /// 4. Shelter Animal Request received
  Future<void> notifyShelterAnimalRequest({
    required String animalTitle,
    required String fromName,
    required String location,
    String? requestId,
  }) {
    return _dispatch(
      title: 'New Shelter Animal Request',
      body: '$animalTitle from $fromName ($location). Tap to accept or inspect details.',
      category: GoshalaNotificationCategory.shelterRequest,
      actionRoute: 'shelter_requests',
      payloadId: requestId,
      isUrgent: true,
    );
  }

  /// 5. Food or Medicine Supply Shortage Alert (< 30% Critical or Low)
  Future<void> notifySupplyShortage({
    required bool isFood,
    required int percent,
    required String quantitySummary,
  }) {
    final label = isFood ? 'Food Supply' : 'Medicine Stock';
    final actionText = isFood ? 'Restock Food now' : 'Order Medicines now';
    return _dispatch(
      title: 'Low $label Shortage Alert ($percent%)',
      body: '$label dropped to $percent% ($quantitySummary). $actionText to keep shelter animals safe.',
      category: GoshalaNotificationCategory.supplyShortage,
      actionRoute: isFood ? 'food_store' : 'medicine_store',
      isUrgent: true,
    );
  }

  /// 6. Food or Medicine Order Delivered notification
  Future<void> notifyOrderDelivered({
    required bool isFood,
    required String orderId,
    required int restockedAmount,
    required String restockUnit,
  }) {
    final itemType = isFood ? 'Animal Food' : 'Veterinary Medicine';
    final stockName = isFood ? 'Food Capacity' : 'Medicine Stock';
    return _dispatch(
      title: '$itemType Order Delivered!',
      body: 'Order $orderId delivered successfully. +$restockedAmount $restockUnit added to $stockName.',
      category: GoshalaNotificationCategory.delivery,
      actionRoute: isFood ? 'food_orders' : 'medicine_orders',
      payloadId: orderId,
    );
  }

  // ---------------------------------------------------------------------------
  // Read / Clear State Management
  // ---------------------------------------------------------------------------

  Future<void> markAsRead(String id) async {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx != -1 && !_items[idx].isRead) {
      _items[idx].isRead = true;
      notifyListeners();
      await _persistItems();
    }
  }

  Future<void> markAllAsRead() async {
    bool changed = false;
    for (final n in _items) {
      if (!n.isRead) {
        n.isRead = true;
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
      await _persistItems();
    }
  }

  Future<void> deleteNotification(String id) async {
    _items.removeWhere((n) => n.id == id);
    notifyListeners();
    await _persistItems();
  }

  void _seedDefaults() {
    // Removed hardcoded sample notifications; notifications must come from server events.
    _items.clear();
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(_reminderEnabledKey);
      final hour = prefs.getInt(_reminderHourKey);
      final minute = prefs.getInt(_reminderMinuteKey);
      _lastDailyReminderDateKey = prefs.getString(_lastReminderDateKey);
      if (enabled != null) _dailyReminderEnabled = enabled;
      if (hour != null) _dailyReminderHour = hour.clamp(0, 23);
      if (minute != null) _dailyReminderMinute = minute.clamp(0, 59);

      final raw = prefs.getString(_itemsStorageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _items
          ..clear()
          ..addAll(
            decoded.map(
              (e) => GoshalaNotificationItem.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            ),
          );
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persistItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _itemsStorageKey,
        jsonEncode(_items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  @visibleForTesting
  void resetForTesting() {
    _suppressTimersForTesting = true;
    _reminderClockTimer?.cancel();
    _bannerDismissTimer?.cancel();
    activeBanner.value = null;
    _dailyReminderEnabled = true;
    _dailyReminderHour = 8;
    _dailyReminderMinute = 0;
    _lastDailyReminderDateKey = null;
    _nativeNotificationCount = 0;
    _seedDefaults();
    notifyListeners();
  }
}
