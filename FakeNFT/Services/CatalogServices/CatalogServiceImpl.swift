import Foundation

typealias CollectionsCompletion = (Result<[NFTCollection], Error>) -> Void
typealias CollectionCompletion = (Result<NFTCollection, Error>) -> Void
typealias ProfileCompletion = (Result<Profile, Error>) -> Void
typealias OrderCompletion = (Result<Order, Error>) -> Void

final class CatalogServiceImpl: CatalogService{
    private let networkClient: NetworkClient
    
    private let likesQueue = DispatchQueue(label: "CatalogService.likes")
    private let cartQueue = DispatchQueue(label: "CatalogService.cart")
    
    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }
    
    func loadCollections(completion: @escaping CollectionsCompletion){
        let request = CollectionGetRequest()
        networkClient.send(request: request, type: [NFTCollection].self) { result in
            completion(result)
        }
    }
    
    func loadCollection(id: String, completion: @escaping CollectionCompletion) {
        let request = CollectionByIdGetRequest(collectionId: id)
        networkClient.send(request: request, type: NFTCollection.self) { result in
            completion(result)
        }
    }
    
    func loadProfile(completion: @escaping ProfileCompletion) {
        let request = ProfileGetRequest()
        networkClient.send(request: request, type: Profile.self) { result in
            completion(result)
        }
    }
    
    func loadOrder(completion: @escaping OrderCompletion) {
        let request = OrderGetRequest()
        networkClient.send(request: request, type: Order.self) { result in
            completion(result)
        }
    }
    
    func addLike(id: String, completion: @escaping ProfileCompletion) {
        updateLikes({  likes in
            likes.contains(id) ? likes : likes + [id]
        }, completion: completion)
    }
    
    func removeLike(id: String, completion: @escaping ProfileCompletion) {
        updateLikes({ likes in
            likes.filter { $0 != id }
        }, completion: completion)
    }
    
    func addToCart(id: String, completion: @escaping OrderCompletion) {
        updateCart({ nfts in
            nfts.contains(id) ? nfts : nfts + [id]
        }, completion: completion)
    }
    
    func removeFromCart(id: String, completion: @escaping OrderCompletion) {
        updateCart({ nfts in
            nfts.filter { $0 != id }
        }, completion: completion)
    }
    
    private func updateLikes(
        _ change: @escaping ([String]) -> [String],
        completion: @escaping ProfileCompletion
    ) {
        likesQueue.async { [networkClient] in
            let semaphore = DispatchSemaphore(value: 0)
            
            networkClient.send(request: ProfileGetRequest(), type: Profile.self) { result in
                switch result {
                case .success(let profile):
                    let newLikes = change(profile.likes)
                    let request = ProfilePutRequest(catalogDto: ProfileDtoObject(likes: newLikes))
                    networkClient.send(request: request, type: Profile.self){ putResult in
                        completion(putResult)
                        semaphore.signal()
                    }
                case .failure(let error):
                    completion(.failure(error))
                    semaphore.signal()
                }
            }
            semaphore.wait()
        }
    }
    
    private func updateCart(
        _ change: @escaping ([String]) -> [String],
        completion: @escaping OrderCompletion
    ) {
        cartQueue.async { [networkClient] in
            let semaphore = DispatchSemaphore(value: 0)
            
            networkClient.send(request: OrderGetRequest(), type: Order.self) {result in
                switch result {
                case .success(let order):
                    let newNfts = change(order.nfts)
                    let request = OrdersPutRequest(catalogDto: OrdersDtoObject(nfts: newNfts))
                    networkClient.send(request: request, type: Order.self){ putResult in
                        completion(putResult)
                        semaphore.signal()
                    }
                case .failure(let error):
                    completion(.failure(error))
                    semaphore.signal()
                }
            }
            semaphore.wait()
        }
    }
}
