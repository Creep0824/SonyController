import SwiftUI

@Observable
class MainCoordinator {
    var selectedDevice: SonyDevice?
    var showDeviceSelection = false

    init() {
        selectedDevice = SavedDeviceStore.shared.loadSelectedDevice()
        if selectedDevice == nil {
            showDeviceSelection = true
        }
    }

    func selectDevice(_ device: SonyDevice) {
        selectedDevice = device
        SavedDeviceStore.shared.saveSelectedDevice(device)
        showDeviceSelection = false
    }

    func clearSelection() {
        selectedDevice = nil
        SavedDeviceStore.shared.clearSelectedDevice()
        showDeviceSelection = true
    }
}

struct MainCoordinatorView: View {
    @State private var coordinator = MainCoordinator()

    var body: some View {
        Group {
            if let device = coordinator.selectedDevice {
                RemoteControlView(
                    viewModel: RemoteControlViewModel(
                        device: device,
                        onDisconnect: {
                            coordinator.clearSelection()
                        }
                    )
                )
            } else {
                DeviceSelectionView(
                    viewModel: DeviceSelectionViewModel(
                        onDeviceSelected: { device in
                            coordinator.selectDevice(device)
                        }
                    )
                )
            }
        }
        .sheet(isPresented: $coordinator.showDeviceSelection) {
            DeviceSelectionView(
                viewModel: DeviceSelectionViewModel(
                    onDeviceSelected: { device in
                        coordinator.selectDevice(device)
                    }
                )
            )
        }
    }
}
