import SwiftUI

struct SettingsView: View {
    let onDisconnect: () -> Void

    var body: some View {
        List {
            Section {
                Button(role: .destructive) {
                    onDisconnect()
                } label: {
                    HStack {
                        Image(systemName: "tv.badge.xmark")
                            .foregroundStyle(.red)
                        Text("Disconnect TV")
                            .foregroundStyle(.red)
                    }
                }
            }

            Section {
                HStack {
                    Image(systemName: "info.circle")
                    Text("Version")
                    Spacer()
                    Text("1.0")
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("About")
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack {
        SettingsView(onDisconnect: {})
    }
}
