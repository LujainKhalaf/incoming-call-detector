# Android Sample App - CallIdentifierSDK

A complete sample application demonstrating the integration of the CallIdentifierSDK for Android.

## Overview

This sample app shows how to:
- Initialize the CallIdentifierSDK
- Configure customer support settings
- Request and manage permissions
- Display SDK status in UI
- Test phone number identification
- Handle permission callbacks

## Project Structure

```
sampleapp/
├── src/main/
│   ├── java/com/callidentifier/sampleapp/
│   │   ├── SampleApplication.kt     # SDK initialization
│   │   └── MainActivity.kt          # Main UI and logic
│   ├── res/
│   │   ├── layout/
│   │   │   └── activity_main.xml   # UI layout
│   │   └── values/
│   │       └── strings.xml         # String resources
│   └── AndroidManifest.xml         # App configuration
└── build.gradle                    # Dependencies
```

## Setup Instructions

### 1. Open in Android Studio

1. Open Android Studio
2. **File → Open**
3. Navigate to `android-sdk` directory
4. Wait for Gradle sync to complete

### 2. Project Configuration

The project is already configured with:
- CallIdentifierSDK dependency
- Required permissions (auto-merged from SDK)
- Application class registration
- Material Design components

### 3. Update Customer Support Number

In `SampleApplication.kt`:

```kotlin
val configuration = CallIdentifierConfiguration(
    customerSupportNumber = "+1234567890",  // ← Change this
    customerSupportLabel = "Customer Support",
    appName = "SampleApp"
)
```

### 4. Build and Run

