package com.roidnet.secretcodes.deviceinfo

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class PlatformDetectPlugin {
    companion object {
        fun registerWith(flutterEngine: FlutterEngine, context: Context) {
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.roidnet/platform_detect")
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "hasGms" -> result.success(hasGms(context))
                        "hasHms" -> result.success(hasHms(context))
                        "launchSystemSetting" -> {
                            val action = call.argument<String>("action")
                            if (action != null) {
                                try {
                                    val intent = Intent(action).apply {
                                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                    }
                                    context.startActivity(intent)
                                    result.success(true)
                                } catch (e: Exception) {
                                    result.success(false)
                                }
                            } else {
                                result.error("INVALID_ACTION", "Action cannot be null", null)
                            }
                        }
                        else -> result.notImplemented()
                    }
                }
        }

        private fun hasGms(context: Context): Boolean {
            return try {
                context.packageManager.getPackageInfo("com.google.android.gms", 0)
                true
            } catch (e: PackageManager.NameNotFoundException) {
                false
            }
        }

        private fun hasHms(context: Context): Boolean {
            return try {
                context.packageManager.getPackageInfo("com.huawei.hwid", 0)
                true
            } catch (e: PackageManager.NameNotFoundException) {
                false
            }
        }
    }
}
