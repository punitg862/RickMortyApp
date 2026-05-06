import SwiftUI

struct CharacterListView: View {

    @StateObject private var vm: CharacterListViewModel
    private let makeDetailViewModel: (Character) -> CharacterDetailViewModel

    init(
        vm: CharacterListViewModel,
        makeDetailViewModel: @escaping (Character) -> CharacterDetailViewModel
    ) {
        _vm = StateObject(wrappedValue: vm)
        self.makeDetailViewModel = makeDetailViewModel
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.characters) { character in
                    NavigationLink {
                        CharacterDetailView(vm: makeDetailViewModel(character))
                    } label: {
                        CharacterRowView(character: character)
                    }
                    .onAppear {
                        Task {
                            await vm.loadNextPageIfNeeded(currentCharacter: character)
                        }
                    }
                }

                if vm.isLoading, !vm.characters.isEmpty {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .listRowSeparator(.hidden)
                }
            }
            .overlay {
                if vm.characters.isEmpty {
                    if vm.isLoading {
                        ProgressView("Loading characters...")
                    } else if let errorMessage = vm.errorMessage {
                        ContentUnavailableView(
                            "No Characters Found",
                            systemImage: "magnifyingglass",
                            description: Text(errorMessage)
                        )
                    }
                }
            }
            .task {
                await vm.loadInitialPageIfNeeded()
            }
            .navigationTitle("Characters")
            .searchable(
                text: Binding(
                    get: { vm.searchText },
                    set: { vm.updateSearchText($0) }
                ),
                prompt: "Search by name"
            )
        }
    }
}

private struct CharacterRowView: View {
    let character: Character

    var body: some View {
        HStack(spacing: 16) {
            AsyncImage(url: character.image) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.gray.opacity(0.15))
                    ProgressView()
                }
            }
            .frame(width: 76, height: 76)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 8) {
                Text(character.name)
                    .font(.headline)

                Text(character.species)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                StatusBadge(status: character.status)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 4)
    }
}

private struct StatusBadge: View {
    let status: String

    var body: some View {
        Text(status)
            .font(.caption.weight(.semibold))
            .foregroundStyle(statusColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(statusColor.opacity(0.14))
            .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch status.lowercased() {
        case "alive":
            return .green
        case "dead":
            return .red
        default:
            return .gray
        }
    }
}

struct CharacterDetailView: View {

    @StateObject private var vm: CharacterDetailViewModel

    init(vm: CharacterDetailViewModel) {
        _vm = StateObject(wrappedValue: vm)
    }

    var body: some View {
        List {
            Section {
                HStack(alignment: .top, spacing: 16) {
                    AsyncImage(url: vm.character.image) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.gray.opacity(0.15))
                            ProgressView()
                        }
                    }
                    .frame(width: 120, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 10) {
                        Text(vm.character.name)
                            .font(.title2.bold())

                        DetailBadge(status: vm.character.status)

                        Text(vm.character.species)
                            .foregroundStyle(.secondary)

                        if !vm.character.type.isEmpty {
                            Text(vm.character.type)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.vertical, 8)
            }

            Section("Details") {
                DetailRow(title: "Status", value: vm.character.status)
                DetailRow(title: "Species", value: vm.character.species)
                DetailRow(title: "Gender", value: vm.character.gender)
                DetailRow(title: "Origin", value: vm.character.origin.name)
                DetailRow(title: "Location", value: vm.character.location.name)
            }

            Section("Episodes") {
                if vm.isLoading {
                    ProgressView("Loading episodes...")
                } else if vm.episodes.isEmpty, let errorMessage = vm.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(vm.episodes) { episode in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(episode.name)
                                .font(.headline)
                            Text(episode.airDate)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .navigationTitle(vm.character.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await vm.loadIfNeeded()
        }
    }
}

private struct DetailRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value.isEmpty ? "Unknown" : value)
                .multilineTextAlignment(.trailing)
        }
    }
}

private struct DetailBadge: View {
    let status: String

    var body: some View {
        Text(status)
            .font(.caption.weight(.semibold))
            .foregroundStyle(statusColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(statusColor.opacity(0.14))
            .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch status.lowercased() {
        case "alive":
            return .green
        case "dead":
            return .red
        default:
            return .gray
        }
    }
}
