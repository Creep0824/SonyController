import Foundation

enum SonyIRCCCommand: String {
    // Power
    case power = "AAAA"

    // Volume
    case volumeUp = "AA01"
    case volumeDown = "AA02"
    case mute = "AA03"

    // Navigation
    case up = "0000"
    case down = "0001"
    case left = "0002"
    case right = "0003"
    case enter = "0004"
    case back = "0007"
    case home = "0024"

    var displayName: String {
        switch self {
        case .power: return "Power"
        case .volumeUp: return "Volume Up"
        case .volumeDown: return "Volume Down"
        case .mute: return "Mute"
        case .up: return "Up"
        case .down: return "Down"
        case .left: return "Left"
        case .right: return "Right"
        case .enter: return "Enter"
        case .back: return "Back"
        case .home: return "Home"
        }
    }
}

struct SonyIRCCRequest {
    let method = "XRCCRemoteControl"
    let version = "1.0"
    let id = 1
    let params: [String]

    init(command: SonyIRCCCommand) {
        self.params = [command.rawValue]
    }
}

// MARK: - Encodable
extension SonyIRCCRequest: Encodable {}

enum SonyAPIError: Error {
    case invalidURL
    case invalidResponse
    case requestFailed(String)
    case networkError(Error)
}

extension SonyAPIError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid device URL"
        case .invalidResponse:
            return "Invalid response from TV"
        case .requestFailed(let message):
            return "Request failed: \(message)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
