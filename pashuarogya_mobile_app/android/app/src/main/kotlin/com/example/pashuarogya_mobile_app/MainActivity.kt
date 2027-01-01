package com.example.pashuarogya_mobile_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val NOTIFICATION_CHANNEL = "com.pashuarogya/local_notifications"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        GoshalaNotificationHelper.ensureChannels(applicationContext)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            NOTIFICATION_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "showNotification" -> {
                    val id = call.argument<Int>("id") ?: (System.currentTimeMillis() % 100000).toInt()
                    val channelId = call.argument<String>("channelId")
                        ?: GoshalaNotificationHelper.CHANNEL_ALERTS
                    val title = call.argument<String>("title") ?: "PashuArogya"
                    val body = call.argument<String>("body") ?: ""
                    val posted = GoshalaNotificationHelper.showSystemNotification(
                        context = applicationContext,
                        notificationId = id,
                        channelId = channelId,
                        title = title,
                        body = body
                    )
                    result.success(posted)
                }

                "scheduleDailyReminder" -> {
                    val requestCode = call.argument<Int>("requestCode") ?: 4001
                    val hour = call.argument<Int>("hour") ?: 8
                    val minute = call.argument<Int>("minute") ?: 0
                    val title = call.argument<String>("title") ?: "Daily Care Log Reminder"
                    val body = call.argument<String>("body")
                        ?: "Time to update daily care logs for your Goshala animals."
                    GoshalaNotificationHelper.scheduleDailyReminder(
                        context = applicationContext,
                        requestCode = requestCode,
                        hour = hour,
                        minute = minute,
                        title = title,
                        body = body
                    )
                    result.success(true)
                }

                "cancelDailyReminder" -> {
                    val requestCode = call.argument<Int>("requestCode") ?: 4001
                    GoshalaNotificationHelper.cancelDailyReminder(
                        context = applicationContext,
                        requestCode = requestCode
                    )
                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }
}
