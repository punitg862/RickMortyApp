import SwiftUI

@MainActor
final class AppContainer {

    lazy var network = NetworkService(session: .shared)
    lazy var repository = CharacterRepositoryImpl(network: network)
    lazy var fetchCharactersUseCase = FetchCharactersUseCase(repo: repository)
    lazy var fetchEpisodesUseCase = FetchEpisodesUseCase(repo: repository)

    func makeCharacterListView() -> some View {
        CharacterListView(
            vm: CharacterListViewModel(useCase: fetchCharactersUseCase),
            makeDetailViewModel: { [fetchEpisodesUseCase] character in
                CharacterDetailViewModel(character: character, useCase: fetchEpisodesUseCase)
            }
        )
    }
}
