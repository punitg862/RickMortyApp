import Foundation

struct Character: Identifiable, Codable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let image: URL
    
    let origin: Location
    let location: Location
    let episode: [URL]   // episode URLs
}

struct CharacterPage: Codable {
    let characters: [Character]
    let nextPageURL: String?

    var hasNextPage: Bool {
        nextPageURL != nil
    }
}

struct Episode: Identifiable, Codable {
    let id: Int
    let name: String
    let airDate: String
}

struct Location: Codable {
    let name: String
    let url: String
}
