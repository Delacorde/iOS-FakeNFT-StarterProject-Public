import Foundation

struct OrdersPutRequest: CatalogNetworkRequest {
    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/orders/1")
    }
    var httpMethod: HttpMethod = .put
    var dto: CatalogDto?
}

struct OrdersDtoObject: CatalogDto {
    let nfts: [String]
    
    func asDictionary() -> [String : Any] {
        [
            "nfts": nfts
        ]
    }
}

struct OrdersPutResponse: Decodable {
    let name: String
    let devices: [String]
}

