# Incoming Call Detector - SDK Suite

Complete SDK implementations for iOS and Android to identify incoming calls from customer support.

## Overview

This repository provides production-ready SDKs for both platforms:

- **iOS SDK** - Swift Package Manager with CallKit integration
- **Android SDK** - Gradle library with notification support

Both SDKs are designed to be **App Store and Play Store compliant** with privacy-first architecture.

## SDKs

### 📱 iOS SDK (`/ios-sdk`)
- Swift Package Manager distribution
- CallKit Call Directory Extension
- Native iOS caller ID integration
- Complete Xcode sample app with extension
- App Group configuration for data sharing
- **App Store Compliant** ✅

[View iOS SDK Documentation](ios-sdk/README.md)

### 🤖 Android SDK (`/android-sdk`)
- Gradle library module
- Automatic manifest merge
- Colored notification system
- Complete Material Design sample app
- **Play Store Compliant** ✅

[View Android SDK Documentation](android-sdk/README.md)

## Important Platform Limitations

### iOS Restrictions
Apple does NOT allow:
- Custom UI/popups during phone calls
- Accessing incoming phone numbers programmatically
- Overlay displays on top of the Phone app

**What IS possible:** CallKit identifies calls in the native iOS interface

### Android Restrictions
Google restricts:
- Background call detection requires justification
- Overlay permissions need strong use case
- Phone state access is privacy-sensitive

**What IS possible:** Notifications during incoming calls with proper permissions

## Repository Structure

```
incoming-call-detector/
│
├── ios-sdk/                          # iOS Swift Package Manager SDK
│   ├── Package.swift                 # SPM configuration
│   ├── Sources/
│   │   └── CallIdentifierSDK/        # Main SDK module
│   │       ├── CallIdentifierSDK.swift
│   │       ├── CallIdentifierConfiguration.swift
│   │       ├── CallDirectoryStatus.swift
│   │       └── CallObserver.swift
│   ├── CallIdentifierSampleApp/      # Complete iOS sample app with Xcode project
│   │   ├── CallIdentifierSampleApp.xcodeproj/
│   │   ├── CallIdentifierSampleApp/  # Main app target
│   │   │   ├── CallIdentifierSampleApp.swift
│   │   │   ├── ContentView.swift
│   │   │   └── Info.plist
│   │   ├── CallDirectoryExtension/   # Call Directory Extension target
│   │   │   ├── CallDirectoryHandler.swift
│   │   │   └── Info.plist
│   │   └── README.md
│   └── README.md                     # iOS SDK documentation
│
├── android-sdk/                      # Android Gradle Library SDK
│   ├── build.gradle                  # Project build config
│   ├── settings.gradle               # Module configuration
│   ├── callidentifiersdk/            # SDK library module
│   │   ├── build.gradle
│   │   └── src/main/
│   │       ├── java/com/callidentifier/sdk/
│   │       │   ├── CallIdentifierSDK.kt
│   │       │   ├── CallIdentifierConfiguration.kt
│   │       │   ├── PermissionStatus.kt
│   │       │   ├── CallReceiver.kt
│   │       │   ├── NotificationHelper.kt
│   │       │   └── PermissionHelper.kt
│   │       └── AndroidManifest.xml
│   ├── sampleapp/                    # Complete Android sample app
│   │   ├── build.gradle
│   │   ├── src/main/
│   │   │   ├── java/com/callidentifier/sampleapp/
│   │   │   │   ├── SampleApplication.kt
│   │   │   │   └── MainActivity.kt
│   │   │   ├── res/layout/activity_main.xml
│   │   │   └── AndroidManifest.xml
│   │   └── README.md
│   └── README.md                     # Android SDK documentation
│
└── README.md                         # This file
```

## Quick Start

### Configuration

Both SDKs require configuring the customer support phone number:

**iOS:**
```swift
// In CallDirectoryHandler.swift
let defaults = UserDefaults(suiteName: "group.com.example.CallIdentifierSampleApp")
defaults?.set("+1234567890", forKey: "customerSupportNumber") // Replace with your number
```

**Android:**
```kotlin
// In SampleApplication.kt
val configuration = CallIdentifierConfiguration(
    customerSupportNumber = "+1234567890" // Replace with your number
)
```

### iOS SDK Integration

1. Add Swift Package Manager dependency
2. Create Call Directory Extension target
3. Subclass CallDirectoryHandler
4. Configure and request authorization

[Complete iOS Setup Guide →](ios-sdk/README.md)

### Android SDK Integration

