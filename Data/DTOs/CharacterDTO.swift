import Foundation

struct CharacterResponseDTO: Decodable {
    let info: CharacterResponseInfoDTO
    let results: [CharacterDTO]
}

struct CharacterResponseInfoDTO: Decodable {
    let next: String?
}

struct CharacterDTO: Decodable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let image: String
    let origin: CharacterLocationDTO
    let location: CharacterLocationDTO
    let episode: [String]
}

struct CharacterLocationDTO: Decodable {
    let name: String
    let url: String
}

struct EpisodeDTO: Decodable {
    let id: Int
    let name: String
    let airDate: String

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case airDate = "air_date"
    }
}
