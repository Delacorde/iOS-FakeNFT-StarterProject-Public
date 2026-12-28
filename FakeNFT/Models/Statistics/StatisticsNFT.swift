//
//  StatisticsNFT.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 13.12.2026.
//

import Foundation

struct StatisticsNFT: Decodable {
    let id: String
    let name: String
    let images: [URL]
    let price: Double
    let rating: Int
}
