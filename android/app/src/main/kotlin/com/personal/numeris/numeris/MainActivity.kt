package com.personal.numeris.numeris

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.personal.numeris/storage"
        ).setMethodCallHandler { call, result ->
            val preferences = getSharedPreferences("numeris", MODE_PRIVATE)
            when (call.method) {
                "read" -> result.success(preferences.getString(call.arguments as String, null))
                "write" -> {
                    val arguments = call.arguments as Map<*, *>
                    preferences.edit()
                        .putString(arguments["key"] as String, arguments["value"] as String)
                        .apply()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
