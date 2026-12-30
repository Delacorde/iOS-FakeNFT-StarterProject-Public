import Foundation

struct ProfileViewModel {
    let name: String
    let avatar: String
    let description: String
    let website: String
    let nftCount: Int
    let favoriteCount: Int
}

protocol ProfileView: AnyObject {
    func displayProfile(_ model: ProfileViewModel)
    func setLoading(_ isLoading: Bool)
    func showError(_ message: String)
}

protocol ProfilePresenter: AnyObject {
    func viewDidLoad()
    func updateProfile(
        _ dto: UpdateProfileDto,
        completion: @escaping (Result<ProfileViewModel, Error>) -> Void
    )
}

final class ProfilePresenterImpl: ProfilePresenter {

    private weak var view: ProfileView?
    private let profileService: ProfileService

    init(profileService: ProfileService) {
        self.profileService = profileService
    }

    func attachView(_ view: ProfileView) {
        self.view = view
    }

    func viewDidLoad() {
        view?.setLoading(true)

        profileService.loadProfile { [weak self] result in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.view?.setLoading(false)

                switch result {
                case .success(let profile):
                    let viewModel = self.makeViewModel(from: profile)
                    self.view?.displayProfile(viewModel)

                case .failure(let error):
                    self.view?.showError(error.localizedDescription)
                }
            }
        }
    }

    func updateProfile(
        _ dto: UpdateProfileDto,
        completion: @escaping (Result<ProfileViewModel, Error>) -> Void
    ) {
        view?.setLoading(true)

        profileService.updateProfile(dto) { [weak self] result in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.view?.setLoading(false)

                switch result {
                case .success(let profile):
                    let viewModel = self.makeViewModel(from: profile)
                    self.view?.displayProfile(viewModel)
                    completion(.success(viewModel))

                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }

    private func makeViewModel(from profile: Profile) -> ProfileViewModel {
        ProfileViewModel(
            name: profile.name,
            avatar: profile.avatar,
            description: profile.description,
            website: profile.website,
            nftCount: profile.nfts.count,
            favoriteCount: profile.likes.count
        )
    }
}
