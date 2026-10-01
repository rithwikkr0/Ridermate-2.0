package com.ridermate.ridermate

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val TELEPHONY_CHANNEL = "com.ridermate/telephony"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TELEPHONY_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "makeCall" -> {
                    val phoneNumber = call.argument<String>("phoneNumber")
                    if (phoneNumber.isNullOrBlank()) {
                        result.error("INVALID_NUMBER", "Phone number is null or empty", null)
                        return@setMethodCallHandler
                    }

                    val pm = packageManager
                    // Verify device has telephony capability
                    if (!pm.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)) {
                        result.error("NO_TELEPHONY", "Device cannot place phone calls", null)
                        return@setMethodCallHandler
                    }

                    // Verify CALL_PHONE permission
                    val hasCallPermission = checkSelfPermission(Manifest.permission.CALL_PHONE) == PackageManager.PERMISSION_GRANTED
                    if (!hasCallPermission) {
                        result.error("PERMISSION_DENIED", "CALL_PHONE permission is not granted", null)
                        return@setMethodCallHandler
                    }

                    try {
                        val callIntent = Intent(Intent.ACTION_CALL).apply {
                            data = Uri.parse("tel:${Uri.encode(phoneNumber)}")
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        if (callIntent.resolveActivity(pm) != null) {
                            startActivity(callIntent)
                            result.success(true)
                        } else {
                            result.error("NO_DIALER", "No app available to handle phone calls", null)
                        }
                    } catch (e: SecurityException) {
                        result.error("SECURITY_EXCEPTION", "Permission denied: ${e.message}", null)
                    } catch (e: Exception) {
                        result.error("CALL_FAILED", "Failed to initiate call: ${e.message}", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
