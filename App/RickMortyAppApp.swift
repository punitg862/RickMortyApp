import SwiftUI

@main
struct RickMortyAppApp: App {
    var body: some Scene {
        WindowGroup {
            AppContainer().makeCharacterListView()
        }
    }
}
