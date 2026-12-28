//
//  StatisticsService.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 14.12.2026.
//

import Foundation

typealias StatisticsNFTsCompletion = (Result<[StatisticsNFT], Error>) -> Void

protocol StatisticsService {
    func loadNfts(ids: [String], completion: @escaping StatisticsNFTsCompletion)
    func loadProfile(completion: @escaping (Result<StatisticsProfile, Error>) -> Void)
    func loadOrder(completion: @escaping (Result<StatisticsOrder, Error>) -> Void)
    func updateLikes(_ likes: [String], completion: @escaping (Result<StatisticsProfile, Error>) -> Void)
    func updateOrder(_ nfts: [String], completion: @escaping (Result<StatisticsOrder, Error>) -> Void)
    func loadUsers(page: Int, size: Int, completion: @escaping (Result<[StatisticsUser], Error>) -> Void)
    func loadUser(id: String, completion: @escaping (Result<StatisticsUser, Error>) -> Void)
}

final class StatisticsServiceImpl: StatisticsService {

    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func loadNfts(ids: [String], completion: @escaping StatisticsNFTsCompletion) {
        guard !ids.isEmpty else {
            completion(.success([]))
            return
        }

        let group = DispatchGroup()
        var nfts: [StatisticsNFT] = []
        var requestError: Error?

        for id in ids {
            group.enter()
            let request = NFTRequest(id: id)

            networkClient.send(request: request, type: StatisticsNFT.self) { result in
                switch result {
                case .success(let nft):
                    nfts.append(nft)
                case .failure(let error):
                    requestError = error
                }
                group.leave()
            }
        }

        group.notify(queue: .main) {
            if let error = requestError {
                completion(.failure(error))
            } else {
                completion(.success(ids.compactMap { id in nfts.first { $0.id == id } }))
            }
        }
    }

    func loadProfile(completion: @escaping (Result<StatisticsProfile, Error>) -> Void) {
        networkClient.send(request: ProfileRequest(), type: StatisticsProfile.self, onResponse: completion)
    }

    func loadOrder(completion: @escaping (Result<StatisticsOrder, Error>) -> Void) {
        networkClient.send(request: OrderRequest(), type: StatisticsOrder.self, onResponse: completion)
    }
    func updateLikes(_ likes: [String], completion: @escaping (Result<StatisticsProfile, Error>) -> Void) {
        networkClient.send(request: UpdateLikesRequest(likes: likes), type: StatisticsProfile.self, onResponse: completion)
    }

    func updateOrder(_ nfts: [String], completion: @escaping (Result<StatisticsOrder, Error>) -> Void) {
        networkClient.send(request: UpdateOrderRequest(nfts: nfts), type: StatisticsOrder.self, onResponse: completion)
    }
    func loadUsers(page: Int, size: Int, completion: @escaping (Result<[StatisticsUser], Error>) -> Void) {
        networkClient.send(request: UsersRequest(page: page, size: size), type: [StatisticsUser].self, onResponse: completion)
    }

    func loadUser(id: String, completion: @escaping (Result<StatisticsUser, Error>) -> Void) {
        networkClient.send(request: UserByIdRequest(id: id), type: StatisticsUser.self, onResponse: completion)
    }
}
