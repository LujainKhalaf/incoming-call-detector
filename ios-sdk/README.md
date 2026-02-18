# CallIdentifierSDK for iOS

A Swift Package Manager SDK for identifying incoming calls from customer support in iOS applications.

## Features

- ✅ **App Store Approved** - Uses only public CallKit APIs
- 🔒 **Privacy First** - No data storage or transmission
- 📱 **Native Integration** - Displays in iOS Phone app caller ID
- 🎯 **Easy Setup** - Swift Package Manager support
- � **Production Ready** - Designed for real-world apps

## Requirements

- iOS 14.0+
- Xcode 14.0+
- Swift 5.9+

## Installation

### Swift Package Manager

Add the SDK to your Xcode project:

1. In Xcode, select **File → Add Package Dependencies**
2. Enter the repository URL (or use local path for development)
3. Select version and add to your target

Or add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/yourcompany/CallIdentifierSDK", from: "1.0.0")
]
```

## Setup

### 1. Add Call Directory Extension

Create a new Call Directory Extension target in your project:

1. **File → New → Target**
2. Select **Call Directory Extension**
3. Name it `CallDirectoryExtension`

### 2. Create Extension Handler

In your Call Directory Extension target, create a handler:

```swift
import CallKit
import CallIdentifierSDK

class MyCallDirectoryHandler: CallDirectoryHandler {
    
    override var customerSupportNumber: String {
        return "+1234567890" // Your customer support number
    }
    
    override var customerSupportLabel: String {
        return "MyApp Customer Support ✓"
    }
}
```

### 3. Configure Info.plist

Add to your Call Directory Extension's `Info.plist`:

```xml
<key>NSExtension</key>
<dict>
    <key>NSExtensionPointIdentifier</key>
    <string>com.apple.callkit.call-directory</string>
    <key>NSExtensionPrincipalClass</key>
    <string>$(PRODUCT_MODULE_NAME).MyCallDirectoryHandler</string>
</dict>
```

### 4. Add Entitlements

Add to your main app's entitlements:

```xml
<key>com.apple.developer.callkit.call-directory</key>
<true/>
```

### 5. Configure SDK in Your App

```swift
import CallIdentifierSDK

// Configure in AppDelegate or SwiftUI App
let config = CallIdentifierConfiguration(
    customerSupportNumber: "+1234567890",
    customerSupportLabel: "Customer Support",
    appName: "MyApp"
)

CallIdentifierSDK.shared.configure(with: config)
```

## Usage

### Request Authorization

```swift
import CallIdentifierSDK

CallIdentifierSDK.shared.requestAuthorization(
    extensionIdentifier: "com.yourcompany.yourapp.CallDirectoryExtension"
) { status in
    switch status {
    case .enabled:
        print("✓ Call identification is active")
    case .disabled:
        print("⚠️ User needs to enable in Settings")
        CallIdentifierSDK.shared.openCallBlockingSettings()
    case .unknown:
        print("❓ Status unknown")
    case .error(let error):
        print("❌ Error: \(error)")
    }
}
```

### Reload Extension Data

Call this after updating your customer support number:

```swift
CallIdentifierSDK.shared.reloadExtension(
    extensionIdentifier: "com.yourcompany.yourapp.CallDirectoryExtension"
) { result in
    switch result {
    case .success:
        print("Extension reloaded successfully")
    case .failure(let error):
        print("Failed to reload: \(error)")
    }
}
```

### Check Phone Number

```swift
let isSupport = CallIdentifierSDK.shared.isCustomerSupportNumber("+1234567890")

if isSupport {
    print("This is customer support!")
}
```

### Observe Call State Changes

```swift
import CallIdentifierSDK

class MyCallManager: CallObserverDelegate {
    let observer = CallObserver()
    
    func setup() {
        observer.delegate = self
        
        observer.requestNotificationPermission { granted in
            print("Notification permission: \(granted)")
        }
    }
    
    func callObserver(_ observer: CallObserver, callDidConnect call: CXCall) {
        print("Call connected")
        observer.showCallNotification(
            message: "Check your phone screen for caller identification"
        )
    }
    
    func callObserver(_ observer: CallObserver, callDidEnd call: CXCall) {
        print("Call ended")
    }
}
```

## User Activation

**Important:** Users must manually enable your extension:

1. Open **Settings** app
2. Go to **Phone → Call Blocking & Identification**
3. Toggle **ON** your app's extension

You can open Settings programmatically:

```swift
CallIdentifierSDK.shared.openCallBlockingSettings()
```

## Example App

See the `CallIdentifierSampleApp` directory for a complete Xcode project demonstrating:
- Full SDK integration
- Call Directory Extension implementation
- Permission handling
- SwiftUI user interface
- App Group configuration for data sharing
- Testing workflow

### Running the Sample App

1. Open `CallIdentifierSampleApp/CallIdentifierSampleApp.xcodeproj` in Xcode
2. Build and run on a physical iOS device (CallKit doesn't work on simulators)
3. Configure your customer support number in the app
4. Go to Settings → Phone → Call Blocking & Identification
5. Enable "CallIdentifierSampleApp"
6. Test by receiving a call from the configured number

## API Reference

### CallIdentifierSDK

Main SDK class (singleton):

```swift
// Configuration
func configure(with configuration: CallIdentifierConfiguration)

