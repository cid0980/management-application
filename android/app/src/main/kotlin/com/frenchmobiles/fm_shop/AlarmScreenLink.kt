package com.frenchmobiles.fm_shop

import android.app.Activity
import android.app.KeyguardManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * THE FULL-SCREEN REPAIR ALARM (owner, 30 Dec 2026), channel "fm_shop/alarm".
 *
 * The alarm's notification opens the app by itself on a locked phone. The app
 * may stand over the lock screen only while the alarm page is up: "leave"
 * takes that back, and with `unlock` asks the person to unlock the phone first
 * when a button leads into the shop's pages.
 */
class AlarmScreenLink(private val activity: Activity, messenger: BinaryMessenger) {
    init {
        MethodChannel(messenger, "fm_shop/alarm").setMethodCallHandler { call, result ->
            when (call.method) {
                "leave" -> leave(call.argument<Boolean>("unlock") ?: false) {
                    result.success(it)
                }
                "fullScreenAllowed" -> result.success(
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                        val n = activity.getSystemService(Context.NOTIFICATION_SERVICE)
                            as NotificationManager
                        n.canUseFullScreenIntent()
                    } else {
                        true
                    }
                )
                else -> result.notImplemented()
            }
        }
    }

    private fun leave(unlock: Boolean, done: (Boolean) -> Unit) {
        val guard = activity.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        if (!guard.isKeyguardLocked) {
            over(activity, false)
            done(true)
            return
        }
        if (!unlock) {
            over(activity, false)
            done(false)
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            // The phone asks by itself once the page stops standing over it.
            over(activity, false)
            done(true)
            return
        }
        var answered = false
        fun finish(open: Boolean) {
            if (answered) return
            answered = true
            // Not unlocked: the alarm page stays where it is.
            if (open) over(activity, false)
            done(open)
        }
        guard.requestDismissKeyguard(
            activity,
            object : KeyguardManager.KeyguardDismissCallback() {
                override fun onDismissSucceeded() = finish(true)
                override fun onDismissCancelled() = finish(false)
                override fun onDismissError() = finish(false)
            },
        )
    }

    companion object {
        /** Whether [intent] is a repair alarm's own notification. */
        private fun isAlarm(intent: Intent?): Boolean =
            intent?.action == "SELECT_NOTIFICATION" &&
                intent.getStringExtra("payload")?.startsWith("/alarm/") == true

        /** Called as the app opens: over the lock screen for an alarm only. */
        fun opened(activity: Activity, intent: Intent?) {
            if (isAlarm(intent)) over(activity, true)
        }

        @Suppress("DEPRECATION")
        private fun over(activity: Activity, on: Boolean) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                activity.setShowWhenLocked(on)
                activity.setTurnScreenOn(on)
            } else {
                val flags = WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
                if (on) activity.window.addFlags(flags) else activity.window.clearFlags(flags)
            }
        }
    }
}
