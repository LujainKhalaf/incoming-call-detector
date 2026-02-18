package com.callidentifier.sdk

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.ContextCompat

/**
 * Main SDK class for Call Identifier functionality
 * This is the primary interface for integrating call identification into your Android app
 */
class CallIdentifierSDK private constructor(private val context: Context) {
    
    companion object {
        @Volatile
        private var instance: CallIdentifierSDK? = null
        
        /**
         * Initialize the SDK with application context
         * Call this in your Application class onCreate()
         */
        fun initialize(context: Context): CallIdentifierSDK {
            return instance ?: synchronized(this) {
                instance ?: CallIdentifierSDK(context.applicationContext).also {
                    instance = it
                }
            }
        }
        
        /**
         * Get the initialized SDK instance
         * @throws IllegalStateException if SDK is not initialized
         */
        fun getInstance(): CallIdentifierSDK {
            return instance ?: throw IllegalStateException(
                "CallIdentifierSDK must be initialized first. Call initialize() in Application.onCreate()"
            )
        }
    }
    
    /**
     * Configuration for the SDK
     */
    var configuration: CallIdentifierConfiguration = CallIdentifierConfiguration()
        private set
    
    /**
     * Configure the SDK with your customer support details
     * @param configuration Configuration object with customer support number and settings
     */
    fun configure(configuration: CallIdentifierConfiguration) {
        this.configuration = configuration
    }
    
    /**
     * Check if all required permissions are granted
     * @return true if all permissions are granted
     */
    fun hasRequiredPermissions(): Boolean {
        val permissions = getRequiredPermissions()
        return permissions.all { permission ->
            ContextCompat.checkSelfPermission(context, permission) == 
                PackageManager.PERMISSION_GRANTED
        }
    }
    
    /**
     * Get list of required permissions based on Android version
     * @return Array of permission strings
     */
    fun getRequiredPermissions(): Array<String> {
        return buildList {
            add(Manifest.permission.READ_PHONE_STATE)
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                add(Manifest.permission.READ_CALL_LOG)
            }
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                add(Manifest.permission.POST_NOTIFICATIONS)
            }
        }.toTypedArray()
    }
    
    /**
     * Check if a phone number matches the configured customer support number
     * @param phoneNumber The phone number to check
     * @return true if the number matches customer support
     */
    fun isCustomerSupportNumber(phoneNumber: String?): Boolean {
        if (phoneNumber == null) return false
        
        val normalizedInput = normalizePhoneNumber(phoneNumber)
        val normalizedSupport = normalizePhoneNumber(configuration.customerSupportNumber)
        
        return normalizedInput == normalizedSupport
    }
    
    /**
     * Normalize phone number by removing all non-digit characters
     * @param phoneNumber Raw phone number string
     * @return Normalized phone number with only digits
     */
    fun normalizePhoneNumber(phoneNumber: String): String {
        return phoneNumber.replace(Regex("[^0-9]"), "")
    }
    
    /**
     * Format phone number for display
     * @param phoneNumber Phone number to format
     * @return Formatted phone number or "Unknown Number" if null
     */
    fun formatPhoneNumber(phoneNumber: String?): String {
        return phoneNumber ?: "Unknown Number"
    }
    
    /**
     * Get permission status details
     * @return PermissionStatus with detailed information
     */
    fun getPermissionStatus(): PermissionStatus {
        val required = getRequiredPermissions()
        val granted = required.filter { permission ->
            ContextCompat.checkSelfPermission(context, permission) == 
                PackageManager.PERMISSION_GRANTED
        }
        val denied = required.filter { permission ->
            ContextCompat.checkSelfPermission(context, permission) != 
                PackageManager.PERMISSION_GRANTED
        }
        
        return PermissionStatus(
            allGranted = denied.isEmpty(),
            grantedPermissions = granted,
            deniedPermissions = denied,
            requiredPermissions = required.toList()
        )
    }
}
