import Foundation

nonisolated struct CatBreed: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let breedGroup: String?
    let origin: String?
    let countryCode: String?
    let lifeSpan: String?
    let weight: String?
    let description: String?
    let temperaments: [String]
    let imageURL: URL?
}
