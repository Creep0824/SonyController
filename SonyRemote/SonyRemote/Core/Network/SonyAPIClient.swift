import Foundation

actor SonyAPIClient {
    private let device: SonyDevice
    private let session = URLSession.shared

    init(device: SonyDevice) {
        self.device = device
    }

    func sendCommand(_ command: SonyIRCCCommand) async throws {
        guard let url = URL(string: "http://\(device.ipAddress):\(device.port)/sony/ircc") else {
            throw SonyAPIError.invalidURL
        }

        let request = SonyIRCCRequest(command: command)
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.timeoutInterval = 5

        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw SonyAPIError.networkError(error)
        }

        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw SonyAPIError.invalidResponse
        }

        // Check response for errors
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let error = json["error"] as? [Any],
           let message = error.first as? String {
            throw SonyAPIError.requestFailed(message)
        }
    }

    func validateConnection() async throws -> Bool {
        // Just check if we can connect to the endpoint
        guard let url = URL(string: "http://\(device.ipAddress):\(device.port)/sony/ircc") else {
            throw SonyAPIError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "HEAD"
        urlRequest.timeoutInterval = 3

        do {
            let (_, response) = try await session.data(for: urlRequest)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) || httpResponse.statusCode == 400 || httpResponse.statusCode == 405 else {
                throw SonyAPIError.invalidResponse
            }
            // 400/405 still means the endpoint exists - connection is valid
            return true
        } catch {
            throw SonyAPIError.networkError(error)
        }
    }
}