1. Connect an Android device (emulator won't receive real calls)
2. Click **Run** (green play button)
3. Wait for app to install and launch

## Features Demonstrated

### 1. SDK Initialization

**File:** `SampleApplication.kt`

```kotlin
override fun onCreate() {
    super.onCreate()
    
    // Initialize SDK (required)
    CallIdentifierSDK.initialize(this)
    
    // Configure with your settings
    val config = CallIdentifierConfiguration(
        customerSupportNumber = "+1234567890",
        customerSupportLabel = "Customer Support",
        appName = "SampleApp",
        showNonSupportNotifications = true
    )
    
    CallIdentifierSDK.getInstance().configure(config)
}
```

### 2. Permission Handling

**File:** `MainActivity.kt`

```kotlin
// Request permissions
permissionHelper.requestPermissions()

// Handle results
override fun onRequestPermissionsResult(
    requestCode: Int,
    permissions: Array<String>,
    grantResults: IntArray
) {
    permissionHelper.onPermissionResult(
        requestCode,
        permissions,
        grantResults,
        onGranted = {
            // All permissions granted
            Toast.makeText(this, "Ready!", Toast.LENGTH_LONG).show()
        },
        onDenied = { deniedPermissions ->
            // Some permissions denied
            showDeniedDialog(deniedPermissions)
        }
    )
}
```

### 3. Status Display

```kotlin
fun updateStatus() {
    val sdk = CallIdentifierSDK.getInstance()
    val status = sdk.getPermissionStatus()
    
    if (status.allGranted) {
        // Show ready state
        tvStatus.text = "✓ All Permissions Granted"
        tvStatus.setTextColor(Color.GREEN)
    } else {
        // Show what's needed
        tvStatus.text = status.getStatusMessage()
        tvStatus.setTextColor(Color.ORANGE)
    }
}
```

### 4. Test Phone Numbers

```kotlin
fun testPhoneNumber(number: String) {
    val sdk = CallIdentifierSDK.getInstance()
    val isSupport = sdk.isCustomerSupportNumber(number)
    
    if (isSupport) {
        showResult("✓ Customer Support Number")
    } else {
        showResult("✗ Not Customer Support")
    }
}
```

## UI Components

### Main Screen

The app displays:

1. **Header Section**
   - App icon
   - Title and description

2. **Permission Status Card**
   - Current permission state
   - Visual indicator (green/orange)
   - Detailed status message

3. **Configuration Card**
   - App name
   - Customer support number
   - Label
   - Notification message

4. **Action Buttons**
   - **Grant Permissions** - Request all required permissions
   - **Check Status** - Refresh permission status
   - **Test Phone Number** - Test if a number matches customer support
   - **View Permission Details** - Show detailed permission breakdown

5. **Instructions Card**
   - Step-by-step testing guide

### Screenshots

```
┌────────────────────────────────────┐
│  📞 Call Identifier SDK            │
│     Sample App Demonstration       │
├────────────────────────────────────┤
│  Permission Status                 │
│  ✓ All Permissions Granted         │
│  Call detection is active          │
├────────────────────────────────────┤
│  Configuration                     │
│  App Name: SampleApp               │
│  Support: +1234567890              │
│  Label: Customer Support           │
├────────────────────────────────────┤
│  [Grant Permissions]               │
│  [Check Status]                    │
│  [Test Phone Number]               │
│  [View Permission Details]         │
├────────────────────────────────────┤
│  How to Test                       │
│  1. Grant permissions              │
│  2. Call from +1234567890          │
│  3. See green notification         │
│  4. Call from different number     │
│  5. See red notification           │
└────────────────────────────────────┘
```

## Testing the App

### Step 1: Grant Permissions

1. Launch the app
2. Tap **"Grant Permissions"**
3. Allow all requested permissions:
   - Phone state
   - Call log (Android 9+)
   - Notifications (Android 13+)

### Step 2: Verify Status

1. Tap **"Check Status"**
2. Confirm all permissions are granted
3. Status should show green with ✓

### Step 3: Test Customer Support Call

1. Have someone call you from `+1234567890`
2. You should see a **GREEN notification**:
   ```
   🟢 SampleApp Customer Support
   You are on a call with SampleApp Customer Support
   
   Number: +1234567890
   ```

### Step 4: Test Other Call

1. Have someone call from a different number
2. You should see a **RED notification**:
   ```
   🔴 Call Identification
   You are not on a call with SampleApp Customer Support
   
   Number: +9876543210
   ```

### Step 5: Test Number Checker

1. Tap **"Test Phone Number"**
2. Enter `+1234567890`
3. Tap **"Test"**
4. Should show "✓ Customer Support Number"
5. Try a different number
6. Should show "✗ Not Customer Support"

## Common Issues & Solutions

### Permissions Not Granted

**Problem:** Permissions dialog doesn't appear

**Solution:**
- Check Android version (runtime permissions start at API 23)
- Try manually from Settings → Apps → Sample App → Permissions

### No Incoming Number

**Problem:** Notification shows "Unknown Number"

**Solution:**
- Android 9+: Ensure READ_CALL_LOG permission is granted
- Check logcat for warnings
- Some carriers may restrict caller ID

### Notifications Don't Show

**Problem:** No notification when call comes in

**Solution:**
- Android 13+: Grant POST_NOTIFICATIONS permission
- Check notification settings for the app
- Verify notification channel is created

### App Crashes on Launch

**Problem:** App crashes immediately

**Solution:**
- Check `SampleApplication` is registered in manifest
- Verify SDK is initialized before accessing
- Check logcat for stack trace

## Customization

### Change Colors

In `MainActivity.kt`:

```kotlin
// Success color
binding.tvPermissionStatus.setTextColor(getColor(R.color.my_green))

// Warning color
binding.tvPermissionStatus.setTextColor(getColor(R.color.my_orange))
```

### Change Messages

In `SampleApplication.kt`:

```kotlin
val config = CallIdentifierConfiguration(
    customerSupportNumber = "+1234567890",
    appName = "MyApp",
    supportCallMessage = "Verified call from MyApp",
    nonSupportCallMessage = "Warning: Unverified caller"
)
```

### Add Custom Features

Example: Log call events

```kotlin
// In MainActivity.kt
sdk.isCustomerSupportNumber(phoneNumber).also { isSupport ->
    Log.d("CallIdentifier", "Incoming call - Support: $isSupport")
    analytics.logEvent("call_detected", mapOf("is_support" to isSupport))
}
```

## Building for Release

### 1. Update App ID

In `build.gradle`:

```gradle
defaultConfig {
    applicationId "com.yourcompany.yourapp"  // Change this
    ...
}
```

### 2. Configure Signing

Add signing configuration:

```gradle
android {
    signingConfigs {
        release {
            storeFile file("your-keystore.jks")
            storePassword "your-password"
            keyAlias "your-alias"
            keyPassword "your-password"
        }
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt')
        }
    }
}
```

### 3. Build Release APK

```bash
./gradlew assembleRelease
```

Output: `sampleapp/build/outputs/apk/release/sampleapp-release.apk`

### 4. Build App Bundle

```bash
./gradlew bundleRelease
```

Output: `sampleapp/build/outputs/bundle/release/sampleapp-release.aab`

## Production Checklist

Before releasing to production:

- [ ] Update customer support number
- [ ] Change app package name
- [ ] Update app name and branding
- [ ] Add app icon
- [ ] Configure ProGuard rules
- [ ] Test on multiple Android versions
- [ ] Test on different devices
- [ ] Verify permission flow
- [ ] Test actual phone calls
- [ ] Prepare privacy policy
- [ ] Complete Play Store listing
- [ ] Document permission usage

## Debug Tools

### View Logs

```bash
# All logs
adb logcat -s CallIdentifierSDK:*

# Sample app logs
adb logcat -s SampleApp:*

# Permission logs
adb logcat | grep -i permission
```

### Grant Permissions via ADB

```bash
# Grant all permissions
adb shell pm grant com.callidentifier.sampleapp android.permission.READ_PHONE_STATE
adb shell pm grant com.callidentifier.sampleapp android.permission.READ_CALL_LOG
adb shell pm grant com.callidentifier.sampleapp android.permission.POST_NOTIFICATIONS
```

### Check Permission Status

```bash
adb shell dumpsys package com.callidentifier.sampleapp | grep permission
```

## Architecture

### Flow Diagram

```
App Launch
    ↓
Application.onCreate()
    ↓
SDK Initialize
    ↓
SDK Configure
    ↓
MainActivity
    ↓
Request Permissions ─────→ User Grants/Denies
    ↓                            ↓
Permissions Granted ←───────────┘
    ↓
[Waiting for Calls]
    ↓
Incoming Call
    ↓
CallReceiver.onReceive()
    ↓
Extract Phone Number
    ↓
SDK.isCustomerSupportNumber()
    ↓
NotificationHelper.showNotification()
    ↓
User Sees Colored Notification
```

## Code Quality

### Kotlin Best Practices

- ✅ Null safety
- ✅ Data classes
- ✅ Sealed classes (SDK)
- ✅ Extension functions
- ✅ Coroutines-ready
- ✅ View binding

### Android Best Practices

- ✅ Material Design
- ✅ ViewModel pattern (can be added)
- ✅ Lifecycle awareness
- ✅ Permission handling
- ✅ Resource management

## Next Steps

After understanding this sample:

1. **Integrate into your app** - Follow the Quick Start guide
2. **Customize UI** - Match your app's design
3. **Add analytics** - Track permission grants, call events
4. **Enhance UX** - Add onboarding, explanations
5. **Test thoroughly** - Multiple devices and Android versions

## Additional Resources

- [SDK Documentation](../README.md)
- [Android Permissions Guide](https://developer.android.com/guide/topics/permissions/overview)
- [Material Design](https://material.io/design)
- [Android Development Best Practices](https://developer.android.com/topic/best-practices)

## Support

For issues with the sample app:
1. Check this README
2. Review the main SDK documentation
3. Check logcat output
4. Open an issue on GitHub

## License

This sample app is provided as a reference implementation.
Free to use, modify, and distribute.
