import Foundation

actor SavedDeviceStore {
    static let shared = SavedDeviceStore()
    private let defaults = UserDefaults.standard
    private let selectedDeviceKey = "selectedDevice"

    private init() {}

    func saveSelectedDevice(_ device: SonyDevice) {
        do {
            let data = try JSONEncoder().encode(device)
            defaults.set(data, forKey: selectedDeviceKey)
        } catch {
            print("Failed to save selected device: \(error)")
        }
    }

    func loadSelectedDevice() -> SonyDevice? {
        guard let data = defaults.data(forKey: selectedDeviceKey) else {
            return nil
        }
        do {
            return try JSONDecoder().decode(SonyDevice.self, from: data)
        } catch {
            print("Failed to load selected device: \(error)")
            return nil
        }
    }

    func clearSelectedDevice() {
        defaults.removeObject(forKey: selectedDeviceKey)
    }
}
