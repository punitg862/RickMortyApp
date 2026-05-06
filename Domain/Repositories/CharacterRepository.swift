import Foundation

protocol CharacterRepository {
    func fetchCharacters(nextPageURL: String?, name: String?) async throws -> CharacterPage
    func fetchEpisodes(for episodeURLs: [URL]) async throws -> [Episode]
}
