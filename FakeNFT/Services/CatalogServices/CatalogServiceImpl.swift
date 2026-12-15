import Foundation

typealias CollectionsCompletion = (Result<[NFTCollection], Error>) -> Void
typealias CollectionCompletion = (Result<NFTCollection, Error>) -> Void
typealias ProfileCompletion = (Result<Profile, Error>) -> Void
typealias OrderCompletion = (Result<Order, Error>) -> Void

final class CatalogServiceImpl: CatalogService{
    private let networkClient: NetworkClient
    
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
    
    // TODO: Дублирование кода оптимизировать на будущее
    func addLike(id: String, completion: @escaping ProfileCompletion) {
        let likesRequest = ProfileGetRequest()
        networkClient.send(request: likesRequest, type: Profile.self) { result in
            switch result{
            case .success(let profile):
                var profileLikes = profile.likes
                
                if !profileLikes.contains(id){
                    profileLikes.append(id)
                }
                
                let request = ProfilePutRequest(catalogDto: ProfileDtoObject(likes: profileLikes))
                self.networkClient.send(request: request, type: Profile.self) { result in
                    completion(result)
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func removeLike(id: String, completion: @escaping ProfileCompletion) {
        let likesRequest = ProfileGetRequest()
        networkClient.send(request: likesRequest, type: Profile.self) { result in
            switch result{
            case .success(let profile):
                var profileLikes = profile.likes
                
                profileLikes.removeAll { $0 == id }
                
                let request = ProfilePutRequest(catalogDto: ProfileDtoObject(likes: profileLikes))
                self.networkClient.send(request: request, type: Profile.self) { result in
                    completion(result)
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func addToCart(id: String, completion: @escaping OrderCompletion) {
        let nftsRequest = OrderGetRequest()
        networkClient.send(request: nftsRequest, type: Order.self) { result in
            switch result{
            case .success(let order):
                var orderNfts = order.nfts
                
                if !orderNfts.contains(id){
                    orderNfts.append(id)
                }

                let request = OrdersPutRequest(catalogDto: OrdersDtoObject(nfts: orderNfts))
                self.networkClient.send(request: request, type: Order.self) { result in
                    completion(result)
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func removeFromCart(id: String, completion: @escaping OrderCompletion) {
        let nftsRequest = OrderGetRequest()
        networkClient.send(request: nftsRequest, type: Order.self) { result in
            switch result{
            case .success(let order):
                var orderNfts = order.nfts

                orderNfts.removeAll { $0 == id }

                let request = OrdersPutRequest(catalogDto: OrdersDtoObject(nfts: orderNfts))
                self.networkClient.send(request: request, type: Order.self) { result in
                    completion(result)
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
