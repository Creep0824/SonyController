import SwiftUI

struct RemoteControlView: View {
    @State var viewModel: RemoteControlViewModel

    var body: some View {
        VStack(spacing: 20) {
            header
            Spacer()
            directionPad
            Spacer()
            volumeControls
            Spacer()
        }
        .padding()
        .navigationTitle(viewModel.device.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Change TV") {
                    viewModel.onDisconnect()
                }
            }
        }
        .alert("Error", isPresented: .constant(viewModel.lastError != nil)) {
            Button("OK") {
                viewModel.lastError = nil
            }
        } message: {
            Text(viewModel.lastError ?? "")
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            remoteButton(systemName: "power", role: .power, size: .wide) {
                Task { await viewModel.sendCommand(.power) }
            }
            .frame(width: 120)
        }
    }

    private var directionPad: some View {
        VStack(spacing: 16) {
            // Up
            remoteButton(systemName: "chevron.up") {
                Task { await viewModel.sendCommand(.up) }
            }
            .frame(width: 80, height: 80)

            HStack(spacing: 16) {
                // Left
                remoteButton(systemName: "chevron.left") {
                    Task { await viewModel.sendCommand(.left) }
                }
                .frame(width: 80, height: 80)

                // OK / Enter
                remoteButton(title: "OK", role: .confirm) {
                    Task { await viewModel.sendCommand(.enter) }
                }
                .frame(width: 80, height: 80)

                // Right
                remoteButton(systemName: "chevron.right") {
                    Task { await viewModel.sendCommand(.right) }
                }
                .frame(width: 80, height: 80)
            }

            // Down
            remoteButton(systemName: "chevron.down") {
                Task { await viewModel.sendCommand(.down) }
            }
            .frame(width: 80, height: 80)
        }
    }

    private var volumeControls: some View {
        HStack(spacing: 16) {
            // Volume Down
            remoteButton(systemName: "speaker.minus") {
                Task { await viewModel.sendCommand(.volumeDown) }
            }
            .frame(height: 60)

            // Mute
            remoteButton(systemName: "speaker.slash") {
                Task { await viewModel.sendCommand(.mute) }
            }
            .frame(height: 60)

            // Volume Up
            remoteButton(systemName: "speaker.plus") {
                Task { await viewModel.sendCommand(.volumeUp) }
            }
            .frame(height: 60)
        }
    }

    private func remoteButton(
        systemName: String,
        role: ButtonRole? = nil,
        size: ButtonSize = .normal,
        action: @escaping () -> Void
    ) -> some View {
        Button(role: role) {
            action()
        } label: {
            Image(systemName: systemName)
                .font(.system(size: size.iconSize, weight: .medium))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(RemoteButtonStyle(size: size))
        .disabled(viewModel.isSending)
    }

    private func remoteButton(
        title: String,
        role: ButtonRole? = nil,
        size: ButtonSize = .normal,
        action: @escaping () -> Void
    ) -> some View {
        Button(role: role) {
            action()
        } label: {
            Text(title)
                .font(.system(size: size.iconSize * 0.8, weight: .semibold))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(RemoteButtonStyle(size: size))
        .disabled(viewModel.isSending)
    }
}

enum ButtonSize {
    case normal
    case wide

    var iconSize: CGFloat {
        switch self {
        case .normal: return 28
        case .wide: return 24
        }
    }
}

struct RemoteButtonStyle: ButtonStyle {
    let size: ButtonSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(configuration.isPressed ? Color.accentColor : Color(.secondarySystemBackground))
            )
            .foregroundStyle(configuration.isPressed ? .white : .primary)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    NavigationStack {
        RemoteControlView(
            viewModel: RemoteControlViewModel(
                device: SonyDevice(name: "Living Room TV", ipAddress: "192.168.1.100"),
                onDisconnect: {}
            )
        )
    }
}
