package com.finora.app

import android.content.Context
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterFragmentActivity() {
    private val CHANNEL = "com.finora.app/shortcuts"
    private val WIDGET_CHANNEL = "com.finora.app/widget"
    private var initialShortcut: String? = null
    private var channel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleShortcutIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleShortcutIntent(intent)
        initialShortcut?.let {
            channel?.invokeMethod("onShortcutReceived", it)
            initialShortcut = null
        }
    }

    private fun handleShortcutIntent(intent: Intent?) {
        val action = intent?.getStringExtra("shortcut_action")
        if (action != null) {
            initialShortcut = action
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "getInitialShortcut") {
                    result.success(initialShortcut)
                    initialShortcut = null
                } else {
                    result.notImplemented()
                }
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "updateWidget") {
                    val todaySpend = call.argument<String>("todaySpend") ?: "Today: --"
                    val accountsSummary =
                        call.argument<String>("accountsSummary") ?: ""
                    val prefs = getSharedPreferences(
                        FinoraWidgetProvider.PREFS_NAME,
                        Context.MODE_PRIVATE
                    )
                    prefs.edit()
                        .putString(FinoraWidgetProvider.KEY_TODAY_SPEND, todaySpend)
                        .putString(
                            FinoraWidgetProvider.KEY_ACCOUNTS_SUMMARY,
                            accountsSummary
                        )
                        .apply()
                    FinoraWidgetProvider.updateAllWidgets(applicationContext)
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }
}
