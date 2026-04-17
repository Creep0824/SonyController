import SwiftUI

struct DeviceSelectionView: View {
    @State var viewModel: DeviceSelectionViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if viewModel.isScanning {
                        HStack {
                            ProgressView()
                                .progressViewStyle(.circular)
                            Text("Scanning for Sony TVs...")
                        }
                    } else if viewModel.discoveredDevices.isEmpty {
                        ContentUnavailableView {
                            Label("No Devices Found", systemImage: "tv.slash")
                        } description: {
                            Text("Make sure your iPhone and Sony TV are on the same Wi-Fi network.")
                        } actions: {
                            Button("Rescan") {
                                viewModel.startScanning()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    } else {
                        ForEach(viewModel.discoveredDevices) { device in
                            Button {
                                Task {
                                    await viewModel.selectDevice(device)
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "tv")
                                        .foregroundStyle(.blue)
                                    VStack(alignment: .leading) {
                                        Text(device.name)
                                            .foregroundStyle(.primary)
                                        Text(device.ipAddress)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    if viewModel.isConnecting {
                                        ProgressView()
                                    } else {
                                        Image(systemName: "chevron.right")
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .disabled(viewModel.isConnecting)
                        }
                    }
                } header: {
                    Text("Discovered Devices")
                }

                Section {
                    Button("Enter IP Manually") {
                        viewModel.showManualInput = true
                    }
                }

                if let error = viewModel.connectingError {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Requirements")
                            .font(.caption)
                            .foregroundStyle(.primary)
                        Text("• Your iPhone and TV must be on the same Wi-Fi network")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("• Enable \"Remote Control\" on your Sony TV in Settings → Network")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Select TV")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.startScanning()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isScanning)
                }
            }
            .sheet(isPresented: $viewModel.showManualInput) {
                ManualDeviceInputView(viewModel: viewModel)
            }
            .onAppear {
                if viewModel.discoveredDevices.isEmpty {
                    viewModel.startScanning()
                }
            }
            .onDisappear {
                viewModel.stopScanning()
            }
        }
    }
}

struct ManualDeviceInputView: View {
    @Environment(\.dismiss) private var dismiss
    @State var viewModel: DeviceSelectionViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("IP Address", text: $viewModel.manualIP)
                        .keyboardType(.decimalPad)
                        .autocorrectionDisabled()
                    TextField("Device Name (Optional)", text: $viewModel.manualName)
                } header: {
                    Text("Enter TV IP Address")
                }

                if let error = viewModel.connectingError {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Manual Input")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Connect") {
                        Task {
                            await viewModel.addManualDevice()
                        }
                    }
                    .disabled(viewModel.isConnecting || viewModel.manualIP.isEmpty)
                }
            }
        }
    }
}

#Preview {
    DeviceSelectionView(viewModel: DeviceSelectionViewModel(onDeviceSelected: { _ in }))
}
