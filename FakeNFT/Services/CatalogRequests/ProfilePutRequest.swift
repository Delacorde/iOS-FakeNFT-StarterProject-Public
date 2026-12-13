import Foundation

struct ProfilePutRequest: CatalogNetworkRequest {
    var endpoint: URL? {
       URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")
    }
    var httpMethod: HttpMethod = .put
    var dto: CatalogDto?
}

struct ProfileDtoObject: CatalogDto {
    let likes: [String]
    
    func asDictionary() -> [String : Any] {
        [
            "likes": likes
        ]
    }
}

struct ProfilePutResponse: Decodable {
    let name: String
    let devices: [String]
}

