import Foundation

protocol CollectionPresenterProtocol{
    func viewDidLoad()
    func didTapCart(at index: Int)
    func didTapLike(at index: Int)
}

final class CollectionPresenter: CollectionPresenterProtocol{
    private let catalogService: CatalogService
    private let nftService: NftService
    private let id: String
    
    private var collection: NFTCollection?
    private var nfts: [Nft] = []
    private var likes: [String] = []
    private var cartIds: [String] = []
    
    init(networkClient: NetworkClient, nftService: NftService, id: String) {
        self.catalogService = CatalogServiceImpl(networkClient: networkClient)
        self.nftService = nftService
        self.id = id
    }
    
    func viewDidLoad(){
        let group = DispatchGroup()
        
        group.enter()
        loadCollectionById {
            group.leave()
        }
        group.enter()
        loadProfile() {
            group.leave()
        }
        group.enter()
        loadOrder() {
            group.leave()
        }
        
        group.notify(queue: .main) {
            print("всё загружено")
        }
    }
    
    func didTapLike(at index: Int){
        let id = nfts[index].id
        
        let handler: ProfileCompletion = { [weak self] result in
            switch result{
            case .success(let profile):
                self?.likes = profile.likes
            case .failure(let error):
                print(error)
            }
        }
        
        if !likes.contains(id){
            catalogService.addLike(id: id, completion: handler)
        }else{
            catalogService.removeLike(id: id, completion: handler)
        }
    }
    
    func didTapCart(at index: Int){
        let id = nfts[index].id
        
        let handler: OrderCompletion = { [weak self] result in
            switch result{
            case .success(let order):
                self?.cartIds = order.nfts
            case .failure(let error):
                print(error)
            }
        }
        
        if !cartIds.contains(id){
            catalogService.addToCart(id: id, completion: handler)
        }else{
            catalogService.removeFromCart(id: id, completion: handler)
        }
    }
    
    private func loadCollectionById(completion: @escaping () -> Void){
        catalogService.loadCollection(id: id){ [weak self] result in
            switch result{
            case .success(let collection):
                self?.collection = collection
                self?.loadNfts(ids: collection.nfts, completion: completion)
            case .failure(let error):
                print(error)
                completion()
            }
        }
    }
    
    private func loadNfts(ids: [String], completion: @escaping () -> Void) {
        nftService.loadNfts(ids: ids) { [weak self] result in
            switch result {
            case .success(let nfts):
                self?.nfts = nfts
            case .failure(let error):
                print(error)
            }
            completion()
        }
    }
    
    private func loadProfile(completion: @escaping () -> Void) {
        catalogService.loadProfile { [weak self] result in
            switch result{
            case .success(let profile):
                self?.likes = profile.likes
            case .failure(let error):
                print(error)
            }
            completion()
        }
    }
    
    private func loadOrder(completion: @escaping () -> Void) {
        catalogService.loadOrder { [weak self] result in
            switch result{
            case .success(let order):
                self?.cartIds = order.nfts
            case .failure(let error):
                print(error)
            }
            completion()
        }
    }
}
