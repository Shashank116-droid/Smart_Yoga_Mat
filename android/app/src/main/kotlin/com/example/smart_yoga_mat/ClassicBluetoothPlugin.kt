package com.example.smart_yoga_mat

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothSocket
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.UUID

class ClassicBluetoothPlugin(private val context: Context) {
    private val channel = "classic_bluetooth"
    private val dataChannel = "classic_bluetooth_data"
    private var methodChannel: MethodChannel? = null
    
    private val bluetoothAdapter: BluetoothAdapter? = BluetoothAdapter.getDefaultAdapter()
    private var connectedSocket: BluetoothSocket? = null
    private var inputStream: BluetoothInputStream? = null
    private var outputStream: BluetoothOutputStream? = null
    private var isConnected = false
    
    private val sppUUID: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    
    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                BluetoothDevice.ACTION_FOUND -> {
                    val device: BluetoothDevice? = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                    device?.let {
                        methodChannel?.invokeMethod("onDeviceFound", mapOf(
                            "name" to it.name,
                            "address" to it.address
                        ))
                    }
                }
                BluetoothAdapter.ACTION_DISCOVERY_FINISHED -> {
                    methodChannel?.invokeMethod("onDiscoveryFinished", null)
                }
            }
        }
    }

    fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
        
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "startDiscovery" -> {
                    result.success(startDiscovery())
                }
                "stopDiscovery" -> {
                    stopDiscovery()
                    result.success(null)
                }
                "connectToDevice" -> {
                    val address = call.arguments as? String ?: ""
                    result.success(connectToDevice(address))
                }
                "disconnect" -> {
                    disconnect()
                    result.success(null)
                }
                "sendData" -> {
                    val data = call.arguments as? String ?: ""
                    result.success(sendData(data))
                }
                else -> result.notImplemented()
            }
        }

        // Register Bluetooth receiver
        val filter = IntentFilter().apply {
            addAction(BluetoothDevice.ACTION_FOUND)
            addAction(BluetoothAdapter.ACTION_DISCOVERY_FINISHED)
        }
        context.registerReceiver(receiver, filter)
    }

    private fun startDiscovery(): Boolean {
        return bluetoothAdapter?.startDiscovery() ?: false
    }

    private fun stopDiscovery() {
        bluetoothAdapter?.cancelDiscovery()
    }

    private fun connectToDevice(address: String): Boolean {
        return try {
            val device = bluetoothAdapter?.getRemoteDevice(address)
            val socket = device?.createRfcommSocketToServiceRecord(sppUUID)
            
            bluetoothAdapter?.cancelDiscovery()
            socket?.connect()
            
            connectedSocket = socket
            inputStream = BluetoothInputStream(socket?.inputStream)
            outputStream = BluetoothOutputStream(socket?.outputStream)
            isConnected = true
            
            // Start listening for incoming data
            startListening()
            
            methodChannel?.invokeMethod("onConnectionStateChanged", true)
            true
        } catch (e: IOException) {
            e.printStackTrace()
            false
        }
    }

    private fun sendData(data: String): Boolean {
        if (!isConnected) return false
        
        return try {
            outputStream?.write(data.toByteArray())
            true
        } catch (e: IOException) {
            e.printStackTrace()
            false
        }
    }

    private fun startListening() {
        Thread {
            val buffer = ByteArray(1024)
            var bytes: Int
            
            while (isConnected) {
                try {
                    bytes = inputStream?.read(buffer) ?: -1
                    if (bytes > 0) {
                        val receivedData = String(buffer, 0, bytes)
                        methodChannel?.invokeMethod("onDataReceived", receivedData)
                    }
                } catch (e: IOException) {
                    e.printStackTrace()
                    disconnect()
                }
            }
        }.start()
    }

    private fun disconnect() {
        isConnected = false
        try {
            connectedSocket?.close()
            methodChannel?.invokeMethod("onConnectionStateChanged", false)
        } catch (e: IOException) {
            e.printStackTrace()
        }
    }

    fun onDestroy() {
        context.unregisterReceiver(receiver)
        disconnect()
    }
}

// Helper classes for stream handling
class BluetoothInputStream(private val stream: java.io.InputStream?) {
    fun read(buffer: ByteArray): Int {
        return stream?.read(buffer) ?: -1
    }
}

class BluetoothOutputStream(private val stream: java.io.OutputStream?) {
    fun write(data: ByteArray) {
        stream?.write(data)
    }
}