import Foundation

struct ProfilePutRequest: NetworkRequest {
    var endpoint: URL? {
       URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")
    }
    let httpMethod: HttpMethod = .put
    var dto: Dto?
    var catalogDto: CatalogDto?
}

struct ProfileDtoObject: CatalogDto {
    let likes: [String]
    
    func asDictionary() -> [String : Any] {
        [
            "likes": likes
        ]
    }
}
