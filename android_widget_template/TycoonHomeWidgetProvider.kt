package com.economic.tycoon

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class TycoonHomeWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        try {
            val widgetData = HomeWidgetPlugin.getData(context)

            for (appWidgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, R.layout.tycoon_home_widget)

                val holdingName = widgetData.getString("holding_name", "Anadolu Holding") ?: "Anadolu Holding"
                val cashText = widgetData.getString("cash_text", "₺0") ?: "₺0"
                val netWorthText = widgetData.getString("net_worth_text", "₺0") ?: "₺0"
                val hourlyIncomeText = widgetData.getString("hourly_income_text", "₺0/sa") ?: "₺0/sa"
                val trendText = widgetData.getString("trend_text", "Dengeli Piyasa") ?: "Dengeli Piyasa"
                val updatedAt = widgetData.getString("updated_at", "--:--") ?: "--:--"

                views.setTextViewText(R.id.widget_holding_name, holdingName)
                views.setTextViewText(R.id.widget_updated_at, updatedAt)
                views.setTextViewText(R.id.widget_cash_text, cashText)
                views.setTextViewText(R.id.widget_net_worth_text, "Servet: $netWorthText")
                views.setTextViewText(R.id.widget_hourly_income_text, hourlyIncomeText)
                views.setTextViewText(R.id.widget_trend_text, trendText)

                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

                appWidgetManager.updateAppWidget(appWidgetId, views)
            }
        } catch (_: Throwable) {
            // Prevent widget update errors from crashing the host/app
        }
    }
}
