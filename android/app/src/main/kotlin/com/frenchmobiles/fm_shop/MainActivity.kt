package com.frenchmobiles.fm_shop

import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.provider.Settings
import android.content.Intent
import android.bluetooth.BluetoothSocket
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.UUID
import java.util.concurrent.Executors

/**
 * Bluetooth label printer link of our own (channel "fm_shop/label_link").
 *
 * The print_bluetooth_thermal plugin puts a line break in front of every
 * write. On an ESC/POS printer that feeds the paper one text line before
 * the sticker, so every sticker printed lower than its label. Here the bytes
 * go out exactly as the app made them.
 */
class MainActivity : FlutterActivity() {
    private val spp = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    private val io = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    @Volatile private var socket: BluetoothSocket? = null

    /** The link being opened right now, so a hang-up can cut it short. */
    @Volatile private var connecting: BluetoothSocket? = null
    private var voice: VoiceLink? = null
    private val niimbot by lazy { NiimbotLink(applicationContext) }

    /** The sticker height the PSF-20 measured itself (SRS20_HEIGHT), mm. */
    @Volatile private var labelHeightMm: Double? = null

    /**
     * The phone's own three buttons are hidden while the app is used (owner,
     * 23 Dec 2026). A swipe up from the bottom edge shows them for a moment.
     * Said again each time the app comes to the front: Flutter and the camera
     * bring them back.
     */
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!hasFocus) return
        WindowCompat.getInsetsController(window, window.decorView).apply {
            systemBarsBehavior =
                WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            hide(WindowInsetsCompat.Type.navigationBars())
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        AlarmScreenLink.opened(this, intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        AlarmScreenLink.opened(this, intent)
        super.onNewIntent(intent)
    }

    @SuppressLint("MissingPermission")
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // In-app update: fingerprint, free space, the install screen.
        AppUpdateLink(this, flutterEngine.dartExecutor.binaryMessenger)
        // Attendance: the Wi-Fi this phone is on.
        ShopWifiLink(this, flutterEngine.dartExecutor.binaryMessenger)
        // The full-screen repair alarm.
        AlarmScreenLink(this, flutterEngine.dartExecutor.binaryMessenger)
        // New jobs and jobs soon due, said aloud.
        voice?.close()
        voice = VoiceLink(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fm_shop/label_link")
            .setMethodCallHandler { call, result ->
                fun answer(value: Any?) = main.post { result.success(value) }
                when (call.method) {
                    "connected" -> io.execute { answer(socket?.isConnected == true) }
                    "connect" -> {
                        val address = call.argument<String>("address") ?: ""
                        io.execute { answer(open(address)) }
                    }
                    "write" -> {
                        val bytes = call.argument<ByteArray>("bytes") ?: ByteArray(0)
                        val settle = call.argument<Boolean>("settle") ?: true
                        io.execute {
                            answer(send(bytes))
                            if (!settle) return@execute
                            // Let the printer finish this sticker before the
                            // next job (same single thread) is sent: a second
                            // label 4 s after the first got "Buffer Overflow".
                            Thread.sleep(SETTLE_MS)
                        }
                    }
                    // At once, not behind the job in front: a connect or a
                    // write the printer never answered held this one thread,
                    // and every later print waited behind it (owner, 28 Dec
                    // 2026: "sometimes print and sometimes don't"). Closing
                    // the link ends that job with an error.
                    "disconnect" -> { close(); answer(true) }
                    "labelHeight" -> answer(labelHeightMm)
                    // The phone's own "Turn on Bluetooth?" question, from the
                    // Print sticker sheet (owner, 28 Dec 2026). Where the
                    // phone will not ask, its Bluetooth settings open instead.
                    "askBluetoothOn" -> {
                        val asked = try {
                            startActivity(Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE))
                            true
                        } catch (e: Exception) {
                            try {
                                startActivity(Intent(Settings.ACTION_BLUETOOTH_SETTINGS))
                                true
                            } catch (_: Exception) { false }
                        }
                        result.success(asked)
                    }
                    else -> result.notImplemented()
                }
            }
        // NIIMBOT printers (B1): Bluetooth Low Energy packets, each answered.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fm_shop/niimbot")
            .setMethodCallHandler { call, result ->
                fun answer(value: Any?) = main.post { result.success(value) }
                when (call.method) {
                    "connected" -> io.execute { answer(niimbot.connected) }
                    "connect" -> {
                        val address = call.argument<String>("address") ?: ""
                        io.execute {
                            close() // the ESC/POS link, if it held the radio
                            answer(try { niimbot.open(address) } catch (e: Exception) {
                                Log.e(TAG, "niimbot connect: ${e.message}"); false
                            })
                        }
                    }
                    "send" -> {
                        val bytes = call.argument<ByteArray>("bytes") ?: ByteArray(0)
                        val reply = call.argument<Int>("reply")
                        val timeout = (call.argument<Int>("timeoutMs") ?: 3000).toLong()
                        io.execute {
                            answer(try { niimbot.send(bytes, reply, timeout) } catch (e: Exception) {
                                Log.e(TAG, "niimbot send: ${e.message}"); null
                            })
                        }
                    }
                    "disconnect" -> io.execute { niimbot.close(); answer(true) }
                    else -> result.notImplemented()
                }
            }
    }

    @SuppressLint("MissingPermission")
    private fun open(address: String): Boolean {
        close()
        return try {
            val adapter = BluetoothAdapter.getDefaultAdapter() ?: return false
            adapter.cancelDiscovery()
            val s = adapter.getRemoteDevice(address).createRfcommSocketToServiceRecord(spp)
            connecting = s
            s.connect()
            if (connecting !== s) {
                // Hung up while it was connecting.
                try { s.close() } catch (_: Exception) {}
                return false
            }
            connecting = null
            socket = s
            val name = adapter.getRemoteDevice(address).name ?: ""
            Log.i(TAG, "connected $address $name")
            listen(s)
            // A PSF-20 measures its own stickers. Ask, as its maker's app
            // does, and wait for the answer before anything is printed: it
            // answers "SRS20_HEIGHT:28" on a 40 x 30 mm roll (Bluetooth
            // capture, 12 Dec), and a 30 mm picture overruns the sticker.
            if (name.uppercase().replace("-", "").contains("PSF20")) {
                labelHeightMm = null
                Thread.sleep(700)
                s.outputStream.write("GET_LABEL_HEIGHT\r\n".toByteArray(Charsets.US_ASCII))
                s.outputStream.flush()
                Log.i(TAG, "asked GET_LABEL_HEIGHT")
                var waited = 0
                while (labelHeightMm == null && waited < 2500) {
                    Thread.sleep(50); waited += 50
                }
                Log.i(TAG, "label height ${labelHeightMm ?: "no answer"}")
            }
            true
        } catch (e: Exception) {
            Log.e(TAG, "connect failed: ${e.message}")
            close()
            false
        }
    }

    private fun send(bytes: ByteArray): Boolean {
        val out = socket?.outputStream ?: return false
        return try {
            // Paced like the printer's own app (about 8 KB a second): the
            // PSF20's memory is small and it drops what comes in too fast
            // ("BT_NACK: Buffer Overflow"), then prints the rest as rubbish.
            var at = 0
            while (at < bytes.size) {
                val end = minOf(at + CHUNK, bytes.size)
                out.write(bytes, at, end - at)
                out.flush()
                at = end
                if (at < bytes.size) Thread.sleep(PAUSE_MS)
            }
            Log.i(TAG, "wrote ${bytes.size} bytes")
            true
        } catch (e: Exception) {
            Log.e(TAG, "write failed: ${e.message}")
            close()
            false
        }
    }

    /** Everything the printer says, line by line, into the log (tag fm_label). */
    private fun listen(s: BluetoothSocket) {
        Thread {
            val line = StringBuilder()
            try {
                val input = s.inputStream
                val buf = ByteArray(256)
                while (true) {
                    val n = input.read(buf)
                    if (n < 0) break
                    for (i in 0 until n) {
                        val c = buf[i].toInt() and 0xFF
                        if (c == 0x0A || c == 0x0D) {
                            if (line.isNotEmpty()) heard(line.toString())
                            line.setLength(0)
                        } else if (c in 0x20..0x7E) {
                            line.append(c.toChar())
                        } else {
                            line.append(String.format("<%02x>", c))
                        }
                    }
                }
            } catch (_: Exception) {}
            Log.i(TAG, "printer link closed")
            // The printer went away (switched off, asleep, out of reach):
            // say so, so the next print connects again instead of writing
            // into a link that only looks open.
            if (socket === s) close()
        }.apply { isDaemon = true }.start()
    }

    private fun heard(text: String) {
        Log.i(TAG, "printer: $text")
        val at = text.indexOf("SRS20_HEIGHT:")
        if (at >= 0) {
            labelHeightMm = text.substring(at + 13).trim()
                .replace(Regex("[^0-9.]"), "").toDoubleOrNull()
        }
    }

    @Synchronized
    private fun close() {
        try { connecting?.close() } catch (_: Exception) {}
        connecting = null
        try { socket?.close() } catch (_: Exception) {}
        socket = null
    }

    override fun onDestroy() {
        voice?.close()
        io.execute { close(); niimbot.close() }
        super.onDestroy()
    }

    private companion object {
        const val TAG = "fm_label"
        const val CHUNK = 1024
        const val PAUSE_MS = 120L
        const val SETTLE_MS = 6000L
    }
}
