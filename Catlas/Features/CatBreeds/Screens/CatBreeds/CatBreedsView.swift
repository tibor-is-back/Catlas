import SwiftUI

struct CatBreedsView: View {
    @State private var viewModel: any CatBreedsViewModel
    private let imageLoader: any ImageLoader

    init(viewModel: any CatBreedsViewModel,
         imageLoader: any ImageLoader) {
        _viewModel = State(initialValue: viewModel)
        self.imageLoader = imageLoader
    }

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .background(DesignSystem.Colors.background)
                .navigationTitle("catBreeds.catBreeds.title")
        }
        .task {
            await viewModel.handle(event: .viewAppeared)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state.content {
        case .loading:
            PawProgressView(size: DesignSystem.Size.xLargeIcon)
                .accessibilityIdentifier("catBreeds.loading")

        case .loaded(let breeds, let pagination):
            List {
                ForEach(breeds) { breed in
                    CatBreedCell(viewData: breed,
                                 imageLoader: imageLoader)
                        .padding(.vertical,
                                 DesignSystem.Spacing.small)
                        .listRowBackground(DesignSystem.Colors.background)
                        .listRowSeparatorTint(DesignSystem.Colors.separator)
                        .alignmentGuide(.listRowSeparatorLeading) { _ in
                            0
                        }
                }

                paginationFooter(pagination,
                                 itemCount: breeds.count)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(DesignSystem.Colors.background)
                    .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .accessibilityIdentifier("catBreeds.list")

        case .empty:
            emptyView()

        case .error:
            errorView()
        }
    }

    private func emptyView() -> some View {
        ContentUnavailableView("catBreeds.catBreeds.emptyTitle",
                               systemImage: "pawprint",
                               description: Text("catBreeds.catBreeds.emptyDescription"))
            .accessibilityIdentifier("catBreeds.empty")
    }

    private func errorView() -> some View {
        ContentUnavailableView {
            Label("catBreeds.catBreeds.errorTitle",
                  systemImage: "exclamationmark.triangle")
        } description: {
            Text("catBreeds.catBreeds.errorDescription")
        } actions: {
            Button("catBreeds.catBreeds.retryButton") {
                Task {
                    await viewModel.handle(event: .retryTapped)
                }
            }
            .accessibilityIdentifier("catBreeds.retryButton")
        }
        .accessibilityIdentifier("catBreeds.error")
    }

    @ViewBuilder
    private func paginationFooter(_ pagination: CatBreedsViewState.Pagination,
                                  itemCount: Int) -> some View {
        switch pagination {
        case .idle, .loading:
            // One view for both states, so the request is not cancelled when idle turns into loading.
            // Keyed on the item count, so it requests again once a page has been appended.
            PawProgressView()
                .task(id: itemCount) {
                    await viewModel.handle(event: .nextPageRequested)
                }
                .accessibilityIdentifier("catBreeds.paginationLoading")

        case .error:
            VStack(spacing: DesignSystem.Spacing.small) {
                Text("catBreeds.catBreeds.paginationError")
                    .font(DesignSystem.Fonts.subheadline)
                    .foregroundStyle(DesignSystem.Colors.secondaryText)

                Button("catBreeds.catBreeds.retryButton") {
                    Task {
                        await viewModel.handle(event: .nextPageRequested)
                    }
                }
                .accessibilityIdentifier("catBreeds.paginationRetryButton")
            }

        case .finished:
            EmptyView()
        }
    }
}

#Preview("Loaded light") {
    CatBreedsView(viewModel: PreviewCatBreedsViewModel(state: CatBreedsViewState(content: .loaded(CatBreedsPreviewData.breeds))),
                  imageLoader: CatBreedsPreviewData.imageLoader)
        .preferredColorScheme(.light)
}

#Preview("Loaded dark") {
    CatBreedsView(viewModel: PreviewCatBreedsViewModel(state: CatBreedsViewState(content: .loaded(CatBreedsPreviewData.breeds))),
                  imageLoader: CatBreedsPreviewData.imageLoader)
        .preferredColorScheme(.dark)
}

#Preview("Loading") {
    CatBreedsView(viewModel: PreviewCatBreedsViewModel(state: CatBreedsViewState(content: .loading)),
                  imageLoader: CatBreedsPreviewData.imageLoader)
}

#Preview("Empty") {
    CatBreedsView(viewModel: PreviewCatBreedsViewModel(state: CatBreedsViewState(content: .empty)),
                  imageLoader: CatBreedsPreviewData.imageLoader)
}

#Preview("Error") {
    CatBreedsView(viewModel: PreviewCatBreedsViewModel(state: CatBreedsViewState(content: .error)),
                  imageLoader: CatBreedsPreviewData.imageLoader)
}

#Preview("Pagination loading") {
    CatBreedsView(viewModel: PreviewCatBreedsViewModel(state: CatBreedsViewState(content: .loaded(CatBreedsPreviewData.breeds,
                                                                                                   pagination: .loading))),
                  imageLoader: CatBreedsPreviewData.imageLoader)
}

#Preview("Pagination error") {
    CatBreedsView(viewModel: PreviewCatBreedsViewModel(state: CatBreedsViewState(content: .loaded(CatBreedsPreviewData.breeds,
                                                                                                   pagination: .error))),
                  imageLoader: CatBreedsPreviewData.imageLoader)
}
