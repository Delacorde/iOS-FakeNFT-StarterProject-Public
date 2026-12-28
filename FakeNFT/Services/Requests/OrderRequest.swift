//
//  OrderRequest.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 15.12.2026.
//

import Foundation

struct OrderRequest: NetworkRequest {
    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/orders/1")
    }
    var dto: Dto? { nil }
}
