import Foundation

struct CollectionByIdGetRequest: NetworkRequest{
    let collectionId: String
    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/collections/\(collectionId)")
    }
    var dto: Dto?
}

