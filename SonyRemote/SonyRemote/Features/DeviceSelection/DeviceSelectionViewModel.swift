import Foundation
import SwiftUI

@Observable
class DeviceSelectionViewModel {
    var discoveredDevices: [SonyDevice] = []
    var isScanning = false
    var showManualInput = false
    var manualIP = ""
    var manualName = "Sony TV"
    var connectingError: String?
    var isConnecting = false

    private let scanner = DeviceScanner()
    let onDeviceSelected: (SonyDevice) -> Void

    init(onDeviceSelected: @escaping (SonyDevice) -> Void) {
        self.onDeviceSelected = onDeviceSelected
        scanner.onDevicesUpdated = { [weak self] devices in
            self?.discoveredDevices = devices
        }
    }

    func startScanning() {
        connectingError = nil
        discoveredDevices.removeAll()
        isScanning = true
        scanner.startScan()
        isScanning = scanner.isScanning
    }

    func stopScanning() {
        scanner.stopScan()
        isScanning = false
    }

    func selectDevice(_ device: SonyDevice) async {
        isConnecting = true
        connectingError = nil

        let client = SonyAPIClient(device: device)
        do {
            _ = try await client.validateConnection()
            await MainActor.run {
                isConnecting = false
                onDeviceSelected(device)
            }
        } catch {
            await MainActor.run {
                connectingError = error.localizedDescription
                isConnecting = false
            }
        }
    }

    func addManualDevice() async {
        let ip = manualIP.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !ip.isEmpty else {
            connectingError = "Please enter an IP address"
            return
        }

        let name = manualName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Sony TV" : manualName
        let device = SonyDevice(name: name, ipAddress: ip, port: 80)

        await selectDevice(device)
    }
}
