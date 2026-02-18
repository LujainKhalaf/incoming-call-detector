import Foundation

/// Status of the Call Directory Extension
public enum CallDirectoryStatus {
    /// Extension is enabled and active
    case enabled
    
    /// Extension is disabled by user
    case disabled
    
    /// Extension status is unknown
    case unknown
    
    /// Error occurred while checking status
    case error(Error)
    
    /// User-friendly description of the status
    public var description: String {
        switch self {
        case .enabled:
            return "Call identification is active"
        case .disabled:
            return "Call identification is disabled. Enable it in Settings → Phone → Call Blocking & Identification"
        case .unknown:
            return "Call identification status is unknown"
        case .error(let error):
            return "Error: \(error.localizedDescription)"
        }
    }
    
    /// Whether the extension is currently active
    public var isActive: Bool {
        if case .enabled = self {
            return true
        }
        return false
    }
}
