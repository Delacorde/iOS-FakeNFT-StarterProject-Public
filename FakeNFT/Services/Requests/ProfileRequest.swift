//
//  ProfileRequest.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 15.12.2026.
//

import Foundation

struct ProfileRequest: NetworkRequest {
    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")
    }
    var dto: Dto? { nil }
}
