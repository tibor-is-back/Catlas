import Foundation

struct CatBreedViewData: Identifiable, Equatable {
    let id: String
    let name: String
    let breedGroup: String?
    let origin: String?
    let flag: String?
    let lifeSpan: String?
    let weight: String?
    let description: String?
    let temperaments: [String]
    let imageURL: URL?
}
