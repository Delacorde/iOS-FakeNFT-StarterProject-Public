//
//  UsersRequest.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 14.12.2026.
//

import Foundation

struct UsersRequest: NetworkRequest {
    let page: Int
    let size: Int
    let sortBy: String?

    init(page: Int = 0, size: Int = 25, sortBy: String? = nil) {
        self.page = page
        self.size = size
        self.sortBy = sortBy
    }

    var endpoint: URL? {
        guard var components = URLComponents(string: "\(RequestConstants.baseURL)/api/v1/users") else {
            return nil
        }

        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "size", value: "\(size)")
        ]

        if let sortBy, !sortBy.isEmpty {
            queryItems.append(URLQueryItem(name: "sortBy", value: sortBy))
        }

        components.queryItems = queryItems
        return components.url
    }

    var httpMethod: HttpMethod { .get }
    var dto: Dto? { nil }
}
