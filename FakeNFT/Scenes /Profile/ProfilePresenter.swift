
import Foundation

struct ProfileViewModel {
    let name: String
    let avatar: String
    let description: String
    let website: String
}

protocol ProfileView: AnyObject {
    func displayProfile(_ model: ProfileViewModel)
    func setLoading(_ isLoading: Bool)
    func showError(_ message: String)
}

protocol ProfilePresenter: AnyObject {
    func viewDidLoad()
    func updateProfile(_ dto: UpdateProfileDto)
}

final class ProfilePresenterImpl: ProfilePresenter {

    private weak var view: ProfileView?
    private let profileService: ProfileService

    init(
        view: ProfileView,
        profileService: ProfileService
    ) {
        self.view = view
        self.profileService = profileService
    }

    func viewDidLoad() {
        view?.setLoading(true)

        profileService.loadProfile { [weak self] result in
            guard let self = self else { return }

            self.view?.setLoading(false)

            switch result {
            case .success(let profile):
                let viewModel = ProfileViewModel(
                    name: profile.name,
                    avatar: profile.avatar,
                    description: profile.description,
                    website: profile.website
                )
                self.view?.displayProfile(viewModel)

            case .failure(let error):
                self.view?.showError(error.localizedDescription)
            }
        }
    }
    func updateProfile(_ dto: UpdateProfileDto) {
        view?.setLoading(true)

        profileService.updateProfile(dto) { [weak self] result in
            guard let self = self else { return }

            self.view?.setLoading(false)

            switch result {
            case .success(let profile):
                let viewModel = ProfileViewModel(
                    name: profile.name,
                    avatar: profile.avatar,
                    description: profile.description,
                    website: profile.website
                )

                self.view?.displayProfile(viewModel)

            case .failure(let error):
                self.view?.showError(error.localizedDescription)
            }
        }
    }
}
