import Foundation

final class FetchCharactersUseCase {

    private let repo: CharacterRepository

    init(repo: CharacterRepository) {
        self.repo = repo
    }

    func execute(nextPageURL: String?, name: String?) async throws -> CharacterPage {
        try await repo.fetchCharacters(nextPageURL: nextPageURL, name: name)
    }
}

final class FetchEpisodesUseCase {

    private let repo: CharacterRepository

    init(repo: CharacterRepository) {
        self.repo = repo
    }

    func execute(urls: [URL]) async throws -> [Episode] {
        try await repo.fetchEpisodes(for: urls)
    }
}
