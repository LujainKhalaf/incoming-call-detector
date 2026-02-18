package com.callidentifier.sdk

/**
 * Configuration for the Call Identifier SDK
 */
data class CallIdentifierConfiguration(
    /**
     * The customer support phone number to identify
     * Should be in E.164 format (e.g., "+1234567890")
     */
    val customerSupportNumber: String = "+1234567890",
    
    /**
     * Label to display in notifications for customer support calls
     */
    val customerSupportLabel: String = "Customer Support",
    
    /**
     * App name for display in notifications
     */
    val appName: String = "MyApp",
    
    /**
     * Whether to show notifications for non-customer support calls
     * If true, shows red notification for other numbers
     * If false, only shows green notification for customer support
     */
    val showNonSupportNotifications: Boolean = true,
    
    /**
     * Custom message for customer support calls
     * Default: "You are on a call with {appName} {customerSupportLabel}"
     */
    val supportCallMessage: String? = null,
    
    /**
     * Custom message for non-customer support calls
     * Default: "You are not on a call with {appName} {customerSupportLabel}"
     */
    val nonSupportCallMessage: String? = null
) {
    /**
     * Get the full message for customer support calls
     */
    fun getSupportMessage(): String {
        return supportCallMessage 
            ?: "You are on a call with $appName $customerSupportLabel"
    }
    
    /**
     * Get the full message for non-customer support calls
     */
    fun getNonSupportMessage(): String {
        return nonSupportCallMessage 
            ?: "You are not on a call with $appName $customerSupportLabel"
    }
}
