package com.frenchmobiles.fm_shop

import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothProfile
import android.bluetooth.BluetoothSocket
import android.content.Context
import android.os.Build
import android.util.Log
import java.util.UUID
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.Semaphore
import java.util.concurrent.TimeUnit

/**
 * NIIMBOT printers (B1) (channel "fm_shop/niimbot").
 *
 * A B1 paired with the phone is a classic Bluetooth serial port (SPP): the
 * packets go over it as they are, and its answers come back on it (the
 * niimprint project prints to the B1 this way). When that does not open,
 * Bluetooth Low Energy: one characteristic takes the packets (write without
 * response) and the answers come back as notifications. Everything here is
 * blocking and runs on the caller's single io thread.
 */
@SuppressLint("MissingPermission")
class NiimbotLink(private val context: Context) {
    private var gatt: BluetoothGatt? = null
    private var channel: BluetoothGattCharacteristic? = null
    private var mtu = 23
    private val ready = Semaphore(0)
    private val written = Semaphore(0)
    private val answers = LinkedBlockingQueue<Pair<Int, ByteArray>>()
    private val incoming = ArrayList<Byte>()
    @Volatile private var up = false
    private var socket: BluetoothSocket? = null

    val connected: Boolean
        get() = socket?.isConnected == true || (up && channel != null)

    private val callback = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(g: BluetoothGatt, status: Int, state: Int) {
            Log.i(TAG, "niimbot state $state status $status")
            if (state == BluetoothProfile.STATE_CONNECTED) {
                up = true
                if (!g.requestMtu(247)) g.discoverServices()
            } else if (state == BluetoothProfile.STATE_DISCONNECTED) {
                up = false
                channel = null
                ready.release()
                written.release()
            }
        }

        override fun onMtuChanged(g: BluetoothGatt, value: Int, status: Int) {
            if (status == BluetoothGatt.GATT_SUCCESS) mtu = value
            Log.i(TAG, "niimbot mtu $mtu")
            g.discoverServices()
        }

        override fun onServicesDiscovered(g: BluetoothGatt, status: Int) {
            val c = find(g)
            if (c == null) {
                Log.e(TAG, "niimbot: no packet characteristic")
                ready.release()
                return
            }
            channel = c
            g.setCharacteristicNotification(c, true)
            val d = c.getDescriptor(CCCD)
            if (d == null) {
                ready.release()
                return
            }
            val on = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
            if (Build.VERSION.SDK_INT >= 33) {
                g.writeDescriptor(d, on)
            } else {
                @Suppress("DEPRECATION")
                d.value = on
                @Suppress("DEPRECATION")
                g.writeDescriptor(d)
            }
        }

        override fun onDescriptorWrite(g: BluetoothGatt, d: BluetoothGattDescriptor, status: Int) {
            Log.i(TAG, "niimbot ready (notify status $status)")
            ready.release()
        }

        override fun onCharacteristicWrite(
            g: BluetoothGatt, c: BluetoothGattCharacteristic, status: Int,
        ) {
            written.release()
        }

        override fun onCharacteristicChanged(
            g: BluetoothGatt, c: BluetoothGattCharacteristic, value: ByteArray,
        ) = heard(value)

