import Foundation

struct SonyDevice: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let ipAddress: String
    let port: Int

    init(id: UUID = UUID(), name: String, ipAddress: String, port: Int = 80) {
        self.id = id
        self.name = name
        self.ipAddress = ipAddress
        self.port = port
    }

    var baseURL: URL? {
        URL(string: "http://\(ipAddress):\(port)/sony")
    }
}
