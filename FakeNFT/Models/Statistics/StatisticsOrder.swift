//
//  StatisticsOrder.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 15.12.2026.
//

import Foundation

struct StatisticsOrder: Decodable {
    let id: String
    let nfts: [String]
}
