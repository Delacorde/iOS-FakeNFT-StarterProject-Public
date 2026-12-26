import Foundation

protocol CatalogPresenterProtocol{
    var collectionsCount: Int { get }
    func loadCollections()
    func sortCollections(by type: CollectionsSortType)
    func collectionModel(at indexPath: IndexPath) -> CatalogTableViewModel
}

enum CollectionsSortType: String {
    case name
    case nftCount
}

final class CatalogPresenter: CatalogPresenterProtocol{
    private let service: CatalogService
    private var collections: [NFTCollection] = []
    private let sortingStorage: SortingStorage
    private var sortType: CollectionsSortType = .nftCount
    
    var collectionsCount: Int {
        collections.count
    }
    
    weak var stateView: LoadingStateView?
    
    init(service: CatalogService, sortingStorage: SortingStorage = SortingStorage()) {
        self.service = service
        self.sortType = sortingStorage.sortType
        self.sortingStorage = sortingStorage
    }
    
    func loadCollections(){
        stateView?.render(state: .loading)
        service.loadCollections{ [weak self] result in
            switch result{
            case .success(let collections):
                self?.collections = collections
                print(collections)
                self?.applySort()
                self?.stateView?.render(state: .success)
            case .failure(let error):
                self?.stateView?.render(state: .error(error.userMessage))
            }
        }
    }
    
    func sortCollections(by type: CollectionsSortType){
        sortType = type
        sortingStorage.sortType = type
        applySort()
        stateView?.render(state: .success)
    }
    
    func collectionModel(at indexPath: IndexPath) -> CatalogTableViewModel{
        let collection = collections[indexPath.row]
        return CatalogTableViewModel(title: collection.name, cover: collection.cover, nftsCount: collection.nfts.count)
    }
    
    private func applySort(){
        switch sortType {
        case .name:
            collections.sort {
                $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
        case .nftCount:
            collections.sort {
                $0.nfts.count > $1.nfts.count
            }
        }
        
    }
}

