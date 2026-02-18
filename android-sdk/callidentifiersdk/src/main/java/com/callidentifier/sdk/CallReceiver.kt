package com.callidentifier.sdk

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.telephony.TelephonyManager
import android.util.Log

/**
 * BroadcastReceiver for detecting incoming phone calls
 * This is automatically registered when you add the SDK to your app
 */
class CallReceiver : BroadcastReceiver() {
    
    companion object {
        private const val TAG = "CallIdentifierSDK"
    }
    
    override fun onReceive(context: Context, intent: Intent) {
        try {
            if (intent.action != TelephonyManager.ACTION_PHONE_STATE_CHANGED) {
                return
            }
            
            val state = intent.getStringExtra(TelephonyManager.EXTRA_STATE)
            
            when (state) {
                TelephonyManager.EXTRA_STATE_RINGING -> {
                    handleIncomingCall(context, intent)
                }
                TelephonyManager.EXTRA_STATE_OFFHOOK -> {
                    Log.d(TAG, "Call answered")
                }
                TelephonyManager.EXTRA_STATE_IDLE -> {
                    Log.d(TAG, "Call ended")
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error in CallReceiver", e)
        }
    }
    
    private fun handleIncomingCall(context: Context, intent: Intent) {
        val incomingNumber = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER)
        } else {
            intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER)
        }
        
        Log.d(TAG, "Incoming call detected: ${incomingNumber?.take(4)}***")
        
        try {
            val sdk = CallIdentifierSDK.getInstance()
            
            if (incomingNumber != null) {
                val isCustomerSupport = sdk.isCustomerSupportNumber(incomingNumber)
                
                // Show notification
                val notificationHelper = NotificationHelper(context)
                notificationHelper.showCallNotification(incomingNumber, isCustomerSupport)
            } else {
                Log.w(TAG, "Could not retrieve incoming number (may require READ_CALL_LOG permission)")
            }
        } catch (e: IllegalStateException) {
            Log.e(TAG, "SDK not initialized. Call CallIdentifierSDK.initialize() in Application.onCreate()", e)
        }
    }
}
