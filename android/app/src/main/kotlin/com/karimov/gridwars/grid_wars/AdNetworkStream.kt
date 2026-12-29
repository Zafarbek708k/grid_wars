package com.karimov.gridwars.grid_wars

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

/** Watch the default network without probing third-party URLs or polling. */
class AdNetworkStream(context: Context) : EventChannel.StreamHandler {
    private val manager = context.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
    private val main = Handler(Looper.getMainLooper())
    private var callback: ConnectivityManager.NetworkCallback? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        stop()
        val cm = manager
        if (cm == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.N) {
            events.success(true)
            return
        }
        val listener = object : ConnectivityManager.NetworkCallback() {
            // Re-read the current default on the main thread. A lost Wi-Fi
            // connection may already have been replaced by cellular data.
            fun publish() {
                main.post {
                    if (callback === this) {
                        val available = runCatching {
                            val caps = cm.activeNetwork?.let { cm.getNetworkCapabilities(it) }
                            caps != null && caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) &&
                                caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
                        }.getOrDefault(true)
                        events.success(available)
                    }
                }
            }

            override fun onAvailable(network: Network) = publish()
            override fun onLost(network: Network) = publish()
            override fun onCapabilitiesChanged(network: Network, caps: NetworkCapabilities) = publish()
        }
        callback = listener
        try {
            cm.registerDefaultNetworkCallback(listener)
            listener.publish()
        } catch (_: RuntimeException) {
            callback = null
            events.success(true)
        }
    }

    override fun onCancel(arguments: Any?) = stop()

    fun stop() {
        val old = callback ?: return
        callback = null
        runCatching { manager?.unregisterNetworkCallback(old) }
    }
}
