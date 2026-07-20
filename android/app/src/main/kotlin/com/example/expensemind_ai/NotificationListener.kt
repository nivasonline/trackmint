package com.example.expensemind_ai

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import androidx.core.app.NotificationCompat
import java.util.regex.Pattern

class NotificationListener : NotificationListenerService() {

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val pkg = (sbn.packageName ?: "").lowercase()

        // 1. HARD PACKAGING CHECK: Exclude our own app
        if (pkg.contains("expensemind_ai") || pkg == applicationContext.packageName.lowercase()) {
            return
        }

        val extras = sbn.notification.extras
        val title = extras.getString("android.title") ?: ""
        val text = extras.getCharSequence("android.text")?.toString() ?: ""
        val combined = "$title $text"
        val lower = combined.lowercase()

        // 2. HARD TEXT CHECK: Exclude self-alert markers & spam
        if (lower.contains("expensemind") ||
            lower.contains("tap to view") ||
            lower.contains("tap add") ||
            lower.contains("alert:") ||
            lower.contains("💳")) {
            return
        }

        // Must contain financial keyword
        val isFinancial = lower.contains("sent") ||
                lower.contains("paid") ||
                lower.contains("transferred") ||
                lower.contains("debited") ||
                lower.contains("credited") ||
                lower.contains("withdrawn") ||
                lower.contains("deposited") ||
                lower.contains("spent") ||
                lower.contains("received") ||
                lower.contains("upi") ||
                lower.contains("imps") ||
                lower.contains("neft") ||
                lower.contains("rtgs") ||
                lower.contains("a/c") ||
                lower.contains("txn")

        if (!isFinancial) return

        // Extract amount if present
        val amount = extractAmount(combined) ?: return

        // If app is running (methodChannel != null), send to Flutter engine
        if (MainActivity.methodChannel != null) {
            MainActivity.methodChannel?.invokeMethod(
                "notification",
                mapOf(
                    "title" to title,
                    "text" to text
                )
            )
        } else {
            // App is closed or killed! Post native Android system notification directly!
            showNativeNotification(title, text, amount, combined)
        }
    }

    private fun extractAmount(text: String): String? {
        val pattern = Pattern.compile("(?:rs|inr|₹|npr)\\.?\\s*([0-9,]+(?:\\.[0-9]{1,2})?)", Pattern.CASE_INSENSITIVE)
        val matcher = pattern.matcher(text)
        if (matcher.find()) {
            return matcher.group(1)
        }
        return null
    }

    private fun showNativeNotification(title: String, text: String, amount: String, rawText: String) {
        val channelId = "expensemind_alerts"
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "Transaction Alerts",
                NotificationManager.IMPORTANCE_HIGH
            )
            notificationManager.createNotificationChannel(channel)
        }

        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("pending_transaction_text", rawText)
            putExtra("pending_transaction_title", title)
        }

        val pendingIntent = PendingIntent.getActivity(
            this,
            System.currentTimeMillis().toInt(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val isIncome = rawText.lowercase().contains("credited") || rawText.lowercase().contains("received") || rawText.lowercase().contains("deposited")
        val actionType = if (isIncome) "Credit" else "Expense"
        val verb = if (isIncome) "received from" else "paid to"

        val notification = NotificationCompat.Builder(this, channelId)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("💳 $actionType: $title")
            .setContentText("₹$amount $verb $title. Tap to view & confirm.")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .build()

        notificationManager.notify((System.currentTimeMillis() / 1000).toInt(), notification)
    }
}
