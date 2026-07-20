package com.example.expensemind_ai

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val CHANNEL = "expensemind/notifications"

        var instance: MainActivity? = null
        var methodChannel: MethodChannel? = null
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        instance = this
        methodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        )

        methodChannel?.setMethodCallHandler { call, result ->
            if (call.method == "openNotificationSettings") {
                try {
                    val intent = Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS")
                    startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("ERROR", e.message, null)
                }
            } else if (call.method == "getInitialNotification") {
                val pendingText = intent?.getStringExtra("pending_transaction_text")
                val pendingTitle = intent?.getStringExtra("pending_transaction_title")
                if (pendingText != null) {
                    intent?.removeExtra("pending_transaction_text")
                    result.success(mapOf("title" to (pendingTitle ?: ""), "text" to pendingText))
                } else {
                    result.success(null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val pendingText = intent.getStringExtra("pending_transaction_text")
        val pendingTitle = intent.getStringExtra("pending_transaction_title")
        if (pendingText != null) {
            methodChannel?.invokeMethod("notification", mapOf("title" to (pendingTitle ?: ""), "text" to pendingText))
            intent.removeExtra("pending_transaction_text")
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        if (instance == this) {
            instance = null
        }
    }
}
