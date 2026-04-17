import Foundation
import SwiftUI

@Observable
class RemoteControlViewModel {
    let device: SonyDevice
    let onDisconnect: () -> Void
    var isSending = false
    var lastError: String?

    private let client: SonyAPIClient

    init(device: SonyDevice, onDisconnect: @escaping () -> Void) {
        self.device = device
        self.onDisconnect = onDisconnect
        self.client = SonyAPIClient(device: device)
    }

    func sendCommand(_ command: SonyIRCCCommand) async {
        isSending = true
        lastError = nil

        do {
            try await client.sendCommand(command)
            // Haptic feedback
            await MainActor.run {
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                isSending = false
            }
        } catch {
            await MainActor.run {
                lastError = error.localizedDescription
                isSending = false
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.error)
            }
        }
    }
}
