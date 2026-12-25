package com.perdi.mihuu

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.os.Bundle

class MihuuDailyActionsWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) update(context, appWidgetManager, id)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        update(context, appWidgetManager, appWidgetId)
    }

    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, MihuuDailyActionsWidgetProvider::class.java))
            for (id in ids) update(context, manager, id)
        }

        private fun update(context: Context, manager: AppWidgetManager, id: Int) {
            MihuuShortcutRenderer.updateWidget(
                context = context,
                appWidgetManager = manager,
                appWidgetId = id,
                kind = MihuuShortcutWidgetConfig.KIND_DAILY,
                layoutResId = R.layout.mihuu_shortcut_daily_widget,
                defaultWidthDp = 280,
                defaultHeightDp = 64,
                requestCodeBase = 6100,
            )
        }
    }
}

class MihuuShoppingWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) update(context, appWidgetManager, id)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        update(context, appWidgetManager, appWidgetId)
    }

    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, MihuuShoppingWidgetProvider::class.java))
            for (id in ids) update(context, manager, id)
        }

        private fun update(context: Context, manager: AppWidgetManager, id: Int) {
            MihuuShortcutRenderer.updateWidget(
                context = context,
                appWidgetManager = manager,
                appWidgetId = id,
                kind = MihuuShortcutWidgetConfig.KIND_SHOPPING,
                layoutResId = R.layout.mihuu_shortcut_shopping_widget,
                defaultWidthDp = 156,
                defaultHeightDp = 156,
                requestCodeBase = 6200,
            )
        }
    }
}

class MihuuWalletGuardWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) update(context, appWidgetManager, id)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        update(context, appWidgetManager, appWidgetId)
    }

    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, MihuuWalletGuardWidgetProvider::class.java))
            for (id in ids) update(context, manager, id)
        }

        private fun update(context: Context, manager: AppWidgetManager, id: Int) {
            MihuuShortcutRenderer.updateWidget(
                context = context,
                appWidgetManager = manager,
                appWidgetId = id,
                kind = MihuuShortcutWidgetConfig.KIND_GUARD,
                layoutResId = R.layout.mihuu_shortcut_guard_widget,
                defaultWidthDp = 280,
                defaultHeightDp = 148,
                requestCodeBase = 6300,
            )
        }
    }
}

class MihuuCornerWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) update(context, appWidgetManager, id)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        update(context, appWidgetManager, appWidgetId)
    }

    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, MihuuCornerWidgetProvider::class.java))
            for (id in ids) update(context, manager, id)
        }

        private fun update(context: Context, manager: AppWidgetManager, id: Int) {
            MihuuShortcutRenderer.updateWidget(
                context = context,
                appWidgetManager = manager,
                appWidgetId = id,
                kind = MihuuShortcutWidgetConfig.KIND_CORNER,
                layoutResId = R.layout.mihuu_shortcut_corner_widget,
                defaultWidthDp = 156,
                defaultHeightDp = 240,
                requestCodeBase = 6400,
            )
        }
    }
}
