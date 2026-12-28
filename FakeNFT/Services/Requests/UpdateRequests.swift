//
//  UpdateRequests.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 17.12.2026.
//

import Foundation

struct IdsDto: Dto {
    let key: String
    let ids: [String]

    func asDictionary() -> [String: String] { [:] }

    func asQueryItems() -> [URLQueryItem] {
        let values = ids.isEmpty ? ["null"] : ids
        return values.map { URLQueryItem(name: key, value: $0) }
    }
}

struct UpdateLikesRequest: NetworkRequest {
    let likes: [String]
    var endpoint: URL? { URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1") }
    var httpMethod: HttpMethod { .put }
    var dto: Dto? { IdsDto(key: "likes", ids: likes) }
}

struct UpdateOrderRequest: NetworkRequest {
    let nfts: [String]
    var endpoint: URL? { URL(string: "\(RequestConstants.baseURL)/api/v1/orders/1") }
    var httpMethod: HttpMethod { .put }
    var dto: Dto? { IdsDto(key: "nfts", ids: nfts) }
}
