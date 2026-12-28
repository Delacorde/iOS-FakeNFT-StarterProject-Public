//
//  StatisticsUser.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 13.12.2026.
//

import Foundation
struct StatisticsUser: Decodable {
    let id: String
    let name: String
    let avatar: URL?
    let description: String
    let website: URL?
    let nfts: [String]
    let rating: Int
}
