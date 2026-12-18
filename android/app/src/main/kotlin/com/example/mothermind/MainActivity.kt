package com.example.mothermind

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = applicationContext.getSharedPreferences("mothermind_prefs", Context.MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mothermind/local_prefs")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setString" -> {
                        val key = call.argument<String>("key")
                        val value = call.argument<String>("value")
                        if (key != null && value != null) {
                            prefs.edit().putString(key, value).apply()
                            result.success(true)
                        } else {
                            result.error("INVALID_ARGS", "Missing key or value", null)
                        }
                    }
                    "getString" -> {
                        val key = call.argument<String>("key")
                        if (key != null) {
                            result.success(prefs.getString(key, null))
                        } else {
                            result.error("INVALID_ARGS", "Missing key", null)
                        }
                    }
                    "removeKeys" -> {
                        val keys = call.argument<List<String>>("keys")
                        if (keys != null) {
                            val editor = prefs.edit()
                            for (k in keys) {
                                editor.remove(k)
                            }
                            editor.apply()
                            result.success(true)
                        } else {
                            result.error("INVALID_ARGS", "Missing keys", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
