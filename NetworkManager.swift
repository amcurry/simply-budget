import Foundation
import UIKit

class NetworkManager {
    static let shared = NetworkManager()
    private init() {}

    private var token: String? {
        get { UserDefaults.standard.string(forKey: "jwt_token") }
        set { UserDefaults.standard.setValue(newValue, forKey: "jwt_token") }
    }

    func saveToken(_ t: String) { token = t }
    func authHeaders() -> [String: String] {
        guard let t = token else { return [:] }
        return ["Authorization": "Bearer \(t)", "Content-Type": "application/json"]
    }

    func presign(filename: String) async throws -> (URL, URL) {
        var components = URLComponents(string: "\(NetworkConfig.BASE_URL)/presign")!
        components.queryItems = [URLQueryItem(name: "filename", value: filename)]
        var req = URLRequest(url: components.url!)
        req.httpMethod = "GET"
        for (k,v) in authHeaders() { req.setValue(v, forHTTPHeaderField: k) }
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let parsed = try JSONSerialization.jsonObject(with: data) as? [String: String]
        guard let upload = parsed?["uploadUrl"], let publicUrl = parsed?["publicUrl"],
              let up = URL(string: upload), let pu = URL(string: publicUrl) else {
            throw URLError(.badServerResponse)
        }
        return (up, pu)
    }

    func uploadImage(to uploadUrl: URL, imageData: Data) async throws {
        var req = URLRequest(url: uploadUrl)
        req.httpMethod = "PUT"
        req.httpBody = imageData
        let (_, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.cannotWriteToFile)
        }
    }

    func processReceipt(householdId: String, lines: [String], imageUrl: String?) async throws -> [LineItem] {
        let url = URL(string: "\(NetworkConfig.BASE_URL)/process-receipt")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        for (k,v) in authHeaders() { req.setValue(v, forHTTPHeaderField: k) }
        let body: [String: Any] = ["householdId": householdId, "lines": lines, "imageUrl": imageUrl ?? NSNull()]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse, http.statusCode == 200 else {
            let str = String(data: data, encoding: .utf8) ?? ""
            throw NSError(domain: "Network", code: 1, userInfo: [NSLocalizedDescriptionKey: str])
        }
        let parsed = try JSONDecoder().decode([String: [LineItem]].self, from: data)
        if let items = parsed["items"] {
            return items
        } else {
            return try JSONDecoder().decode([LineItem].self, from: data)
        }
    }
}
