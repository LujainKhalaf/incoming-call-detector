# CallIdentifierSDK for Android

[![Platform](https://img.shields.io/badge/platform-Android-green.svg)](https://www.android.com)
[![API](https://img.shields.io/badge/API-21%2B-brightgreen.svg)](https://android-arsenal.com/api?level=21)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

A Gradle-based Android SDK for identifying incoming calls from customer support.

## Features

- ✅ **Play Store Compliant** - Uses approved Android APIs
- 🔒 **Privacy First** - No data storage or transmission
- 📱 **Colored Notifications** - Green for support, red for others
- 🎯 **Easy Integration** - Simple Gradle dependency
- � **Production Ready** - Designed for real-world apps
- 📊 **Permission Helper** - Simplified permission management

## Requirements

- Android SDK 21 (Android 5.0) or higher
- Kotlin 1.9.20 or higher
- Gradle 8.0 or higher

## Installation

### Option 1: Local Module (For Development)

1. Copy the `callidentifiersdk` directory to your project
2. Add to `settings.gradle`:

```gradle
include ':callidentifiersdk'
```

3. Add dependency in your app's `build.gradle`:

```gradle
dependencies {
    implementation project(':callidentifiersdk')
}
```

### Option 2: Maven/JitPack (For Production)

Add to your root `build.gradle`:

```gradle
allprojects {
    repositories {
        maven { url 'https://jitpack.io' }
    }
}
```

Add dependency:

```gradle
dependencies {
    implementation 'com.callidentifier:callidentifier-sdk:1.0.0'
}
```

## Quick Start

### 1. Initialize SDK

In your `Application` class:

```kotlin
import android.app.Application
import com.callidentifier.sdk.CallIdentifierSDK
import com.callidentifier.sdk.CallIdentifierConfiguration

class MyApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        
        // Initialize SDK
        CallIdentifierSDK.initialize(this)
        
        // Configure
        val config = CallIdentifierConfiguration(
            customerSupportNumber = "+1234567890",
            customerSupportLabel = "Customer Support",
            appName = "MyApp",
            showNonSupportNotifications = true
        )
        
        CallIdentifierSDK.getInstance().configure(config)
    }
}
```

### 2. Update AndroidManifest.xml

Add your Application class:

```xml
<application
    android:name=".MyApplication"
    ...>
```

The SDK's manifest will be automatically merged, including:
- Required permissions
- CallReceiver broadcast receiver

### 3. Request Permissions

In your Activity:

```kotlin
import com.callidentifier.sdk.PermissionHelper

class MainActivity : AppCompatActivity() {
    private lateinit var permissionHelper: PermissionHelper
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        permissionHelper = PermissionHelper(this)
        
        if (!permissionHelper.arePermissionsGranted()) {
            permissionHelper.requestPermissions()
        }
    }
    
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        
        permissionHelper.onPermissionResult(
            requestCode,
            permissions,
            grantResults,
            onGranted = {
                Toast.makeText(this, "Ready!", Toast.LENGTH_SHORT).show()
            },
            onDenied = { deniedPermissions ->
                Toast.makeText(
                    this,
                    "Permissions needed: ${deniedPermissions.size}",
                    Toast.LENGTH_LONG
                ).show()
            }
        )
    }
}
```

### 4. Test

1. Grant all permissions
2. Call from the configured number (+1234567890)
3. See green notification: "You are on a call with MyApp Customer Support"
4. Call from a different number
5. See red notification: "You are not on a call with MyApp Customer Support"

## API Reference

### CallIdentifierSDK

Main SDK class (singleton):

```kotlin
// Initialization
CallIdentifierSDK.initialize(context: Context): CallIdentifierSDK

// Get instance
CallIdentifierSDK.getInstance(): CallIdentifierSDK

// Configuration
fun configure(configuration: CallIdentifierConfiguration)

// Permissions
fun hasRequiredPermissions(): Boolean
fun getRequiredPermissions(): Array<String>
fun getPermissionStatus(): PermissionStatus

// Phone number checking
fun isCustomerSupportNumber(phoneNumber: String?): Boolean
fun normalizePhoneNumber(phoneNumber: String): String
fun formatPhoneNumber(phoneNumber: String?): String
```

### CallIdentifierConfiguration

Configuration data class:

```kotlin
data class CallIdentifierConfiguration(
    val customerSupportNumber: String = "+1234567890",
    val customerSupportLabel: String = "Customer Support",
    val appName: String = "MyApp",
    val showNonSupportNotifications: Boolean = true,
    val supportCallMessage: String? = null,
    val nonSupportCallMessage: String? = null
)

// Helper methods
fun getSupportMessage(): String
fun getNonSupportMessage(): String
```

### PermissionHelper

Simplifies permission management:

```kotlin
class PermissionHelper(activity: Activity) {
    // Request permissions
    fun requestPermissions(requestCode: Int = 1001)
    
    // Check status
    fun arePermissionsGranted(): Boolean
    fun getPermissionStatus(): PermissionStatus
    
    // Handle results
    fun onPermissionResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray,
        onGranted: () -> Unit,
        onDenied: (List<String>) -> Unit
    )
    
    // Rationale
    fun shouldShowRationale(permission: String): Boolean
}
```

### PermissionStatus

Detailed permission information:

```kotlin
data class PermissionStatus(
    val allGranted: Boolean,
    val grantedPermissions: List<String>,
    val deniedPermissions: List<String>,
    val requiredPermissions: List<String>
)

fun getStatusMessage(): String
fun getDetailedMessage(): String
```

## Advanced Usage

### Custom Messages

```kotlin
val config = CallIdentifierConfiguration(
    customerSupportNumber = "+1234567890",
    appName = "MyApp",
    supportCallMessage = "🟢 Secure call from MyApp verified support team",
    nonSupportCallMessage = "⚠️ Warning: This is not an official MyApp call"
)
```

### Hide Non-Support Notifications

```kotlin
val config = CallIdentifierConfiguration(
    customerSupportNumber = "+1234567890",
    appName = "MyApp",
    showNonSupportNotifications = false  // Only show green for support
)
```

### Check Specific Numbers

```kotlin
val sdk = CallIdentifierSDK.getInstance()

// Check if number is customer support
if (sdk.isCustomerSupportNumber("+1234567890")) {
    println("This is customer support")
}

// Normalize for comparison
val normalized = sdk.normalizePhoneNumber("+1 (234) 567-8900")
println(normalized)  // "1234567890"

// Format for display
val formatted = sdk.formatPhoneNumber("+1234567890")
println(formatted)  // "+1234567890" or "Unknown Number"
```

### Permission Status

```kotlin
val permissionHelper = PermissionHelper(activity)
val status = permissionHelper.getPermissionStatus()

println(status.getStatusMessage())
// "✓ All permissions granted" or "⚠ 2 permission(s) needed"

println(status.getDetailedMessage())
// Full breakdown of granted/denied permissions
```

## Permissions Explained

The SDK requires these permissions:

| Permission | Android Version | Purpose | Required |
|------------|----------------|---------|----------|
| `READ_PHONE_STATE` | All | Detect phone state changes | ✅ Yes |
| `READ_CALL_LOG` | Android 9+ | Access incoming phone numbers | ✅ Yes (9+) |
| `POST_NOTIFICATIONS` | Android 13+ | Show notifications | ✅ Yes (13+) |

All permissions are declared in the SDK's manifest and automatically merged.

## Play Store Compliance

### ✅ What Makes This Compliant

1. **Legitimate Use Case** - Customer support verification for security
2. **Minimal Permissions** - Only requests necessary permissions
3. **No Data Collection** - Phone numbers are not stored or transmitted
4. **Transparent** - Clear purpose for each permission
5. **User Control** - Permissions can be revoked anytime

### 📝 Play Store Declaration

When submitting to Play Store, declare:

```
Sensitive Permissions Declaration:

READ_PHONE_STATE and READ_CALL_LOG:
This app uses phone state permissions to identify incoming calls from 
customer support for fraud prevention and security verification. Phone 
numbers are compared locally and never stored, logged, or transmitted 
to external servers.
```

### App Features Category

Select the appropriate category for your app → **Security & Fraud Prevention**

## Android Version Support

| Version | API | Supported | Notes |
|---------|-----|-----------|-------|
| Android 5.0 | 21 | ✅ Full | Base support |
| Android 6.0 | 23 | ✅ Full | Runtime permissions |
| Android 9.0 | 28 | ✅ Full | Requires READ_CALL_LOG |
| Android 10 | 29 | ✅ Full | Additional restrictions |
| Android 11 | 30 | ✅ Full | |
| Android 12 | 31 | ✅ Full | Exported receiver |
| Android 13 | 33 | ✅ Full | Notification permission |
| Android 14 | 34 | ✅ Full | Latest |

## Testing

### Unit Tests

Run unit tests:

```bash
./gradlew test
```

### Instrumentation Tests

Run on device/emulator:

```bash
./gradlew connectedAndroidTest
```

### Manual Testing

1. Build and install sample app
2. Grant all permissions
3. Test with actual phone calls
4. Verify notifications appear correctly

### Testing Checklist

- [ ] Permissions are requested properly
- [ ] Green notification for customer support number
- [ ] Red notification for other numbers (if enabled)
- [ ] Notifications work on Android 13+
- [ ] Call detection works on Android 9+
- [ ] No crashes on permission denial
- [ ] Proper behavior on app restart

## Troubleshooting

### Phone Number Not Detected

**Issue:** Incoming number is null

**Solution:**
- Android 9+: Ensure `READ_CALL_LOG` permission is granted
- Check logcat for permission warnings
- Verify receiver is registered in manifest

### Notifications Not Showing

**Issue:** Notifications don't appear

**Solution:**
- Android 13+: Request `POST_NOTIFICATIONS` permission
- Check notification channel is created
- Verify notification permission in app settings

### SDK Not Initialized

**Issue:** `IllegalStateException: SDK not initialized`

**Solution:**
```kotlin
// Add to Application.onCreate()
CallIdentifierSDK.initialize(this)
```

### Numbers Don't Match

**Issue:** Customer support number not recognized

**Solution:**
- Use E.164 format: `+1234567890`
- SDK normalizes numbers automatically
- Test with `isCustomerSupportNumber()`

## Sample App

See the `sampleapp` module for a complete demonstration:

```
sampleapp/
├── SampleApplication.kt      # SDK initialization
├── MainActivity.kt            # Permission handling & UI
└── res/
    └── layout/
        └── activity_main.xml  # UI layout
```

Run the sample:

```bash
./gradlew :sampleapp:installDebug
```

## ProGuard/R8

The SDK is R8-ready. Add these rules if needed:

```proguard
# CallIdentifierSDK
-keep class com.callidentifier.sdk.** { *; }
-keep interface com.callidentifier.sdk.** { *; }
```

## Migration Guide

### From Standalone Implementation

If you're migrating from the original implementation:

**Before:**
```kotlin
val service = CallIdentifierService(context)
service.isCustomerSupportNumber(number)
```

**After:**
```kotlin
val sdk = CallIdentifierSDK.getInstance()
sdk.isCustomerSupportNumber(number)
```

## Best Practices

1. **Initialize in Application** - Always initialize in `Application.onCreate()`
2. **Check Permissions Early** - Request on first launch or app start
3. **Handle Denials Gracefully** - Explain why permissions are needed
4. **Test on Real Devices** - Emulators may not support call detection
5. **Use E.164 Format** - Standard international format: `+1234567890`
6. **Update Privacy Policy** - Declare permission usage

## FAQ

**Q: Does this work on emulators?**
A: Partially. Real phone calls are needed for full testing.

**Q: Can I detect calls in the background?**
A: Yes, the CallReceiver works when app is backgrounded.

**Q: Does this drain battery?**
A: No, it only responds to system broadcasts for phone state changes.

**Q: Is this GDPR compliant?**
A: Yes, no personal data is collected or transmitted.

**Q: Can I customize notification appearance?**
A: Currently limited to text and colors. Future versions may add more customization.

## Support & Contribution

### Reporting Issues

Open an issue on GitHub with:
- Android version
- Device model
- SDK version
- Logcat output
- Steps to reproduce

### Feature Requests

We welcome feature requests! Please provide:
- Use case description
- Expected behavior
- Play Store compliance considerations

## Changelog

### Version 1.0.0 (2026-02-10)
- Initial release
- Support for Android 5.0+
- CallReceiver for call detection
- Colored notifications (green/red)
- Permission management
- Complete sample app

## License

```
Copyright 2026 Your Company

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
```

## Credits

Developed for applications requiring customer support verification.

---

**Note:** This SDK is designed specifically for legitimate customer support verification. Ensure compliance with all applicable laws and regulations in your jurisdiction before deployment.
