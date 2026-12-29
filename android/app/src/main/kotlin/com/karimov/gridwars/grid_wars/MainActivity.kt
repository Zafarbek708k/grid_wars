package com.karimov.gridwars.grid_wars

import android.content.pm.PackageManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var networkChannel: EventChannel? = null
    private var adNetwork: AdNetworkStream? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val stream = AdNetworkStream(applicationContext)
        adNetwork = stream
        networkChannel = EventChannel(flutterEngine.dartExecutor.binaryMessenger, "gridarena/ad_network").also {
            it.setStreamHandler(stream)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gridarena/app_info")
            .setMethodCallHandler { call, result ->
                if (call.method == "version") {
                    try {
                        @Suppress("DEPRECATION")
                        val version = packageManager.getPackageInfo(packageName, 0).versionName
                        result.success(version)
                    } catch (error: PackageManager.NameNotFoundException) {
                        result.error("package_info_unavailable", error.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        networkChannel?.setStreamHandler(null)
        networkChannel = null
        adNetwork?.stop()
        adNetwork = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
