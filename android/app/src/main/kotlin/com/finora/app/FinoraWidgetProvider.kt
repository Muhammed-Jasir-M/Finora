package com.finora.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class FinoraWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        const val PREFS_NAME = "finora_widget_prefs"
        const val KEY_TODAY_SPEND = "today_spend"
        const val KEY_ACCOUNTS_SUMMARY = "accounts_summary"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, FinoraWidgetProvider::class.java)
            )
            for (id in ids) {
                updateAppWidget(context, manager, id)
            }
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val todaySpend = prefs.getString(KEY_TODAY_SPEND, "Today: --") ?: "Today: --"
            val accountsSummary = prefs.getString(
                KEY_ACCOUNTS_SUMMARY,
                "Open Finora to sync balances"
            ) ?: "Open Finora to sync balances"

            val views = RemoteViews(context.packageName, R.layout.finora_home_widget)
            views.setTextViewText(R.id.widget_today_spend, todaySpend)
            views.setTextViewText(R.id.widget_accounts, accountsSummary)

            views.setOnClickPendingIntent(
                R.id.widget_root,
                createShortcutPendingIntent(context, null, 100)
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_expense,
                createShortcutPendingIntent(context, "add_expense", 101)
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_transfer,
                createShortcutPendingIntent(context, "add_transfer", 102)
            )

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun createShortcutPendingIntent(
            context: Context,
            shortcutAction: String?,
            requestCode: Int
        ): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                if (shortcutAction != null) {
                    putExtra("shortcut_action", shortcutAction)
                }
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
    }
}
