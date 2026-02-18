package com.callidentifier.sampleapp

import android.app.Application
import com.callidentifier.sdk.CallIdentifierConfiguration
import com.callidentifier.sdk.CallIdentifierSDK

/**
 * Application class - SDK must be initialized here
 */
class SampleApplication : Application() {
    
    override fun onCreate() {
        super.onCreate()
        
        // Initialize the SDK
        CallIdentifierSDK.initialize(this)
        
        // Configure the SDK with your settings
        val configuration = CallIdentifierConfiguration(
            customerSupportNumber = "+1234567890",  // Replace with your number
            customerSupportLabel = "Customer Support",
            appName = "SampleApp",
            showNonSupportNotifications = true
        )
        
        CallIdentifierSDK.getInstance().configure(configuration)
    }
}