1. Include SDK module in your project
2. Initialize in Application class
3. Request runtime permissions
4. Test with real phone calls

[Complete Android Setup Guide →](android-sdk/README.md)

## User Experience

### iOS Experience
When customer support calls, the native iOS Phone app displays:
```
MyApp Customer Support ✓
+1234567890
```
(Shown in green in the standard iOS caller ID interface)

### Android Experience
When customer support calls, a notification appears:
```
🟢 MyApp Customer Support
You are on a call with MyApp Customer Support

Number: +1234567890
```

When other numbers call:
```
🔴 Call Identification
You are not on a call with MyApp Customer Support

Number: +9876543210
```

## App Store Compliance

### ✅ iOS App Store
This implementation uses only approved Apple APIs:
- CallKit framework (public API)
- Call Directory Extension
- No private APIs
- No jailbreak detection bypass
- Respects user privacy

### ✅ Google Play Store
This implementation follows Google's policies:
- Legitimate security use case
- Minimal permission requests
- Clear privacy declarations
- No background data collection
- Uses notifications (not invasive overlays)

## Privacy & Security

### Data Protection
- ❌ **No phone numbers stored**
- ❌ **No call history logged**
- ❌ **No external transmission**
- ✅ **All processing is local**
- ✅ **User-controlled permissions**

### Compliance
- GDPR compliant (no personal data storage)
- CCPA compliant (no data selling)
- SOC 2 compatible
- App Store privacy guidelines compliant
- Play Store privacy guidelines compliant

## Use Case Justification

**Security Benefits:**
1. **Fraud Prevention** - Verify legitimate customer support calls
2. **Social Engineering Protection** - Prevent fake support scams
3. **Customer Confidence** - Clear identification of official communications
4. **Compliance** - Audit trail of customer support interactions

**Acceptable for App Stores:**
- Customer support verification is a recognized security feature
- No data harvesting or advertising purposes
- Transparent implementation with clear user benefit

## Testing

### iOS Testing
1. Build app with Call Directory Extension
2. Enable in Settings → Phone
3. Call from configured number
4. Verify caller ID shows correct label

### Android Testing
1. Grant all required permissions
2. Call from configured number
3. Verify green notification appears
4. Call from different number
5. Verify red notification appears

## Common Issues

### iOS: Not Showing Caller ID
- Ensure extension is enabled in Settings
- Reload extension after number changes
- Check phone number format (use E.164: +1234567890)

### Android: Phone Number Not Detected
- Android 9+: Ensure READ_CALL_LOG permission granted
- Check permission status in app settings
- Verify receiver is registered in manifest

### Both: Numbers Don't Match
- Use consistent format (E.164 recommended)
- Both implementations normalize numbers (remove non-digits)
- Test with and without country code

## Production Deployment

### Pre-Release Checklist

**iOS:**
- [ ] Update customer support number
- [ ] Update bundle identifier
- [ ] Test on physical device
- [ ] Submit for App Store review
- [ ] Prepare privacy policy
- [ ] Document CallKit usage

**Android:**
- [ ] Update customer support number
- [ ] Update package name
- [ ] Test on Android 9, 10, 11, 12, 13+
- [ ] Prepare Play Store listing
- [ ] Document permission usage
- [ ] Complete privacy questionnaire

**Both:**
- [ ] Legal review of privacy policy
- [ ] Security audit
- [ ] Accessibility testing
- [ ] Localization (if needed)
- [ ] Analytics implementation

## Limitations Summary

| Feature | iOS | Android |
|---------|-----|---------|
| Detect incoming calls | ⚠️ Limited | ✅ Yes |
| Identify phone number | ⚠️ Via CallKit only | ✅ Yes |
| Show custom UI during call | ❌ No | ⚠️ Limited |
| Display in native phone UI | ✅ Yes | N/A |
| Show notifications | ✅ Yes (limited) | ✅ Yes |
| Background detection | ✅ Yes | ✅ Yes |
| App Store compliant | ✅ Yes | ✅ Yes |

## Support & Contribution

For issues or questions:
1. Check platform-specific README files
2. Review common issues section
3. Consult platform documentation

## License

This implementation is provided as-is.
Ensure compliance with local regulations regarding phone call detection.

## Security Disclosure

If you discover security issues, please report them responsibly.
Do not use this implementation for unauthorized call monitoring or surveillance.

---

**Note:** This implementation is designed specifically for legitimate customer support verification. Ensure compliance with all applicable laws and regulations in your jurisdiction before deployment.
