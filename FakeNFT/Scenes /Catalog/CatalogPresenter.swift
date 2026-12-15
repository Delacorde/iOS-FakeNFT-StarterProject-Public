import Foundation

protocol CatalogPresenterProtocol{
    func loadCollections()
    func sortCollections(by type: CollectionsSortType)
}

enum CollectionsSortType: String {
    case name
    case nftCount
}

final class CatalogPresenter: CatalogPresenterProtocol{
    private let service: CatalogService
    private var collections: [NFTCollection] = []
    private let sortingStorage = SortingStorage()
    private var sortType: CollectionsSortType = .nftCount
    
    init(networkClient: NetworkClient) {
        self.service = CatalogServiceImpl(networkClient: networkClient)
        self.sortType = sortingStorage.sortType
    }
    
    func loadCollections(){
        service.loadCollections{ [weak self] result in
            switch result{
            case .success(let collections):
                self?.collections = collections
                self?.applySort()
            case .failure(let error):
                print(self?.errorMessage(for: error) ?? "")
            }
        }
    }
    
    func sortCollections(by type: CollectionsSortType){
        sortType = type
        sortingStorage.sortType = type
        applySort()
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
    
    private func errorMessage(for error: Error) -> String{
        switch error as? NetworkClientError{
        case .httpStatusCode(let code):
            return "Ошибка сервера (\(code))"
        case .urlRequestError(let error):
            return error.localizedDescription
        case .urlSessionError:
            return "Нет подключения к интернету"
        default:
            return "Не удалось загрузить данные"
        }
    }
}
