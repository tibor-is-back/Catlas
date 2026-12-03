import SwiftUI

@main
struct CatlasApp: App {
    private let dependencies = AppDependencies(isUITesting: AppEnvironment.isUITesting)

    var body: some Scene {
        WindowGroup {
            CatBreedsView(viewModel: dependencies.makeCatBreedsViewModel(),
                          imageLoader: dependencies.imageLoader)
        }
    }
}
