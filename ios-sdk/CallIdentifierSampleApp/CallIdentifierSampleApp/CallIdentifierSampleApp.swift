import SwiftUI
import CallIdentifierSDK

@main
struct CallIdentifierSampleApp: App {
    
    init() {
        // Configure the SDK on app launch
        let config = CallIdentifierConfiguration(
            customerSupportNumber: "+96562221022",
            customerSupportLabel: "Customer Support",
            appName: "SampleApp"
        )
        
        CallIdentifierSDK.shared.configure(with: config)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
