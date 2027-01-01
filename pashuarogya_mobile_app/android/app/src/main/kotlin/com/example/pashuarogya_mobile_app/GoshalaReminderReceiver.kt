package com.example.pashuarogya_mobile_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class GoshalaReminderReceiver : BroadcastReceiver() {
    companion object {
        const val EXTRA_ID = "notification_id"
        const val EXTRA_TITLE = "notification_title"
        const val EXTRA_BODY = "notification_body"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(EXTRA_ID, 4001)
        val title = intent.getStringExtra(EXTRA_TITLE) ?: "Daily Care Log Reminder"
        val body = intent.getStringExtra(EXTRA_BODY)
            ?: "Time to update feed, water, cleaning & health observation logs for your Goshala animals."
        GoshalaNotificationHelper.showSystemNotification(
            context = context,
            notificationId = id,
            channelId = GoshalaNotificationHelper.CHANNEL_REMINDERS,
            title = title,
            body = body
        )
    }
}
