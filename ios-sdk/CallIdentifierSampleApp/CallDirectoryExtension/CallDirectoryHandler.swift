import Foundation
import CallKit

class CallDirectoryHandler: CXCallDirectoryProvider {
    
    override func beginRequest(with context: CXCallDirectoryExtensionContext) {
        context.delegate = self
        
        // Check if we should add or remove phone numbers
        if context.isIncremental {
            addOrRemoveIncrementalBlockingPhoneNumbers(to: context)
            addOrRemoveIncrementalIdentificationPhoneNumbers(to: context)
        } else {
            addAllBlockingPhoneNumbers(to: context)
            addAllIdentificationPhoneNumbers(to: context)
        }
        
        context.completeRequest()
    }
    
    private func addAllBlockingPhoneNumbers(to context: CXCallDirectoryExtensionContext) {
        // For blocking numbers, add phone numbers to block here
        // Phone numbers must be in E.164 format (country code + number)
        // and must be added in numerically ascending order
        
        // Example: Block spam numbers (if needed in the future)
        // let phoneNumbers: [CXCallDirectoryPhoneNumber] = [
        //     1234567890,
        //     9876543210
        // ]
        // 
        // for phoneNumber in phoneNumbers {
        //     context.addBlockingEntry(withNextSequentialPhoneNumber: phoneNumber)
        // }
    }
    
    private func addAllIdentificationPhoneNumbers(to context: CXCallDirectoryExtensionContext) {
        // Get the customer support number from shared storage
        let defaults = UserDefaults(suiteName: "group.com.example.CallIdentifierSampleApp")
        
        // Get the configured support number (default to example)
        let supportNumberString = defaults?.string(forKey: "customerSupportNumber") ?? "+96562221022"
        
        // Convert to E.164 format (remove non-digits except +)
        let digitsOnly = supportNumberString.filter { $0.isNumber }
        
        if let phoneNumber = CXCallDirectoryPhoneNumber(digitsOnly) {
            // Add identification entry
            // Phone numbers must be added in numerically ascending order
            context.addIdentificationEntry(
                withNextSequentialPhoneNumber: phoneNumber,
                label: "Customer Support"
            )
        }
        
        // Add additional support numbers if needed
        // Example: Add multiple customer support lines
        // let additionalNumbers: [(CXCallDirectoryPhoneNumber, String)] = [
        //     (1234567891, "Customer Support - Sales"),
        //     (1234567892, "Customer Support - Technical")
        // ]
        //
        // for (number, label) in additionalNumbers.sorted(by: { $0.0 < $1.0 }) {
        //     context.addIdentificationEntry(withNextSequentialPhoneNumber: number, label: label)
        // }
    }
    
    private func addOrRemoveIncrementalBlockingPhoneNumbers(to context: CXCallDirectoryExtensionContext) {
        // Handle incremental updates for blocking numbers
        // This is called when the extension needs to update existing data
        
        // Example: Remove previously blocked numbers
        // let phoneNumbersToRemove: [CXCallDirectoryPhoneNumber] = []
        // for phoneNumber in phoneNumbersToRemove {
        //     context.removeBlockingEntry(withPhoneNumber: phoneNumber)
        // }
        
        // Example: Add new numbers to block
        // let phoneNumbersToAdd: [CXCallDirectoryPhoneNumber] = []
        // for phoneNumber in phoneNumbersToAdd {
        //     context.addBlockingEntry(withNextSequentialPhoneNumber: phoneNumber)
        // }
    }
    
    private func addOrRemoveIncrementalIdentificationPhoneNumbers(to context: CXCallDirectoryExtensionContext) {
        // Handle incremental updates for identification numbers
        
        // Example: Remove old identification entries
        // let phoneNumbersToRemove: [CXCallDirectoryPhoneNumber] = []
        // for phoneNumber in phoneNumbersToRemove {
        //     context.removeIdentificationEntry(withPhoneNumber: phoneNumber)
        // }
        
        // Example: Add new identification entries
        // Get updated support number and add it
        let defaults = UserDefaults(suiteName: "group.com.example.CallIdentifierSampleApp")
        let supportNumberString = defaults?.string(forKey: "customerSupportNumber") ?? "+96562221022"
        let digitsOnly = supportNumberString.filter { $0.isNumber }
        
        if let phoneNumber = CXCallDirectoryPhoneNumber(digitsOnly) {
            context.addIdentificationEntry(
                withNextSequentialPhoneNumber: phoneNumber,
                label: "Customer Support"
            )
        }
    }
}

extension CallDirectoryHandler: CXCallDirectoryExtensionContextDelegate {
    
    func requestFailed(for extensionContext: CXCallDirectoryExtensionContext, withError error: Error) {
        // Handle errors here
        print("[CallDirectoryExtension] Request failed with error: \(error.localizedDescription)")
    }
}
