
import Foundation

struct MyNFTViewModel {
    let id: String
    let name: String
    let author: String
    let image: URL
    let rating: Int
    let price: Double
}

protocol MyNFTView: AnyObject {
    func displayNFTs(_ models: [MyNFTViewModel])
    func showEmptyState()
    func showError(_ message: String)
    func setLoading(_ isLoading: Bool)
}

protocol MyNFTPresenter: AnyObject {
    func viewDidLoad()
    func sortByRating()
}

final class MyNFTPresenterImpl: MyNFTPresenter {

    private weak var view: MyNFTView?
    private let profileService: ProfileService

    private var nftModels: [MyNFTViewModel] = []

    init(view: MyNFTView, profileService: ProfileService) {
        self.view = view
        self.profileService = profileService
    }

    func viewDidLoad() {
        view?.setLoading(true)

        profileService.loadProfile { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .success(let profile):
                let ids = profile.nfts
                    .flatMap { $0.split(separator: ",") }
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }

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

        var models: [MyNFTViewModel] = []
        var loadingError: Error?

        for id in ids {
            group.enter()

            profileService.loadNFT(id: id) { result in
                lock.lock()

                switch result {
                case .success(let nft):
                    if let image = nft.images.first {
                        models.append(
                            MyNFTViewModel(
                                id: nft.id,
                                name: nft.name,
                                author: nft.author,
                                image: image,
                                rating: nft.rating,
                                price: nft.price
                            )
                        )
                    } else if loadingError == nil {
                        loadingError = MyNFTPresenterError.emptyImages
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

            self.nftModels = models.sorted {
                $0.rating > $1.rating
            }

            if self.nftModels.isEmpty {
                self.view?.showEmptyState()
            } else {
                self.view?.displayNFTs(self.nftModels)
            }
        }
    }

    func sortByRating() {
        nftModels.sort {
            $0.rating > $1.rating
        }

        view?.displayNFTs(nftModels)
    }
}

private enum MyNFTPresenterError: LocalizedError {
    case emptyImages

    var errorDescription: String? {
        switch self {
        case .emptyImages:
            return "У одной из NFT отсутствует изображение."
        }
    }
}

