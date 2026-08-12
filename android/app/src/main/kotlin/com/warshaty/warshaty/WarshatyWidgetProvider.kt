package com.warshaty.warshaty

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.widget.RemoteViews
import java.text.NumberFormat
import java.util.Locale

class WarshatyWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        for (appWidgetId in appWidgetIds) {
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            updateAppWidget(context, appWidgetManager, appWidgetId, prefs, options)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        updateAppWidget(context, appWidgetManager, appWidgetId, prefs, newOptions)
    }

    private fun updateAppWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        prefs: android.content.SharedPreferences,
        options: Bundle
    ) {
        val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
        val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)

        val totalDebt = getDoubleVal(prefs, "totalDebt")
        val todayRevenue = getDoubleVal(prefs, "todayRevenue")
        val customerCount = prefs.getInt("customerCount", 0)
        val activeOperations = prefs.getInt("activeOperations", 0)
        val overduePaymentsCount = prefs.getInt("overduePaymentsCount", 0)
        val lowStockCount = prefs.getInt("lowStockCount", 0)
        val nextPaymentAmount = getDoubleVal(prefs, "nextPaymentAmount")
        val localeStr = prefs.getString("locale", "ar") ?: "ar"

        val isArabic = localeStr.lowercase().startsWith("ar")
        val locale = if (isArabic) Locale("ar") else Locale.ENGLISH
        val currencyFormat = NumberFormat.getNumberInstance(locale).apply {
            maximumFractionDigits = 2
            minimumFractionDigits = 0
        }

        val currencySuffix = if (isArabic) "ج.م" else "EGP"
        val formattedDebt = "${currencyFormat.format(totalDebt)} $currencySuffix"
        val formattedRevenue = "${currencyFormat.format(todayRevenue)} $currencySuffix"
        val formattedNextPayment = if (nextPaymentAmount > 0) "${currencyFormat.format(nextPaymentAmount)} $currencySuffix" else if (isArabic) "لا يوجد" else "None"

        val layoutId = when {
            minWidth < 220 || minHeight < 120 -> R.layout.warshaty_widget_small
            minHeight < 180 -> R.layout.warshaty_widget_medium
            else -> R.layout.warshaty_widget_large
        }

        val views = RemoteViews(context.packageName, layoutId)

        val lblDebt = if (isArabic) "إجمالي الديون" else "Total Debt"
        val lblRevenue = if (isArabic) "إيراد اليوم" else "Today's Revenue"
        val lblOperations = if (isArabic) "عمليات نشطة" else "Active Operations"
        val lblOverdue = if (isArabic) "متأخرات" else "Overdue"
        val lblLowStock = if (isArabic) "مخزون منخفض" else "Low Stock"
        val lblNextPayment = if (isArabic) "القسط القادم" else "Next Payment"
        val lblCustomers = if (isArabic) "العملاء" else "Customers"

        views.setTextViewText(R.id.txt_total_debt, formattedDebt)
        views.setTextViewText(R.id.txt_today_revenue, formattedRevenue)
        views.setTextViewText(R.id.lbl_total_debt, lblDebt)
        views.setTextViewText(R.id.lbl_today_revenue, lblRevenue)

        if (layoutId == R.layout.warshaty_widget_medium || layoutId == R.layout.warshaty_widget_large) {
            views.setTextViewText(R.id.txt_active_ops, activeOperations.toString())
            views.setTextViewText(R.id.lbl_active_ops, lblOperations)
            views.setTextViewText(R.id.txt_overdue_count, overduePaymentsCount.toString())
            views.setTextViewText(R.id.lbl_overdue_count, lblOverdue)
        }

        if (layoutId == R.layout.warshaty_widget_large) {
            views.setTextViewText(R.id.txt_next_payment, formattedNextPayment)
            views.setTextViewText(R.id.lbl_next_payment, lblNextPayment)
            views.setTextViewText(R.id.txt_low_stock, lowStockCount.toString())
            views.setTextViewText(R.id.lbl_low_stock, lblLowStock)
            views.setTextViewText(R.id.txt_customer_count, customerCount.toString())
            views.setTextViewText(R.id.lbl_customer_count, lblCustomers)
        }

        setPendingIntent(context, views, R.id.widget_container_debt, "warshaty://debts")
        setPendingIntent(context, views, R.id.widget_container_revenue, "warshaty://analytics")
        if (layoutId != R.layout.warshaty_widget_small) {
            setPendingIntent(context, views, R.id.widget_container_ops, "warshaty://repairs")
            setPendingIntent(context, views, R.id.widget_container_overdue, "warshaty://debts")
        }
        if (layoutId == R.layout.warshaty_widget_large) {
            setPendingIntent(context, views, R.id.widget_container_low_stock, "warshaty://inventory")
            setPendingIntent(context, views, R.id.widget_container_customers, "warshaty://customers")
            setPendingIntent(context, views, R.id.widget_container_next_payment, "warshaty://debts")
        }

        setPendingIntent(context, views, R.id.widget_root, "warshaty://dashboard")

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    private fun getDoubleVal(prefs: android.content.SharedPreferences, key: String): Double {
        return try {
            prefs.getFloat(key, 0f).toDouble()
        } catch (e: Exception) {
            try {
                prefs.getString(key, "0.0")?.toDoubleOrNull() ?: 0.0
            } catch (e2: Exception) {
                0.0
            }
        }
    }

    private fun setPendingIntent(context: Context, views: RemoteViews, viewId: Int, uriString: String) {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            data = Uri.parse(uriString)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            context,
            viewId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(viewId, pendingIntent)
    }
}
