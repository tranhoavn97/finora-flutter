package com.finora.finora

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent

class FinoraWidget5x4Provider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        FinoraWidgetHelper.update5x4(context, appWidgetManager, appWidgetIds)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            FinoraWidgetHelper.ACTION_REFRESH_WIDGETS -> {
                FinoraWidgetHelper.updateAllWidgets(context)
            }
            FinoraWidgetHelper.ACTION_TOGGLE_PRIVACY -> {
                FinoraWidgetHelper.togglePrivacyMode(context)
            }
        }
    }
}
