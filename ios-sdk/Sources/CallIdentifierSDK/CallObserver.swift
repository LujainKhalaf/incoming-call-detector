import Foundation
import CallKit
import UserNotifications

/// Observer for call state changes
/// Note: iOS restrictions prevent accessing incoming phone numbers during calls
public class CallObserver: NSObject {
    
    /// Delegate to receive call state updates
    public weak var delegate: CallObserverDelegate?
    
    private let callObserver = CXCallObserver()
    
    public override init() {
        super.init()
        callObserver.setDelegate(self, queue: nil)
    }
    
    /// Request permission to show notifications
    public func requestNotificationPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { granted, error in
            if let error = error {
                print("[CallObserver] Notification permission error: \(error.localizedDescription)")
            }
            completion(granted)
        }
    }
    
    /// Show a notification about an active call
    /// - Parameter message: Custom message to display
    public func showCallNotification(message: String) {
        let content = UNMutableNotificationContent()
        content.title = "Call Active"
        content.body = message
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("[CallObserver] Notification error: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - CXCallObserverDelegate

extension CallObserver: CXCallObserverDelegate {
    
    public func callObserver(_ callObserver: CXCallObserver, callChanged call: CXCall) {
        if call.hasConnected && !call.hasEnded {
            // Call is active
            delegate?.callObserver(self, callDidConnect: call)
            
        } else if call.hasEnded {
            // Call ended
            delegate?.callObserver(self, callDidEnd: call)
        }
    }
}

// MARK: - CallObserverDelegate

/// Delegate protocol for receiving call state updates
public protocol CallObserverDelegate: AnyObject {
    
    /// Called when a call connects
    /// - Parameters:
    ///   - observer: The call observer
    ///   - call: The connected call (note: phone number is not available)
    func callObserver(_ observer: CallObserver, callDidConnect call: CXCall)
    
    /// Called when a call ends
    /// - Parameters:
    ///   - observer: The call observer
    ///   - call: The ended call
    func callObserver(_ observer: CallObserver, callDidEnd call: CXCall)
}

// Optional delegate methods
public extension CallObserverDelegate {
    func callObserver(_ observer: CallObserver, callDidConnect call: CXCall) {}
    func callObserver(_ observer: CallObserver, callDidEnd call: CXCall) {}
}
