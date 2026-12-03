import Foundation

nonisolated struct CatBreedDTO: Decodable, Sendable {
    let id: String
    let name: String
    let breedGroup: String?
    let origin: String?
    let countryCode: String?
    let lifeSpan: String?
    let weight: WeightDTO?
    let description: String?
    let temperament: String?
    let image: ImageDTO?

    nonisolated struct WeightDTO: Decodable, Sendable {
        let metric: String?
    }

    nonisolated struct ImageDTO: Decodable, Sendable {
        let url: String?
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case breedGroup = "breed_group"
        case origin
        case countryCode = "country_code"
        case lifeSpan = "life_span"
        case weight
        case description
        case temperament
        case image
    }
}
