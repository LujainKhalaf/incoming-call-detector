package com.callidentifier.sdk

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.graphics.Color
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * Helper class for showing call identification notifications
 * Internal class - not exposed in public API
 */
internal class NotificationHelper(private val context: Context) {
    
    companion object {
        private const val CHANNEL_ID = "call_identifier_channel"
        private const val CHANNEL_NAME = "Call Identification"
    }
    
    private val notificationManager = NotificationManagerCompat.from(context)
    private val sdk = CallIdentifierSDK.getInstance()
    
    init {
        createNotificationChannel()
    }
    
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Notifications for call identification"
                enableLights(true)
                enableVibration(true)
            }
            
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(channel)
        }
    }
    
    fun showCallNotification(phoneNumber: String, isCustomerSupport: Boolean) {
        val notificationId = System.currentTimeMillis().toInt()
        
        val notification = if (isCustomerSupport) {
            buildCustomerSupportNotification(phoneNumber)
        } else {
            if (sdk.configuration.showNonSupportNotifications) {
                buildOtherCallNotification(phoneNumber)
            } else {
                return // Don't show notification for non-support calls
            }
        }
        
        try {
            notificationManager.notify(notificationId, notification.build())
        } catch (e: SecurityException) {
            android.util.Log.e("NotificationHelper", "Missing notification permission", e)
        }
    }
    
    private fun buildCustomerSupportNotification(phoneNumber: String): NotificationCompat.Builder {
        val config = sdk.configuration
        
        return NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_menu_call)
            .setContentTitle("${config.appName} ${config.customerSupportLabel}")
            .setContentText(config.getSupportMessage())
            .setStyle(NotificationCompat.BigTextStyle()
                .bigText("${config.getSupportMessage()}\n\nNumber: $phoneNumber"))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setColor(Color.GREEN)
            .setColorized(true)
            .setAutoCancel(true)
            .setOngoing(false)
    }
    
    private fun buildOtherCallNotification(phoneNumber: String): NotificationCompat.Builder {
        val config = sdk.configuration
        
        return NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_menu_call)
            .setContentTitle("Call Identification")
            .setContentText(config.getNonSupportMessage())
            .setStyle(NotificationCompat.BigTextStyle()
                .bigText("${config.getNonSupportMessage()}\n\nNumber: $phoneNumber"))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setColor(Color.RED)
            .setColorized(true)
            .setAutoCancel(true)
            .setOngoing(false)
    }
}
