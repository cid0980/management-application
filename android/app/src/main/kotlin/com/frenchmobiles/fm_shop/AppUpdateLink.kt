package com.frenchmobiles.fm_shop

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.provider.Settings
import android.util.Log
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest
import java.util.concurrent.Executors

/**
 * The app's own file share for its update (res/xml/update_paths.xml): only
 * the cache folder app_update/ is shared, and only with the phone's
 * installer. A class of its own, so it never clashes with the file shares
 * of the camera, file picker and share packages.
 */
class UpdateFileProvider : FileProvider()

/**
 * IN-APP UPDATE (owner, 28 Dec 2026), channel "fm_shop/app_update".
 *
 * The download itself is done in Dart (lib/data/app_update.dart). Here only
 * what Dart cannot do: check the file's fingerprint, see the free space, ask
 * whether the app may install, and open the phone's own install screen. A
 * sideloaded app can never install by itself: Android always shows its
 * Install screen.
 */
class AppUpdateLink(private val activity: Activity, messenger: BinaryMessenger) {
    private val io = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    init {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            fun answer(value: Any?) = main.post { result.success(value) }
            when (call.method) {
                "sha256" -> {
                    val path = call.argument<String>("path") ?: ""
                    io.execute { answer(sha256(path)) }
                }
                "freeBytes" -> {
                    val path = call.argument<String>("path") ?: ""
                    io.execute {
                        answer(try { StatFs(path).availableBytes } catch (e: Exception) { -1L })
                    }
                }
                "canInstall" -> result.success(canInstall())
                "openInstallSettings" -> result.success(openInstallSettings())
                "install" -> result.success(install(call.argument<String>("path") ?: ""))
                else -> result.notImplemented()
            }
        }
    }

    /** Lower-case hex, or null when the file cannot be read. */
    private fun sha256(path: String): String? = try {
        val digest = MessageDigest.getInstance("SHA-256")
        FileInputStream(File(path)).use { input ->
            val buffer = ByteArray(1 shl 16)
            while (true) {
                val n = input.read(buffer)
                if (n < 0) break
                digest.update(buffer, 0, n)
            }
        }
        digest.digest().joinToString("") { "%02x".format(it) }
    } catch (e: Exception) {
        Log.e(TAG, "sha256: ${e.message}")
        null
    }

    /** Android 8 and later ask once whether this app may install apps. */
    private fun canInstall(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            activity.packageManager.canRequestPackageInstalls()

    /** The "Install unknown apps" switch for this app. */
    private fun openInstallSettings(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return try {
            activity.startActivity(
                Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:${activity.packageName}"),
                ),
            )
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    /**
     * Opens the phone's install screen for the downloaded file. "ok",
     * "permission" (the switch above is off), "missing" or "failed".
     */
    private fun install(path: String): String {
        val file = File(path)
        if (!file.isFile) return "missing"
        if (!canInstall()) return "permission"
        return try {
            val uri = FileProvider.getUriForFile(
                activity,
                "${activity.packageName}.update_files",
                file,
            )
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            activity.startActivity(intent)
            "ok"
        } catch (e: Exception) {
            Log.e(TAG, "install: ${e.message}")
            "failed"
        }
    }

    companion object {
        const val CHANNEL = "fm_shop/app_update"
        private const val TAG = "AppUpdate"
    }
}
