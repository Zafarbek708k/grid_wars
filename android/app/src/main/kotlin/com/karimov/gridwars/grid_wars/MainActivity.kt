package com.karimov.gridwars.grid_wars

import android.content.pm.PackageManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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
}
