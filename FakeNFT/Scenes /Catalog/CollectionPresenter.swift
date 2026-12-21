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
    
    weak var stateView: LoadingStateView?
    private var loadError: Error?
    
    init(networkClient: NetworkClient, nftService: NftService, id: String) {
        self.catalogService = CatalogServiceImpl(networkClient: networkClient)
        self.nftService = nftService
        self.id = id
    }
    
    func viewDidLoad(){
        loadError = nil
        stateView?.render(state: .loading)
        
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
        
        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            if let error = self.loadError {
                self.stateView?.render(state: .error(error.userMessage))
            } else {
                self.stateView?.render(state: .success)
            }
        }
    }
    
    func didTapLike(at index: Int){
        guard nfts.indices.contains(index) else { return }
        
        let id = nfts[index].id
        
        let handler: ProfileCompletion = { [weak self] result in
            switch result{
            case .success(let profile):
                self?.likes = profile.likes
            case .failure(let error):
                self?.stateView?.render(state: .error(error.userMessage))
            }
        }
        
        if !likes.contains(id){
            catalogService.addLike(id: id, completion: handler)
        }else{
            catalogService.removeLike(id: id, completion: handler)
        }
    }
    
    func didTapCart(at index: Int){
        guard nfts.indices.contains(index) else { return }
        
        let id = nfts[index].id
        
        let handler: OrderCompletion = { [weak self] result in
            switch result{
            case .success(let order):
                self?.cartIds = order.nfts
            case .failure(let error):
                self?.stateView?.render(state: .error(error.userMessage))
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
                if self?.loadError == nil { self?.loadError = error }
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
                if self?.loadError == nil { self?.loadError = error }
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
                if self?.loadError == nil { self?.loadError = error }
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
                if self?.loadError == nil { self?.loadError = error }
            }
            completion()
        }
    }
}