        @Deprecated("Android 12 and older")
        @Suppress("DEPRECATION")
        override fun onCharacteristicChanged(g: BluetoothGatt, c: BluetoothGattCharacteristic) {
            if (Build.VERSION.SDK_INT < 33) heard(c.value ?: return)
        }
    }

    /** The packet characteristic: notify + write without response, in the
     *  NIIMBOT service when there is one (niimbluelib looks the same way). */
    private fun find(g: BluetoothGatt): BluetoothGattCharacteristic? {
        val services = g.services.sortedBy { if (it.uuid == SERVICE) 0 else 1 }
        for (s in services) {
            for (c in s.characteristics) {
                val p = c.properties
                if (p and BluetoothGattCharacteristic.PROPERTY_NOTIFY != 0 &&
                    p and BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE != 0
                ) return c
            }
        }
        return null
    }

    fun open(address: String): Boolean {
        close()
        val adapter = BluetoothAdapter.getDefaultAdapter() ?: return false
        adapter.cancelDiscovery()
        val device = adapter.getRemoteDevice(address)
        try {
            val s = device.createRfcommSocketToServiceRecord(SPP)
            s.connect()
            socket = s
            listen(s)
            Log.i(TAG, "niimbot open ${device.name} (serial)")
            return true
        } catch (e: Exception) {
            Log.i(TAG, "niimbot serial failed (${e.message}), trying LE")
            try { socket?.close() } catch (_: Exception) {}
            socket = null
        }
        gatt = device.connectGatt(context, false, callback, BluetoothDevice.TRANSPORT_LE)
        ready.tryAcquire(15, TimeUnit.SECONDS)
        Log.i(TAG, "niimbot open ${device.name} ${if (connected) "ok" else "failed"}")
        if (!connected) close()
        return connected
    }

    /** Sends [bytes]; with [reply] set, waits for that answer (or a refusal)
     *  and gives its data back. Null: nothing came, or it could not be sent. */
    fun send(bytes: ByteArray, reply: Int?, timeoutMs: Long): ByteArray? {
        if (reply != null) answers.clear()
        val serial = socket
        if (serial != null) {
            try {
                serial.outputStream.write(bytes)
                serial.outputStream.flush()
            } catch (e: Exception) {
                Log.e(TAG, "niimbot write failed: ${e.message}")
                close()
                return null
            }
            return answer(reply, timeoutMs)
        }
        val c = channel ?: return null
        val g = gatt ?: return null
        val size = maxOf(20, mtu - 3)
        var at = 0
        while (at < bytes.size) {
            val part = bytes.copyOfRange(at, minOf(at + size, bytes.size))
            val ok = if (Build.VERSION.SDK_INT >= 33) {
                g.writeCharacteristic(
                    c, part, BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE,
                ) == BluetoothGatt.GATT_SUCCESS
            } else {
                @Suppress("DEPRECATION")
                c.writeType = BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE
                @Suppress("DEPRECATION")
                c.value = part
                @Suppress("DEPRECATION")
                g.writeCharacteristic(c)
            }
            if (!ok) {
                Log.e(TAG, "niimbot write refused")
                return null
            }
            written.tryAcquire(2, TimeUnit.SECONDS)
            if (!up) return null
            at += part.size
        }
        return answer(reply, timeoutMs)
    }

    private fun answer(reply: Int?, timeoutMs: Long): ByteArray? {
        // niimbluelib leaves 10 ms between packets.
        Thread.sleep(10)
        if (reply == null) return ByteArray(0)
        val until = System.currentTimeMillis() + timeoutMs
        while (true) {
            val left = until - System.currentTimeMillis()
            if (left <= 0) {
                Log.e(TAG, "niimbot: no answer %02x".format(reply))
                return null
            }
            val (cmd, data) = answers.poll(left, TimeUnit.MILLISECONDS) ?: continue
            if (cmd == reply) return data
            if (cmd == 0x00 || cmd == 0xDB) {
                Log.e(TAG, "niimbot refused: %02x %s".format(cmd, data.hex()))
                return null
            }
        }
    }

    /** The serial port's answers, as they come. */
    private fun listen(s: BluetoothSocket) {
        Thread {
            try {
                val input = s.inputStream
                val buf = ByteArray(256)
                while (true) {
                    val n = input.read(buf)
                    if (n < 0) break
                    heard(buf.copyOf(n))
                }
            } catch (_: Exception) {}
            Log.i(TAG, "niimbot serial closed")
        }.apply { isDaemon = true }.start()
    }

    /** Notifications into whole packets: 55 55 cmd len data sum AA AA. */
    private fun heard(value: ByteArray) {
        synchronized(incoming) {
            for (b in value) incoming.add(b)
            while (true) {
                while (incoming.size >= 2 &&
                    !(incoming[0] == 0x55.toByte() && incoming[1] == 0x55.toByte())
                ) incoming.removeAt(0)
                if (incoming.size < 7) return
                val len = incoming[3].toInt() and 0xFF
                val end = 4 + len + 3
                if (incoming.size < end) return
                val cmd = incoming[2].toInt() and 0xFF
                val data = ByteArray(len) { incoming[4 + it] }
                repeat(end) { incoming.removeAt(0) }
                Log.i(TAG, "niimbot heard %02x %s".format(cmd, data.hex()))
                answers.offer(cmd to data)
            }
        }
    }

    fun close() {
        try { socket?.close() } catch (_: Exception) {}
        socket = null
        try { gatt?.disconnect() } catch (_: Exception) {}
        try { gatt?.close() } catch (_: Exception) {}
        gatt = null
        channel = null
        up = false
        ready.drainPermits()
        written.drainPermits()
        synchronized(incoming) { incoming.clear() }
    }

    private fun ByteArray.hex() = joinToString(" ") { "%02x".format(it) }

    private companion object {
        const val TAG = "fm_label"
        val SPP: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
        val SERVICE: UUID = UUID.fromString("e7810a71-73ae-499d-8c15-faa9aef0c3f2")
        val CCCD: UUID = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb")
    }
}
