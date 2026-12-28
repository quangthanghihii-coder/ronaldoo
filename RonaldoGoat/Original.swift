import SwiftUI

struct PlayerResponse: Decodable {
    struct Entry: Decodable {
        struct Player: Decodable { let name: String; let age: Int?; let nationality: String?; let photo: String? }
        struct Stats: Decodable {
            struct Team: Decodable { let name: String }
            struct League: Decodable { let name: String; let season: Int }
            struct Games: Decodable { let appearences: Int?; let minutes: Int?; let rating: String? }
            struct Goals: Decodable { let total: Int?; let assists: Int? }
            let team: Team; let league: League; let games: Games; let goals: Goals
        }
        let player: Player; let statistics: [Stats]
    }
    let response: [Entry]
    let errors: APIErrors?
}
struct APIErrors: Decodable {
    let message: String?
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let dictionary = try? container.decode([String: String].self) { message = dictionary.values.sorted().joined(separator: " • ") }
        else if let list = try? container.decode([String].self) { message = list.joined(separator: " • ") }
        else { message = nil }
    }
}
@MainActor final class FootballStore: ObservableObject {
    @AppStorage("footballAPIKey") var key = ""
    @Published var player: PlayerResponse.Entry?
    @Published var error: String?
    @Published var updated: Date?
    @Published var loading = false
    @Published var loadedSeason: Int?
    @Published var season = Calendar.current.component(.year, from: Date())
    func refresh() async {
        guard !loading else { return }
        guard !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { error = "Hãy nhập API key trong Cài đặt để tải dữ liệu."; return }
        loading = true; let requestedSeason = season; defer { loading = false }
        do {
            var components = URLComponents(string: "https://v3.football.api-sports.io/players")!
            components.queryItems = [URLQueryItem(name: "id", value: "874"), URLQueryItem(name: "season", value: String(requestedSeason))]
            var request = URLRequest(url: components.url!)
            request.setValue(key.trimmingCharacters(in: .whitespacesAndNewlines), forHTTPHeaderField: "x-apisports-key")
            request.timeoutInterval = 20
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw URLError(.badServerResponse) }
            let decoded = try JSONDecoder().decode(PlayerResponse.self, from: data)
            if let message = decoded.errors?.message, !message.isEmpty { error = message; return }
            guard let entry = decoded.response.first else { error = "Không có dữ liệu cho mùa \(requestedSeason). Hãy thử mùa khác hoặc kiểm tra gói API."; return }
            player = entry; loadedSeason = requestedSeason; updated = Date(); error = nil
        } catch { self.error = "Không tải được dữ liệu: \(error.localizedDescription)" }
    }
}
