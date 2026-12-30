import UIKit

final class TabBarController: UITabBarController {

    var servicesAssembly: ServicesAssembly!

    override func viewDidLoad() {
        super.viewDidLoad()

        // MARK: Catalog

        let catalogController = TestCatalogViewController(
            servicesAssembly: servicesAssembly
        )

        catalogController.tabBarItem = UITabBarItem(
            title: NSLocalizedString("Tab.catalog", comment: ""),
            image: UIImage(systemName: "square.stack.3d.up.fill"),
            tag: 0
        )

        // MARK: Profile

        let profilePresenter = ProfilePresenterImpl(
            profileService: servicesAssembly.profileService
        )

        let profileController = ProfileViewController(
            presenter: profilePresenter
        )

        profilePresenter.attachView(profileController)

        let profileNavigationController = UINavigationController(
            rootViewController: profileController
        )

        profileNavigationController.tabBarItem = UITabBarItem(
            title: "Профиль",
            image: UIImage(systemName: "person.crop.circle"),
            tag: 1
        )


        viewControllers = [
            catalogController,
            profileNavigationController
        ]

        view.backgroundColor = .systemBackground
    }
}
