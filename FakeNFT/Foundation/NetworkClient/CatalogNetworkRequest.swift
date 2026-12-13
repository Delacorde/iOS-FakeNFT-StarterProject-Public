import Foundation

protocol CatalogNetworkRequest {
    var endpoint: URL? { get }
    var httpMethod: HttpMethod { get }
    var dto: CatalogDto? { get }
}

protocol CatalogDto {
    func asDictionary() -> [String: Any]
}
