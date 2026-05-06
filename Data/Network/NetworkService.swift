import Foundation

final class NetworkService {

    let session: URLSession

    init(session: URLSession) {
        self.session = session
    }

    func fetch<T: Decodable>(_ url: URL) async throws -> T {
        let (data, _) = try await session.data(from: url)
        printJSON(data)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    func printJSON(_ data: Data) {
        do {
            let jsonObject = try JSONSerialization.jsonObject(with: data, options: [])
            let prettyData = try JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted])
            
            if let prettyString = String(data: prettyData, encoding: .utf8) {
                print(prettyString)
            }
        } catch {
            print("Invalid JSON:", error)
        }
    }
}
