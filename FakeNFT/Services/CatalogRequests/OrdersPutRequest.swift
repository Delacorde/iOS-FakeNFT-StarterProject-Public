import Foundation

struct OrdersPutRequest: NetworkRequest {
    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/orders/1")
    }
    let httpMethod: HttpMethod = .put
    var dto: Dto?
    var catalogDto: CatalogDto?
}

struct OrdersDtoObject: CatalogDto {
    let nfts: [String]
    
    func asDictionary() -> [String : Any] {
        [
            "nfts": nfts
        ]
    }
}
