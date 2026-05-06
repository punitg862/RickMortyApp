import Combine
import Foundation

@MainActor
final class CharacterListViewModel: ObservableObject {

    @Published private(set) var characters: [Character] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var searchText = ""

    private let useCase: FetchCharactersUseCase
    private var nextPageURL: String?
    private var hasNextPage = true
    private var hasLoadedInitialPage = false
    private var searchTask: Task<Void, Never>?

    init(useCase: FetchCharactersUseCase) {
        self.useCase = useCase
    }

    deinit {
        searchTask?.cancel()
    }

    func loadInitialPageIfNeeded() async {
        guard !hasLoadedInitialPage else { return }
        hasLoadedInitialPage = true
        await loadNextPage()
    }

    func loadNextPageIfNeeded(currentCharacter: Character) async {
        guard currentCharacter.id == characters.last?.id else { return }
        await loadNextPage()
    }

    func updateSearchText(_ text: String) {
        searchText = text
        searchTask?.cancel()

        searchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await self?.reloadForSearch()
        }
    }

    private func reloadForSearch() async {
        nextPageURL = nil
        hasNextPage = true
        characters = []
        errorMessage = nil
        await loadNextPage()
    }

    private func loadNextPage() async {
        guard !isLoading, hasNextPage else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await useCase.execute(nextPageURL: nextPageURL, name: searchText)
            characters.append(contentsOf: result.characters)
            nextPageURL = result.nextPageURL
            hasNextPage = !result.characters.isEmpty && result.nextPageURL != nil
        } catch {
            if characters.isEmpty {
                characters = []
            }

            hasNextPage = false
            errorMessage = error.localizedDescription
        }
    }
}

@MainActor
final class CharacterDetailViewModel: ObservableObject {

    let character: Character

    @Published private(set) var episodes: [Episode] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let useCase: FetchEpisodesUseCase
    private var hasLoaded = false

    init(character: Character, useCase: FetchEpisodesUseCase) {
        self.character = character
        self.useCase = useCase
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        isLoading = true
        defer { isLoading = false }

        do {
            episodes = try await useCase.execute(urls: character.episode)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
