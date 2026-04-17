import Foundation

@Observable
class DeviceScanner: NSObject {
    private var discoveredDevices: [SonyDevice] = []
    var isScanning = false
    private var scanTimer: Timer?

    var onDevicesUpdated: (([SonyDevice]) -> Void)?

    private var associatedData: [String: [String: String]] = [:]

    override init() {
        super.init()
    }

    func startScan() {
        discoveredDevices.removeAll()
        isScanning = true
        onDevicesUpdated?(discoveredDevices)

        // SSDP M-SEARCH broadcast for Sony devices
        sendSSDPSearch()

        // Stop scanning after 10 seconds
        scanTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: false) { [weak self] _ in
            self?.stopScan()
        }
    }

    func stopScan() {
        isScanning = false
        scanTimer?.invalidate()
        scanTimer = nil
    }

    private func sendSSDPSearch() {
        let groupAddress = "239.255.255.250"
        let port: UInt16 = 1900

        let searchMessage = """
        M-SEARCH * HTTP/1.1\r\n\
        HOST: \(groupAddress):\(port)\r\n\
        MAN: "ssdp:discover"\r\n\
        MX: 3\r\n\
        ST: urn:schemas-sony-com:service:IRCC:1\r\n\
        \r\n\
        """

        guard let data = searchMessage.data(using: .utf8) else {
            return
        }

        do {
            let socket = try SSDPSocket(groupAddress: groupAddress, port: port)
            try socket.send(data: data)

            // Start listening for responses in background
            Task {
                await listenForResponses(on: socket)
            }
        } catch {
            print("SSDP socket error: \(error)")
        }
    }

    private func listenForResponses(on socket: SSDPSocket) async {
        while isScanning {
            do {
                if let data = try socket.receive(maxSize: 1024) {
                    parseSSDPResponse(data)
                }
            } catch {
                print("SSDP receive error: \(error)")
            }
        }
        socket.close()
    }

    private func parseSSDPResponse(_ data: Data) {
        guard let response = String(data: data, encoding: .utf8) else {
            return
        }

        // Extract location header
        let lines = response.components(separatedBy: .newlines)
        var location: String?
        var server: String?

        for line in lines {
            let lowercased = line.lowercased()
            if lowercased.hasPrefix("location:") {
                location = line.components(separatedBy: ":").dropFirst().joined(separator: ":").trimmingCharacters(in: .whitespacesAndNewlines)
            } else if lowercased.hasPrefix("server:") {
                server = line.components(separatedBy: ":").dropFirst().joined(separator: ":").trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }

        // Check if it's a Sony device
        if let server = server, server.lowercased().contains("sony"), let location = location {
            parseLocation(location)
        } else if location != nil && response.lowercased().contains("sony") {
            parseLocation(location!)
        }
    }

    private func parseLocation(_ locationString: String) {
        guard let url = URL(string: locationString),
              let host = url.host else {
            return
        }

        // Already have this device?
        if discoveredDevices.contains(where: { $0.ipAddress == host }) {
            return
        }

        // Get friendly name by fetching the description XML
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let xmlString = String(data: data, encoding: .utf8) {
                    let deviceName = parseFriendlyName(from: xmlString) ?? "Sony TV"
                    let device = SonyDevice(name: deviceName, ipAddress: host, port: 80)
                    DispatchQueue.main.async {
                        self.discoveredDevices.append(device)
                        self.onDevicesUpdated?(self.discoveredDevices)
                    }
                } else {
                    // Add with default name if we can't parse
                    DispatchQueue.main.async {
                        let device = SonyDevice(name: "Sony TV", ipAddress: host, port: 80)
                        if !self.discoveredDevices.contains(where: { $0.ipAddress == host }) {
                            self.discoveredDevices.append(device)
                            self.onDevicesUpdated?(self.discoveredDevices)
                        }
                    }
                }
            } catch {
                print("Failed to fetch device description: \(error)")
            }
        }
    }

    private func parseFriendlyName(from xml: String) -> String? {
        // Simple regex extract for <friendlyName>
        if let range = xml.range(of: "<friendlyName>[^<]+</friendlyName>", options: .regularExpression) {
            let fullTag = xml[range]
            let name = fullTag
                .replacingOccurrences(of: "<friendlyName>", with: "")
                .replacingOccurrences(of: "</friendlyName>", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return name
        }
        return nil
    }
}

// Simple UDP socket for SSDP
class SSDPSocket {
    private var socketFileDescriptor: CInt = -1
    private let groupAddress: String
    private let port: UInt16

    init(groupAddress: String, port: UInt16) throws {
        self.groupAddress = groupAddress
        self.port = port
        try createSocket()
    }

    private func createSocket() throws {
        socketFileDescriptor = socket(AF_INET, SOCK_DGRAM, 0)
        guard socketFileDescriptor >= 0 else {
            throw NSError(domain: "SSDPSocket", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create socket"])
        }

        // Enable broadcast
        var broadcastEnable: CInt = 1
        let result = setsockopt(socketFileDescriptor, SOL_SOCKET, SO_BROADCAST, &broadcastEnable, socklen_t(MemoryLayout.size(ofValue: broadcastEnable)))
        guard result == 0 else {
            close(socketFileDescriptor)
            throw NSError(domain: "SSDPSocket", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to enable broadcast"])
        }
    }

    func send(data: Data) throws {
        var addr = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = port.bigEndian
        inet_pton(AF_INET, groupAddress, &addr.sin_addr)

        try data.withUnsafeBytes { buffer in
            let sentCount = sendto(socketFileDescriptor, buffer.baseAddress, data.count, 0, withUnsafePointer(to: &addr) {
                $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    $0
                }
            }, socklen_t(MemoryLayout<sockaddr_in>.size))
            guard sentCount >= 0 else {
                throw NSError(domain: "SSDPSocket", code: -3, userInfo: [NSLocalizedDescriptionKey: "Failed to send data"])
            }
        }
    }

    func receive(maxSize: Int) throws -> Data? {
        var buffer = [UInt8](repeating: 0, count: maxSize)
        var addr = sockaddr_in()
        var addrLen = socklen_t(MemoryLayout.size(ofValue: addr))

        let receivedCount = recvfrom(socketFileDescriptor, &buffer, maxSize, 0, withUnsafeMutablePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                $0
            }
        }, &addrLen)

        guard receivedCount > 0 else {
            return nil
        }

        return Data(buffer[0..<receivedCount])
    }

    func close() {
        if socketFileDescriptor >= 0 {
            close(socketFileDescriptor)
            socketFileDescriptor = -1
        }
    }

    deinit {
        close()
    }
}
