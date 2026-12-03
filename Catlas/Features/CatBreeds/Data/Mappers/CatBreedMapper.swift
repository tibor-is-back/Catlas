import Foundation

nonisolated enum CatBreedMapper {
    private enum PaginationHeader {
        static let count = "pagination-count"
        static let page = "pagination-page"
        static let limit = "pagination-limit"
    }

    private static let temperamentSeparator: Character = ","

    static func map(_ response: APIResponse<[CatBreedDTO]>) throws -> Page<CatBreed> {
        guard let count = intHeader(PaginationHeader.count, in: response),
              let page = intHeader(PaginationHeader.page, in: response),
              let limit = intHeader(PaginationHeader.limit, in: response),
              limit > 0 else {
            throw NetworkError.invalidResponse
        }

        let totalPages = (count + limit - 1) / limit

        return Page(items: response.body.map(map),
                    page: page,
                    totalPages: totalPages,
                    hasNextPage: page + 1 < totalPages)
    }

    private static func map(_ dto: CatBreedDTO) -> CatBreed {
        CatBreed(id: dto.id,
                 name: dto.name,
                 breedGroup: dto.breedGroup,
                 origin: dto.origin,
                 countryCode: dto.countryCode,
                 lifeSpan: dto.lifeSpan,
                 weight: dto.weight?.metric,
                 description: dto.description,
                 temperaments: temperaments(from: dto.temperament),
                 imageURL: dto.image?.url.flatMap(URL.init(string:)))
    }

    private static func temperaments(from temperament: String?) -> [String] {
        guard let temperament else {
            return []
        }

        return temperament
            .split(separator: temperamentSeparator)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    private static func intHeader(_ name: String,
                                  in response: APIResponse<[CatBreedDTO]>) -> Int? {
        response.header(name).flatMap(Int.init)
    }
}
