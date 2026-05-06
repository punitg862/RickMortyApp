import Foundation

final class CharacterRepositoryImpl: CharacterRepository {

    private let network: NetworkService

    init(network: NetworkService) {
        self.network = network
    }

    func fetchCharacters(nextPageURL: String?, name: String?) async throws -> CharacterPage {
        let url: URL

        if let nextPageURL, let nextURL = URL(string: nextPageURL) {
            url = nextURL
        } else {
            var components = URLComponents(string: "https://rickandmortyapi.com/api/character")!
            var queryItems: [URLQueryItem] = []
            let trimmedName = name?.trimmingCharacters(in: .whitespacesAndNewlines)

            if let trimmedName, !trimmedName.isEmpty {
                queryItems.append(URLQueryItem(name: "name", value: trimmedName))
            }

            components.queryItems = queryItems.isEmpty ? nil : queryItems

            guard let initialURL = components.url else {
                throw URLError(.badURL)
            }

            url = initialURL
        }

        let response: CharacterResponseDTO = try await network.fetch(url)
        return CharacterPage(
            characters: response.results.map { dto in
                Character(
                    id: dto.id,
                    name: dto.name,
                    status: dto.status,
                    species: dto.species,
                    type: dto.type,
                    gender: dto.gender,
                    image: URL(string: dto.image)!,
                    origin: Location(name: dto.origin.name, url: dto.origin.url),
                    location: Location(name: dto.location.name, url: dto.location.url),
                    episode: dto.episode.compactMap(URL.init(string:))
                )
            },
            nextPageURL: response.info.next
        )
    }

    func fetchEpisodes(for episodeURLs: [URL]) async throws -> [Episode] {
        let ids = episodeURLs.compactMap(\.lastPathComponent).filter { !$0.isEmpty }

        guard !ids.isEmpty else {
            return []
        }

        let url = URL(string: "https://rickandmortyapi.com/api/episode/\(ids.joined(separator: ","))")!

        if ids.count == 1 {
            let episode: EpisodeDTO = try await network.fetch(url)
            return [Episode(id: episode.id, name: episode.name, airDate: episode.airDate)]
        }

        let episodes: [EpisodeDTO] = try await network.fetch(url)
        return episodes.map { Episode(id: $0.id, name: $0.name, airDate: $0.airDate) }
    }
}
