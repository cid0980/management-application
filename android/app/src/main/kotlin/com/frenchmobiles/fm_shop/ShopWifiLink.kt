package com.frenchmobiles.fm_shop

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.wifi.WifiInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * THE WI-FI THIS PHONE IS ON (owner, 30 Dec 2026), channel "fm_shop/shop_wifi".
 *
 * Read once, at a punch or when the owner saves the shop's Wi-Fi. Android
 * gives the name and the router's own number only while the app may use the
 * location and the phone's Location is on; the Dart side asks for both first
 * (lib/data/attendance/wifi_reader.dart). Nothing is scanned.
 */
class ShopWifiLink(private val activity: Activity, messenger: BinaryMessenger) {
    private val main = Handler(Looper.getMainLooper())

    init {
        MethodChannel(messenger, "fm_shop/shop_wifi").setMethodCallHandler { call, result ->
            when (call.method) {
                "read" -> read { result.success(it) }
                "openSettings" -> result.success(
                    try {
                        activity.startActivity(Intent(Settings.ACTION_WIFI_SETTINGS))
                        true
                    } catch (e: Exception) {
                        false
                    }
                )
                else -> result.notImplemented()
            }
        }
    }

    /** `on` false: not on Wi-Fi. `on` true with no name: not told to the app. */
    private fun answer(info: WifiInfo?): Map<String, Any> {
        val name = (info?.ssid ?: "").removeSurrounding("\"")
        val id = info?.bssid ?: ""
        val hidden = name.isEmpty() || name == UNKNOWN_NAME || id.isEmpty() || id == HIDDEN_ID
        return mapOf(
            "on" to (info != null),
            "name" to if (hidden) "" else name,
            "id" to if (hidden) "" else id.lowercase(),
        )
    }

    private fun read(done: (Map<String, Any>) -> Unit) {
        val app = activity.applicationContext
        val net = app.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
        if (net == null) {
            done(answer(null))
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            done(answer(try { oldWay(app, net) } catch (e: Exception) {
                Log.e(TAG, "read: ${e.message}"); null
            }))
            return
        }
        // Android 12 on: the name comes with the network itself, and only to
        // a listener that says it needs the location part.
        var answered = false
        var callback: ConnectivityManager.NetworkCallback? = null
        fun finish(info: WifiInfo?) = main.post {
            if (answered) return@post
            answered = true
            try { callback?.let { net.unregisterNetworkCallback(it) } } catch (_: Exception) {}
            done(answer(info))
        }
        callback = object : ConnectivityManager.NetworkCallback(FLAG_INCLUDE_LOCATION_INFO) {
            override fun onCapabilitiesChanged(network: Network, caps: NetworkCapabilities) {
                (caps.transportInfo as? WifiInfo)?.let { finish(it) }
            }
        }
        try {
            net.registerNetworkCallback(
                NetworkRequest.Builder()
                    .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
                    .build(),
                callback,
            )
            // No Wi-Fi: nothing is ever called.
            main.postDelayed({ finish(null) }, WAIT_MS)
        } catch (e: Exception) {
            Log.e(TAG, "listen: ${e.message}")
            finish(null)
        }
    }

    @Suppress("DEPRECATION")
    private fun oldWay(app: Context, net: ConnectivityManager): WifiInfo? {
        val on = net.allNetworks.any {
            net.getNetworkCapabilities(it)
                ?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true
        }
        if (!on) return null
        return (app.getSystemService(Context.WIFI_SERVICE) as? WifiManager)?.connectionInfo
    }

    private companion object {
        const val TAG = "ShopWifi"
        const val WAIT_MS = 2500L
        const val UNKNOWN_NAME = "<unknown ssid>"
        const val HIDDEN_ID = "02:00:00:00:00:00"
    }
}
