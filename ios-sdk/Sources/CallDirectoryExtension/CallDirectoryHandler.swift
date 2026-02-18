import Foundation
import CallKit

/// Call Directory Extension Handler
/// This must be used in a separate Call Directory Extension target
/// 
/// IMPORTANT: This file should be added to your Call Directory Extension target,
/// NOT your main app target. See README for setup instructions.
open class CallDirectoryHandler: CXCallDirectoryProvider {
    
    /// Override this property in your extension to provide the customer support number
    /// Should be in E.164 format (e.g., "+1234567890")
    open var customerSupportNumber: String {
        return "+1234567890" // Override this in your extension
    }
    
    /// Override this property to customize the caller ID label
    open var customerSupportLabel: String {
        return "MyApp Customer Support ✓" // Override this in your extension
    }
    
    open override func beginRequest(with context: CXCallDirectoryExtensionContext) {
        context.delegate = self
        
        do {
            if context.isIncremental {
                try addOrRemoveIncrementalIdentificationPhoneNumbers(to: context)
            } else {
                try addAllIdentificationPhoneNumbers(to: context)
            }
            
            context.completeRequest()
        } catch {
            print("[CallDirectoryHandler] Error: \(error.localizedDescription)")
            context.cancelRequest(withError: error)
        }
    }
    
    /// Add all phone numbers for identification
    private func addAllIdentificationPhoneNumbers(to context: CXCallDirectoryExtensionContext) throws {
        guard let phoneNumber = phoneNumberToInt64(customerSupportNumber) else {
            print("[CallDirectoryHandler] Invalid phone number format: \(customerSupportNumber)")
            return
        }
        
        // Add the customer support number with label
        // Phone numbers must be added in ascending numerical order
        context.addIdentificationEntry(
            withNextSequentialPhoneNumber: phoneNumber,
            label: customerSupportLabel
        )
        
        print("[CallDirectoryHandler] Added identification entry: \(customerSupportNumber)")
    }
    
    /// Handle incremental updates
    private func addOrRemoveIncrementalIdentificationPhoneNumbers(to context: CXCallDirectoryExtensionContext) throws {
        // For this use case, full reload is typically sufficient
        // You can implement incremental updates here if needed
        try addAllIdentificationPhoneNumbers(to: context)
    }
    
    /// Convert phone number string to CXCallDirectoryPhoneNumber (Int64)
    private func phoneNumberToInt64(_ phoneNumber: String) -> CXCallDirectoryPhoneNumber? {
        let digitsOnly = phoneNumber.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        return CXCallDirectoryPhoneNumber(digitsOnly)
    }
}

// MARK: - CXCallDirectoryExtensionContextDelegate

extension CallDirectoryHandler: CXCallDirectoryExtensionContextDelegate {
    
    public func requestFailed(for extensionContext: CXCallDirectoryExtensionContext, withError error: Error) {
        print("[CallDirectoryHandler] Request failed: \(error.localizedDescription)")
    }
}
