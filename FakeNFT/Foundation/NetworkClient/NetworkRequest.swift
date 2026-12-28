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
}

protocol Dto {
    func asDictionary() -> [String: String]
    func asQueryItems() -> [URLQueryItem]
}

extension Dto {
    func asQueryItems() -> [URLQueryItem] {
        asDictionary().map { URLQueryItem(name: $0.key, value: $0.value) }
    }
}

// default values
extension NetworkRequest {
    var httpMethod: HttpMethod { .get }
    var dto: Encodable? { nil }
}
