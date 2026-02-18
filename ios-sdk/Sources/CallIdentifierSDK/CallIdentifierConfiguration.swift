import Foundation

/// Configuration for the Call Identifier SDK
public struct CallIdentifierConfiguration {
    
    /// The customer support phone number to identify
    /// Should be in E.164 format (e.g., "+1234567890")
    public var customerSupportNumber: String
    
    /// Label to display for customer support calls in iOS caller ID
    /// Maximum 64 characters
    public var customerSupportLabel: String
    
    /// App name for display purposes
    public var appName: String
    
    /// Initialize with default values
    public init(
        customerSupportNumber: String = "+1234567890",
        customerSupportLabel: String = "Customer Support",
        appName: String = "MyApp"
    ) {
        self.customerSupportNumber = customerSupportNumber
        self.customerSupportLabel = customerSupportLabel
        self.appName = appName
    }
    
    /// Full label that will be shown in caller ID
    public var fullLabel: String {
        return "\(appName) \(customerSupportLabel) ✓"
    }
}
