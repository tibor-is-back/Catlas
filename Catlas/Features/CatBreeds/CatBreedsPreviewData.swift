import Foundation
import Observation

@Observable
final class PreviewCatBreedsViewModel: CatBreedsViewModel {
    private(set) var state: CatBreedsViewState

    init(state: CatBreedsViewState = CatBreedsViewState()) {
        self.state = state
    }

    func handle(event: CatBreedsViewEvent) async {}
}

enum CatBreedsPreviewData {
    static let imageLoader = DefaultImageLoader(maxPixelSize: DesignSystem.Size.remoteImageMaxPixelSize)

    static let abyssinian = CatBreedViewData(id: "abys",
                                             name: "Abyssinian",
                                             breedGroup: "Short-haired",
                                             origin: "Egypt",
                                             flag: "🇪🇬",
                                             lifeSpan: "14–17 yrs",
                                             weight: "3.6–5.4 kg",
                                             description: "Medium-sized, elegant cat with a distinctive ticked coat pattern "
                                                + "giving a wild appearance.",
                                             temperaments: ["Active",
                                                            "Energetic",
                                                            "Independent",
                                                            "Intelligent"],
                                             imageURL: URL(string: "https://cdn2.thecatapi.com/images/KWdLHmOqc.jpg"))

    static let minimal = CatBreedViewData(id: "aege",
                                          name: "Aegean",
                                          breedGroup: nil,
                                          origin: nil,
                                          flag: nil,
                                          lifeSpan: nil,
                                          weight: nil,
                                          description: nil,
                                          temperaments: [],
                                          imageURL: nil)

    static let breeds = [abyssinian,
                         minimal]
}