// Authorization
func requestAuthorization(extensionIdentifier: String, completion: @escaping (CallDirectoryStatus) -> Void)

// Extension management
func reloadExtension(extensionIdentifier: String, completion: @escaping (Result<Void, Error>) -> Void)

// Phone number checking
func isCustomerSupportNumber(_ phoneNumber: String) -> Bool

// Settings
func openCallBlockingSettings()
```

### CallIdentifierConfiguration

Configuration struct:

```swift
public struct CallIdentifierConfiguration {
    var customerSupportNumber: String  // E.164 format: "+1234567890"
    var customerSupportLabel: String   // "Customer Support"
    var appName: String                // "MyApp"
    var fullLabel: String { get }      // "MyApp Customer Support ✓"
}
```

### CallDirectoryStatus

Extension status enum:

```swift
public enum CallDirectoryStatus {
    case enabled
    case disabled
    case unknown
    case error(Error)
    
    var description: String { get }
    var isActive: Bool { get }
}
```

### CallObserver

Call state observer:

```swift
public class CallObserver {
    weak var delegate: CallObserverDelegate?
    
    func requestNotificationPermission(completion: @escaping (Bool) -> Void)
    func showCallNotification(message: String)
}

public protocol CallObserverDelegate {
    func callObserver(_ observer: CallObserver, callDidConnect call: CXCall)
    func callObserver(_ observer: CallObserver, callDidEnd call: CXCall)
}
```

## Limitations

Due to iOS platform restrictions:

❌ **Cannot show custom UI during calls** - Apple prohibits this
❌ **Cannot access incoming phone numbers programmatically** - Privacy restriction
❌ **Cannot display overlays on Phone app** - System limitation

✅ **Can identify calls in native Phone app** - Via Call Directory Extension
✅ **Can show notifications** - Limited to non-intrusive notifications
✅ **Can detect call state changes** - Start/end events only

## App Store Compliance

This SDK is designed to comply with Apple's App Store guidelines:

- Uses only public CallKit APIs
- No private APIs or jailbreak detection
- Respects user privacy (no data collection)
- Requires explicit user permission
- Transparent about functionality

### Privacy Policy Requirements

Include in your privacy policy:

```
Call Identification: This app uses CallKit to identify incoming calls 
from customer support for security purposes. Phone numbers are not 
stored or transmitted. This feature requires user activation in iOS 
Settings → Phone → Call Blocking & Identification.
```

## Testing

### Testing on Device

1. Build and install your app with the extension
2. Enable extension in Settings → Phone → Call Blocking & Identification
3. Have someone call from the configured number
4. Verify caller ID shows your custom label

### Testing Checklist

- [ ] Extension appears in Settings
- [ ] Extension can be enabled/disabled
- [ ] Caller ID shows custom label
- [ ] Label appears in green (iOS default for identified calls)
- [ ] Notifications work (if using CallObserver)
- [ ] Settings deep link works

## Troubleshooting

### Extension Not Appearing in Settings

- Verify extension target has correct Info.plist configuration
- Check bundle identifier format
- Ensure extension is included in app bundle
- Clean build folder and rebuild

### Caller ID Not Showing

- Confirm extension is enabled in Settings
- Verify phone number format (use E.164: +1234567890)
- Reload extension after number changes
- Check extension logs in Console.app

### Permission Issues

- Request authorization before using features
- Handle all CallDirectoryStatus cases
- Guide users to Settings if disabled

## Best Practices

1. **Phone Number Format**: Use E.164 format (+1234567890)
2. **Label Length**: Keep under 64 characters
3. **Extension Reload**: Call after configuration changes
4. **User Guidance**: Show clear instructions for Settings activation
5. **Error Handling**: Handle all status cases gracefully

## Support

For issues or questions:
- Check the example app in `CallIdentifierSampleApp/`
- Review Apple's [CallKit Documentation](https://developer.apple.com/documentation/callkit)
- See [Call Directory Extension Guide](https://developer.apple.com/documentation/callkit/cxcalldirectoryprovider)

## License

This SDK is provided as-is.
Ensure compliance with applicable regulations in your jurisdiction.

## Security

For security issues, please report them responsibly.
Do not use this SDK for unauthorized call monitoring.
