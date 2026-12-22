import Foundation

struct FavoriteNFTViewModel {
    let id: String
    let name: String
    let image: URL
    let rating: Int
    let price: Double
}

protocol FavoriteNFTView: AnyObject {
    func displayNFTs(_ models: [FavoriteNFTViewModel])
    func showEmptyState()
    func showError(_ message: String)
    func setLoading(_ isLoading: Bool)
}

protocol FavoriteNFTPresenter: AnyObject {
    func viewDidLoad()
    func removeFromFavorites(id: String)
}
final class FavoriteNFTPresenterImpl: FavoriteNFTPresenter{
    
    private weak var view: FavoriteNFTView?
    private let profileService: ProfileService
    
    private var favoriteIDs: [String] = []
    private var nftModels: [FavoriteNFTViewModel] = []
    
    init(view: FavoriteNFTView, profileService: ProfileService) {
        self.view = view
        self.profileService = profileService
    }
    
    func viewDidLoad() {
        view?.setLoading(true)
        
        profileService.loadProfile { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let profile):
                let ids = profile.likes
                    .flatMap { $0.split(separator: ",") }
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                
                self.favoriteIDs = ids
                
                guard !ids.isEmpty else {
                    self.nftModels = []
                    self.view?.setLoading(false)
                    self.view?.showEmptyState()
                    return
                }
                
                self.loadNFTs(ids: ids)
                
            case .failure(let error):
                self.view?.setLoading(false)
                self.view?.showError(error.localizedDescription)
            }
        }
    }
    
    private func loadNFTs(ids: [String]) {
        let group = DispatchGroup()
        let lock = NSLock()
        
        var models: [FavoriteNFTViewModel] = []
        var loadingError: Error?
        
        for id in ids {
            group.enter()
            
            profileService.loadNFT(id: id) { result in
                lock.lock()
                
                switch result {
                case .success(let nft):
                    if let image = nft.images.first {
                        models.append(
                            FavoriteNFTViewModel(
                                id: nft.id,
                                name: nft.name,
                                image: image,
                                rating: nft.rating,
                                price: nft.price
                            )
                        )
                    } else if loadingError == nil {
                        loadingError = FavoriteNFTPresenterError.emptyImages
                    }
                    
                case .failure(let error):
                    if loadingError == nil {
                        loadingError = error
                    }
                }
                
                lock.unlock()
                group.leave()
            }
        }
        
        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            
            self.view?.setLoading(false)
            
            if let error = loadingError {
                self.view?.showError(error.localizedDescription)
                return
            }
            
            self.nftModels = models
            
            if models.isEmpty {
                self.view?.showEmptyState()
            } else {
                self.view?.displayNFTs(models)
            }
        }
    }
    
    func removeFromFavorites(id: String) {
        guard favoriteIDs.contains(id) else { return }
        
        let updatedIDs = favoriteIDs.filter { $0 != id }
        
        let dto = UpdateProfileDto(
            likes: updatedIDs,
            name: nil,
            description: nil,
            avatar: nil,
            website: nil
        )
        
        view?.setLoading(true)
        
        profileService.updateProfile(dto) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.view?.setLoading(false)
                
                switch result {
                case .success(let profile):
                    self.favoriteIDs = updatedIDs
                    self.nftModels.removeAll { $0.id == id }
                    
                    if self.nftModels.isEmpty {
                        self.view?.showEmptyState()
                    } else {
                        self.view?.displayNFTs(self.nftModels)
                    }
                    
                case .failure(let error):
                    self.view?.showError(error.localizedDescription)
                }
            }
        }
    }
}

private enum FavoriteNFTPresenterError: LocalizedError {
    case emptyImages
    
    var errorDescription: String? {
        switch self {
        case .emptyImages:
            return "У одной из NFT отсутствует изображение."
        }
    }
}

