import Foundation

enum HttpMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

protocol NetworkRequest {
    var endpoint: URL? { get }
    var httpMethod: HttpMethod { get }
    var dto: Dto? { get }
    var catalogDto: CatalogDto? { get }
}

protocol Dto {
    func asDictionary() -> [String: Any]
}

protocol CatalogDto {
    func asDictionary() -> [String: Any]
}

// default values
extension NetworkRequest {
    var httpMethod: HttpMethod { .get }
    var dto: Encodable? { nil }
    var catalogDto: CatalogDto? { nil } 
}
