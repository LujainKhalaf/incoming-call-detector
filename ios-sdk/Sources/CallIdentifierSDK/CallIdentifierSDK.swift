import Foundation
import UIKit
import CallKit

/// Main SDK class for Call Identifier functionality
/// This is the primary interface for integrating call identification into your app
public class CallIdentifierSDK {
    
    /// Shared singleton instance
    public static let shared = CallIdentifierSDK()
    
    /// Configuration for the SDK
    public var configuration: CallIdentifierConfiguration
    
    private init() {
        self.configuration = CallIdentifierConfiguration()
    }
    
    /// Configure the SDK with your customer support number
    /// - Parameter configuration: Configuration object with customer support details
    public func configure(with configuration: CallIdentifierConfiguration) {
        self.configuration = configuration
    }
    
    /// Request authorization to use Call Directory functionality
    /// - Parameters:
    ///   - extensionIdentifier: Your Call Directory Extension bundle identifier
    ///   - completion: Callback with authorization status
    public func requestAuthorization(
        extensionIdentifier: String,
        completion: @escaping (CallDirectoryStatus) -> Void
    ) {
        CXCallDirectoryManager.sharedInstance.getEnabledStatusForExtension(
            withIdentifier: extensionIdentifier
        ) { status, error in
            if let error = error {
                print("[CallIdentifierSDK] Error getting extension status: \(error.localizedDescription)")
                completion(.error(error))
                return
            }
            
            switch status {
            case .enabled:
                completion(.enabled)
            case .disabled:
                completion(.disabled)
            case .unknown:
                completion(.unknown)
            @unknown default:
                completion(.unknown)
            }
        }
    }
    
    /// Reload the call directory extension to update caller identification data
    /// - Parameters:
    ///   - extensionIdentifier: Your Call Directory Extension bundle identifier
    ///   - completion: Callback with reload result
    public func reloadExtension(
        extensionIdentifier: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        CXCallDirectoryManager.sharedInstance.reloadExtension(
            withIdentifier: extensionIdentifier
        ) { error in
            if let error = error {
                print("[CallIdentifierSDK] Error reloading extension: \(error.localizedDescription)")
                completion(.failure(error))
            } else {
                print("[CallIdentifierSDK] Extension reloaded successfully")
                completion(.success(()))
            }
        }
    }
    
    /// Check if a phone number matches the configured customer support number
    /// - Parameter phoneNumber: The phone number to check
    /// - Returns: True if the number matches customer support
    public func isCustomerSupportNumber(_ phoneNumber: String) -> Bool {
        let normalizedInput = normalizePhoneNumber(phoneNumber)
        let normalizedSupport = normalizePhoneNumber(configuration.customerSupportNumber)
        
        return normalizedInput == normalizedSupport
    }
    
    /// Open iOS Settings to the Call Blocking & Identification page
    public func openCallBlockingSettings() {
        if let url = URL(string: "App-prefs:Phone") {
            if #available(iOS 10.0, *) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }
    
    /// Normalize phone number by removing non-digit characters
    /// - Parameter phoneNumber: Raw phone number string
    /// - Returns: Normalized phone number with only digits
    internal func normalizePhoneNumber(_ phoneNumber: String) -> String {
        return phoneNumber.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
    }
}
