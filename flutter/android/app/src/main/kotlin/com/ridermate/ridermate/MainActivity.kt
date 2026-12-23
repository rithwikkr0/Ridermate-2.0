package com.ridermate.ridermate

import android.Manifest.permission.*
import android.app.Activity
import android.app.PendingIntent
import android.content.*
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.telephony.*
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

private fun Context.records() = getSharedPreferences("sos_receipts", Context.MODE_PRIVATE)

// Explicit component-bound intents isolate each part. Never infer delivery from submission.
class SmsReceipt : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val key = intent.data?.lastPathSegment ?: return
        val store = context.records()
        val state = when {
            resultCode != Activity.RESULT_OK -> "Failed"
            intent.action == "sent" -> "Sent"
            else -> {
                val pdu = intent.getByteArrayExtra("pdu")
                val status = runCatching { pdu?.let { SmsMessage.createFromPdu(it, intent.getStringExtra("format") ?: "3gpp")?.status } }.getOrNull()
                when (status ?: -1) {
                    0 -> "Delivered"
                    in 64..127 -> "Failed"
                    else -> "Delivery unknown"
                }
            }
        }
        store.edit().putString(key, state).commit()
    }
}

class MainActivity : FlutterActivity() {
    private fun granted(p: String) = checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED
    private val sims get() = if (granted(READ_PHONE_STATE))
        getSystemService(SubscriptionManager::class.java)?.activeSubscriptionInfoList.orEmpty()
        else emptyList()
    private val offline get() = Settings.Global.getInt(contentResolver, Settings.Global.AIRPLANE_MODE_ON, 0) == 1

    private fun noService(tm: TelephonyManager, sub: Int): Boolean {
        if (Build.VERSION.SDK_INT < 26 || sub < 0) return false
        return try {
            val state = tm.createForSubscriptionId(sub).serviceState?.state
            state != null && state != ServiceState.STATE_IN_SERVICE
        } catch (_: SecurityException) { false }
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "ridermate/sos").setMethodCallHandler { call, reply ->
            try {
                val id = call.argument<String>("id").orEmpty()
                val key = "$id-${call.method}"
                val store = records()
                when (call.method) {
                    "setup" -> {
                        val permissions = call.argument<List<String>>("permissions").orEmpty()
                        if (permissions.isNotEmpty()) requestPermissions(permissions.toTypedArray(), 830)
                        reply.success(null)
                    }
                    "ready" -> reply.success(mapOf(
                        "sms" to granted(SEND_SMS), "call" to granted(CALL_PHONE),
                        "phone" to granted(READ_PHONE_STATE), "airplane" to offline,
                        "sims" to sims.map { it.subscriptionId },
                        "default" to SubscriptionManager.getDefaultSmsSubscriptionId()
                    ))
                    "receipt" -> {
                        val n = store.getInt("$id-count", 0)
                        val sent = (0 until n).map { store.getString("$id-sent-$it", null) }
                        val delivered = (0 until n).map { store.getString("$id-delivery-$it", null) }
                        reply.success(when {
                            n == 0 -> null
                            "Failed" in sent || "Failed" in delivered -> "Failed"
                            delivered.all { it == "Delivered" } -> "Delivered"
                            sent.all { it == "Sent" } -> "Sent"
                            else -> "Delivery unknown"
                        })
                    }
                    "sms", "call" -> {
                        val number = call.argument<String>("phone").orEmpty()
                        val sms = call.method == "sms"
                        val sub = call.argument<Int>("sim")?.takeIf { it >= 0 }
                            ?: if (sms) SubscriptionManager.getDefaultSmsSubscriptionId()
                            else SubscriptionManager.getDefaultVoiceSubscriptionId()
                        val tm = getSystemService(TelephonyManager::class.java)
                        if (!number.matches(Regex("[+][1-9][0-9]{7,14}")) || id.isEmpty() ||
                            !granted(if (sms) SEND_SMS else CALL_PHONE) || offline ||
                            tm == null || !granted(READ_PHONE_STATE) ||
                            (Build.VERSION.SDK_INT >= 29 && tm.isEmergencyNumber(number)) ||
                            (sms && !tm.isSmsCapable) || (!sms && !tm.isVoiceCapable) ||
                            (sms && sims.none { it.subscriptionId == sub }) || sims.isEmpty() ||
                            noService(tm, sub) || (!sms && !hasWindowFocus()) ||
                            System.currentTimeMillis() > (call.argument<Number>("deadline")?.toLong() ?: 0L)
                        ) {
                            reply.success("Unavailable")
                        } else if (store.contains(key) || !store.edit().putBoolean(key,true).commit()) {
                            reply.success("Outcome unknown")
                        } else if (sms) {
                            val manager = if (Build.VERSION.SDK_INT >= 31)
                                getSystemService(SmsManager::class.java)!!.createForSubscriptionId(sub)
                                else SmsManager.getSmsManagerForSubscriptionId(sub)
                            val parts = manager.divideMessage(call.argument<String>("message")!!)
                            fun callbacks(action: String) = ArrayList(parts.indices.map { i ->
                                val intent = Intent(this, SmsReceipt::class.java).setAction(action)
                                    .setData(Uri.parse("ridermate://receipt/$id-$action-$i"))
                                PendingIntent.getBroadcast(this, 0, intent,
                                    PendingIntent.FLAG_ONE_SHOT or (if (action == "sent") PendingIntent.FLAG_IMMUTABLE
                                    else if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0))
                            })
                            store.edit().putInt("$id-count", parts.size).commit()
                            manager.sendMultipartTextMessage(number,null,parts,callbacks("sent"),callbacks("delivery"))
                            reply.success("Submitted")
                        } else {
                            startActivity(Intent(Intent.ACTION_CALL, Uri.fromParts("tel",number,null)))
                            reply.success("Initiated")
                        }
                    }
                    else -> reply.notImplemented()
                }
            } catch (_: SecurityException) { reply.success("Unavailable") }
              catch (_: Exception) { reply.success("Failed") }
        }
    }
}
