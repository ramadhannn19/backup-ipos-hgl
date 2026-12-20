package com.haurgeulis.backup_ipos_hgl

import android.Manifest
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors

class BluetoothPrinterChannel(
    private val activity: Activity,
    messenger: BinaryMessenger
) {
    private val channel = MethodChannel(messenger, "backup_ipos_hgl/bluetooth_printer")
    private val mainHandler = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private val sppUuid = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    private val adapter: BluetoothAdapter? =
        (activity.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager).adapter

    @Volatile private var socket: BluetoothSocket? = null
    @Volatile private var connectedAddress: String? = null
    private var pendingPermission: Pair<MethodChannel.Result, () -> Unit>? = null

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == BluetoothAdapter.ACTION_STATE_CHANGED &&
                intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, -1) != BluetoothAdapter.STATE_ON
            ) {
                closeSocket()
            }
            if (intent.action == BluetoothDevice.ACTION_ACL_DISCONNECTED) {
                @Suppress("DEPRECATION")
                val device = intent.getParcelableExtra<BluetoothDevice>(BluetoothDevice.EXTRA_DEVICE)
                try {
                    if (device?.address == connectedAddress) closeSocket()
                } catch (_: SecurityException) {
                    closeSocket()
                }
            }
        }
    }

    init {
        val filter = IntentFilter().apply {
            addAction(BluetoothAdapter.ACTION_STATE_CHANGED)
            addAction(BluetoothDevice.ACTION_ACL_DISCONNECTED)
        }
        activity.registerReceiver(receiver, filter)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "pairedDevices" -> withPermission(result) {
                    val bluetooth = availableAdapter(result) ?: return@withPermission
                    val devices = bluetooth.bondedDevices.map { device ->
                        mapOf("name" to (device.name ?: "Printer Bluetooth"), "address" to device.address)
                    }.sortedBy { it["name"] }
                    result.success(devices)
                }
                "connect" -> withPermission(result) {
                    val bluetooth = availableAdapter(result) ?: return@withPermission
                    val address = call.argument<String>("address")
                    if (address.isNullOrBlank()) {
                        result.error("INVALID_DEVICE", "Pilih printer terlebih dahulu.", null)
                    } else {
                        worker.execute { connect(bluetooth, address, result) }
                    }
                }
                "disconnect" -> worker.execute {
                    closeSocket()
                    mainHandler.post { result.success(null) }
                }
                "isConnected" -> result.success(socket?.isConnected == true)
                "write" -> {
                    val bytes = call.arguments as? ByteArray
                    if (bytes == null) {
                        result.error("INVALID_DATA", "Data cetak tidak valid.", null)
                    } else {
                        worker.execute { write(bytes, result) }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun availableAdapter(result: MethodChannel.Result): BluetoothAdapter? {
        val bluetooth = adapter
        if (bluetooth == null) {
            result.error("NO_BLUETOOTH", "Perangkat ini tidak memiliki Bluetooth.", null)
            return null
        }
        if (!bluetooth.isEnabled) {
            result.error("BLUETOOTH_OFF", "Bluetooth belum aktif.", null)
            return null
        }
        return bluetooth
    }

    private fun withPermission(result: MethodChannel.Result, action: () -> Unit) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            action()
            return
        }
        val required = arrayOf(Manifest.permission.BLUETOOTH_CONNECT, Manifest.permission.BLUETOOTH_SCAN)
        val missing = required.filter {
            activity.checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED
        }
        if (missing.isEmpty()) {
            action()
        } else if (pendingPermission != null) {
            result.error("BUSY", "Permintaan izin Bluetooth sedang berlangsung.", null)
        } else {
            pendingPermission = result to action
            activity.requestPermissions(missing.toTypedArray(), PERMISSION_REQUEST)
        }
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode != PERMISSION_REQUEST) return
        val pending = pendingPermission ?: return
        pendingPermission = null
        if (grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED }) {
            pending.second()
        } else {
            pending.first.error("PERMISSION_DENIED", "Izin Bluetooth ditolak.", null)
        }
    }

    private fun connect(
        bluetooth: BluetoothAdapter,
        address: String,
        result: MethodChannel.Result
    ) {
        try {
            val device = bluetooth.bondedDevices.firstOrNull { it.address == address }
            if (device == null) {
                mainHandler.post {
                    result.error("NOT_PAIRED", "Printer belum dipasangkan di Android.", null)
                }
                return
            }
            closeSocket()
            bluetooth.cancelDiscovery()
            val connected = trySocket(device, secure = true)
                ?: trySocket(device, secure = false)
                ?: throw IOException("Tidak dapat terhubung ke printer. Pastikan printer menyala.")
            socket = connected
            connectedAddress = address
            sendStatus(true)
            mainHandler.post { result.success(null) }
        } catch (error: Exception) {
            closeSocket()
            mainHandler.post {
                result.error("CONNECT_FAILED", error.message ?: "Koneksi printer gagal.", null)
            }
        }
    }

    private fun trySocket(device: BluetoothDevice, secure: Boolean): BluetoothSocket? {
        val candidate = if (secure) {
            device.createRfcommSocketToServiceRecord(sppUuid)
        } else {
            device.createInsecureRfcommSocketToServiceRecord(sppUuid)
        }
        return try {
            candidate.connect()
            candidate
        } catch (_: IOException) {
            try { candidate.close() } catch (_: IOException) { }
            null
        }
    }

    private fun write(bytes: ByteArray, result: MethodChannel.Result) {
        val current = socket
        if (current == null || !current.isConnected) {
            mainHandler.post { result.error("NOT_CONNECTED", "Printer belum terhubung.", null) }
            return
        }
        try {
            current.outputStream.write(bytes)
            current.outputStream.flush()
            mainHandler.post { result.success(null) }
        } catch (error: IOException) {
            closeSocket()
            mainHandler.post {
                result.error("PRINT_FAILED", error.message ?: "Cetak gagal. Hubungkan ulang printer.", null)
            }
        }
    }

    private fun closeSocket() {
        val current = socket
        socket = null
        connectedAddress = null
        try { current?.close() } catch (_: IOException) { }
        sendStatus(false)
    }

    private fun sendStatus(connected: Boolean) {
        val address = connectedAddress
        mainHandler.post {
            channel.invokeMethod(
                "connectionChanged",
                mapOf("connected" to connected, "address" to address)
            )
        }
    }

    fun dispose() {
        activity.unregisterReceiver(receiver)
        closeSocket()
        worker.shutdown()
        channel.setMethodCallHandler(null)
    }

    companion object {
        private const val PERMISSION_REQUEST = 9201
    }
}
