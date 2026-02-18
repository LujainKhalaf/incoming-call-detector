# Call Identifier Sample App

A complete iOS sample application demonstrating the CallIdentifierSDK with a fully functional Call Directory Extension.

## Project Structure

```
CallIdentifierSampleApp/
├── CallIdentifierSampleApp.xcodeproj/    # Xcode project file
├── CallIdentifierSampleApp/               # Main app target
│   ├── CallIdentifierSampleApp.swift     # App entry point
│   ├── ContentView.swift                 # SwiftUI main view
│   ├── Assets.xcassets/                  # App assets
│   ├── Info.plist                        # App configuration
│   └── CallIdentifierSampleApp.entitlements  # App Group entitlements
└── CallDirectoryExtension/                # Extension target
    ├── CallDirectoryHandler.swift        # Extension implementation
    ├── Info.plist                        # Extension configuration
    └── CallDirectoryExtension.entitlements   # Extension entitlements
```

## Features

- ✅ Full CallKit Call Directory Extension integration
- ✅ Customer support number configuration
- ✅ Call directory status monitoring
- ✅ App Group data sharing between app and extension
- ✅ Settings deep linking
- ✅ Real-time extension status updates
- ✅ SwiftUI modern interface

## Requirements

- Xcode 14.0+
- iOS 15.6+ (deployment target)
- Physical iOS device (CallKit doesn't work on simulators)

## Setup & Running

### 1. Open the Project

```bash
cd ios-sdk/CallIdentifierSampleApp
open CallIdentifierSampleApp.xcodeproj
```

### 2. Build and Run

1. Select a **physical iOS device** as the run destination (not simulator)
2. Press **⌘R** to build and run
3. The app will install both the main app and the Call Directory Extension

### 3. Enable Call Identification

After the app launches:

1. Tap **"Open Settings"** button in the app (or manually go to Settings)
2. Navigate to **Settings → Phone → Call Blocking & Identification**
3. Find **"CallIdentifierSampleApp"** and toggle it **ON**
4. Return to the app

### 4. Configure Support Number

1. Enter your customer support phone number (e.g., `+1234567890`)
2. The number should be in **E.164 format** (include country code with +)
3. Tap **"Update Number"** or the app will auto-save

### 5. Test Call Identification

1. Have someone call from the configured number
2. You'll see the caller identified as **"Customer Support"** in the Phone app
3. The identification appears in the native iOS caller ID display

## How It Works

### App Group Communication

The app and extension share data using App Groups:
- **Group ID**: `group.com.example.CallIdentifierSampleApp`
- **Shared Data**: Customer support phone number
- **Storage**: UserDefaults with suite name

```swift
// Main App stores number
let defaults = UserDefaults(suiteName: "group.com.example.CallIdentifierSampleApp")
defaults?.set("+1234567890", forKey: "customerSupportNumber")

// Extension reads number
let defaults = UserDefaults(suiteName: "group.com.example.CallIdentifierSampleApp")
let number = defaults?.string(forKey: "customerSupportNumber")
```

### Call Directory Extension

The extension (`CallDirectoryHandler.swift`) implements:

```swift
override func beginRequest(with context: CXCallDirectoryExtensionContext) {
    // Read configured number from shared storage
    let supportNumber = getUserConfiguredNumber()
    
    // Add identification entry
    context.addIdentificationEntry(
        withNextSequentialPhoneNumber: supportNumber,
        label: "Customer Support"
    )
    
    context.completeRequest()
}
```

## Troubleshooting

### Extension Not Showing in Settings

**Problem**: Extension doesn't appear in Call Blocking & Identification settings

**Solutions**:
- Clean build folder (⌘⇧K)
- Delete app from device
- Rebuild and reinstall
- Check that both targets built successfully
- Verify Info.plist has correct extension configuration

### Caller ID Not Appearing

**Problem**: Incoming call doesn't show "Customer Support"

**Solutions**:
- Verify extension is **enabled** in Settings
- Check phone number format is **E.164** (+1234567890)
- Ensure number is exactly as stored (no extra spaces/characters)
- Try reloading extension from the app
- Must test on **physical device**, not simulator

### CallKit Errors on Simulator

**Problem**: App shows CallKit errors when running on simulator

**Expected**: This is normal - CallKit call directory features don't work on simulators. You'll see errors like:
```
[CallIdentifierSDK] Error getting extension status: 
com.apple.CallKit.error.calldirectorymanager error 1
```

**Solution**: Deploy to a real iOS device for full functionality

## Code Overview

### Main App (CallIdentifierSampleApp.swift)

```swift
import SwiftUI
import CallIdentifierSDK

@main
struct CallIdentifierSampleApp: App {
    init() {
        // Configure SDK with customer support number
        let config = CallIdentifierConfiguration(
            customerSupportNumber: "+1234567890",
            customerSupportLabel: "Customer Support",
            appName: "CallIdentifier"
        )
        CallIdentifierSDK.shared.configure(with: config)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

### Content View (ContentView.swift)

Demonstrates:
- Call directory status checking
- Extension enabling/reloading
- Settings navigation
- Number configuration UI

### Extension (CallDirectoryHandler.swift)

Implements:
- `beginRequest(with:)` - Main entry point
- Phone number identification logic
- Shared data reading
- Incremental updates support

## Customization

### Change Bundle Identifier

1. Select project in Xcode
2. Select each target (app and extension)
3. Update Bundle Identifier in **Signing & Capabilities**
4. Update App Group name in entitlements files
5. Update App Group name in code

### Change Support Label

Edit `CallDirectoryHandler.swift`:

```swift
context.addIdentificationEntry(
    withNextSequentialPhoneNumber: phoneNumber,
    label: "Your Custom Label"  // Change this
)
```

### Add Multiple Numbers

Extend `CallDirectoryHandler.swift`:

```swift
let numbers: [(CXCallDirectoryPhoneNumber, String)] = [
    (1234567890, "Customer Support"),
    (9876543210, "Sales Team"),
    (5551234567, "Technical Support")
]

for (number, label) in numbers.sorted(by: { $0.0 < $1.0 }) {
    context.addIdentificationEntry(
        withNextSequentialPhoneNumber: number,
        label: label
    )
}
```

## Building for Distribution

### Development

```bash
xcodebuild -project CallIdentifierSampleApp.xcodeproj \
    -scheme CallIdentifierSampleApp \
    -destination 'platform=iOS,name=Your iPhone' \
    clean build
```

### Archive for TestFlight/App Store

1. **Product → Archive** in Xcode
2. Ensure both app and extension are code signed
3. Upload to App Store Connect
4. Submit for review

### Required Capabilities

In App Store Connect, declare:
- CallKit usage
- Call Directory Extension
- Background modes (if using call observer)

## App Store Submission

### Privacy Declaration

Include in App Store submission:

**CallKit Usage Description**: 
```
This app uses CallKit to identify incoming calls from customer support 
for security and convenience. The app does not store or transmit phone 
numbers. Users must manually enable this feature in iOS Settings.
```

### Review Notes

Include instructions for testers:
```
To test call identification:
1. Enable extension in Settings → Phone → Call Blocking & Identification
2. Configure a test phone number in the app
3. Call from that number to verify identification
```

## License

Sample app for demonstration purposes. Customize as needed for your app.
