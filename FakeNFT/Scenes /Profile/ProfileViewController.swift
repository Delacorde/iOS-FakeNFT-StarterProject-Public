
import UIKit
import Kingfisher

final class ProfileViewController: UIViewController {
    
    // MARK: - Properties
    
    private let presenter: ProfilePresenter
    private var profileModel: ProfileViewModel?
    
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private var websiteHeightConstraint: NSLayoutConstraint?
    private var myNFTTopWithWebsiteConstraint: NSLayoutConstraint?
    private var myNFTTopWithoutWebsiteConstraint: NSLayoutConstraint?
    
    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 35
        imageView.backgroundColor = .systemGray5
        return imageView
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()
    
    private let websiteButton: UIButton = {
        let button = UIButton(type: .system)
        button.titleLabel?.font = .systemFont(ofSize: 15)
        button.contentHorizontalAlignment = .leading
        return button
    }()
    
    private lazy var myNFTButton = createRowButton(
        title: "Мои NFT",
        action: #selector(openMyNFT)
    )
    
    private lazy var favoriteNFTButton = createRowButton(
        title: "Избранные NFT",
        action: #selector(openFavoriteNFT)
    )
    
    // MARK: - Init
    
    init(presenter: ProfilePresenter) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        
        setupNavigationBar()
        setupScrollView()
        setupContent()
        setupActivityIndicator()
        
        presenter.viewDidLoad()
    }
    
    // MARK: - Setup
    
    private func setupNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "square.and.pencil"),
            style: .plain,
            target: self,
            action: #selector(editProfile)
            
        )
        
        navigationItem.rightBarButtonItem?.tintColor = .label
    }
    
    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor
            ),
            scrollView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor
            ),
            scrollView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),
            scrollView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            ),
            
            contentView.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor
            ),
            contentView.leadingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.leadingAnchor
            ),
            contentView.trailingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.trailingAnchor
            ),
            contentView.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor
            ),
            contentView.widthAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.widthAnchor
            )
        ])
    }
    
    private func setupContent() {
        let headerStack = UIStackView(
            arrangedSubviews: [avatarImageView, nameLabel]
        )
        
        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.spacing = 16
        
        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            avatarImageView.widthAnchor.constraint(equalToConstant: 80),
            avatarImageView.heightAnchor.constraint(equalToConstant: 80)
        ])
        
        let profileStack = UIStackView(
            arrangedSubviews: [
                headerStack,
                descriptionLabel,
                websiteButton
            ]
        )
        
        profileStack.axis = .vertical
        profileStack.alignment = .fill
        profileStack.spacing = 24
        
        let rowsStack = UIStackView(
            arrangedSubviews: [
                myNFTButton,
                favoriteNFTButton
            ]
        )
        
        rowsStack.axis = .vertical
        rowsStack.spacing = 24
        
        let mainStack = UIStackView(
            arrangedSubviews: [
                profileStack,
                rowsStack
            ]
        )
        
        mainStack.axis = .vertical
        mainStack.alignment = .fill
        mainStack.spacing = 64
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(
                equalTo: contentView.topAnchor,
                constant: 32
            ),
            mainStack.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: 24
            ),
            mainStack.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -24
            ),
            mainStack.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor,
                constant: -32
            )
        ])
        
        websiteButton.addTarget(
            self,
            action: #selector(openWebsite),
            for: .touchUpInside
        )
    }
    
    private func setupActivityIndicator() {
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            activityIndicator.centerYAnchor.constraint(
                equalTo: view.centerYAnchor
            )
        ])
    }
    
    private func createRowButton(
        title: String,
        action: Selector
    ) -> UIButton {
        
        let button = UIButton(type: .system)
        
        button.setTitle(title, for: .normal)
        button.setTitleColor(.label, for: .normal)
        button.titleLabel?.font = .systemFont(
            ofSize: 20,
            weight: .bold
        )
        
        button.contentHorizontalAlignment = .left
        button.translatesAutoresizingMaskIntoConstraints = false
        
        let chevron = UIImageView(
            image: UIImage(systemName: "chevron.right")
        )
        
        chevron.tintColor = .label
        chevron.translatesAutoresizingMaskIntoConstraints = false
        
        button.addSubview(chevron)
        
        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: 32),

            chevron.trailingAnchor.constraint(
                equalTo: button.trailingAnchor
            ),
            chevron.centerYAnchor.constraint(
                equalTo: button.centerYAnchor
            )
        ])

        if let titleLabel = button.titleLabel {
            titleLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: chevron.leadingAnchor,
                constant: -8
            ).isActive = true
        }
        
        button.addTarget(
            self,
            action: action,
            for: .touchUpInside
        )
        
        return button
    }
    
    // MARK: - Actions
    
    @objc private func editProfile() {
        guard let profileModel = profileModel else {
            return
        }
        
        let controller = EditProfileViewController(
            presenter: presenter,
            profileModel: profileModel
        )
        
        navigationController?.pushViewController(
            controller,
            animated: true
        )
    }
    
    @objc private func openMyNFT() {
        let controller = MyNFTViewController()

        navigationController?.pushViewController(
            controller,
            animated: true
        )
    }

    @objc private func openFavoriteNFT() {
        let controller = FavoriteNFTViewController()

        navigationController?.pushViewController(
            controller,
            animated: true
        )
    }
    
    @objc private func openWebsite() {
        guard
            let website = profileModel?.website
        else {
            return
        }
        
        let trimmedWebsite = website.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        let address: String
        
        if trimmedWebsite.hasPrefix("http://") ||
            trimmedWebsite.hasPrefix("https://") {
            address = trimmedWebsite
        } else {
            address = "https://\(trimmedWebsite)"
        }
        
        guard
            let url = URL(string: address),
            let scheme = url.scheme?.lowercased(),
            ["http", "https"].contains(scheme),
            url.host != nil
        else {
            showAlert(
                title: "Ошибка",
                message: "Некорректная ссылка на сайт."
            )
            return
        }
        
        let controller = WebsiteViewController(url: url)
        
        navigationController?.pushViewController(
            controller,
            animated: true
        )
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(
            UIAlertAction(title: "OK", style: .default)
        )
        
        present(alert, animated: true)
    }
    
    // MARK: - Update UI
    
    private func updateUI(with model: ProfileViewModel) {
        nameLabel.text = model.name
        descriptionLabel.text = model.description
        
        websiteButton.setTitle(
            model.website,
            for: .normal
        )
        let hasWebsite = !model.website
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty

        websiteButton.isHidden = !hasWebsite

        websiteHeightConstraint?.constant = hasWebsite ? 24 : 0

        myNFTTopWithWebsiteConstraint?.isActive = hasWebsite
        myNFTTopWithoutWebsiteConstraint?.isActive = !hasWebsite
        
        myNFTButton.setTitle(
            "Мои NFT  (\(model.nftCount))",
            for: .normal
        )
        
        favoriteNFTButton.setTitle(
            "Избранные NFT  (\(model.favoriteCount))",
            for: .normal
        )
        
        updateAvatar()
    }
    private func updateAvatar() {
        avatarImageView.kf.cancelDownloadTask()
        
        if let localImage = AvatarStorage.load() {
            avatarImageView.image = localImage
        } else if AvatarStorage.isDeleted {
            avatarImageView.image = UIImage(
                systemName: "person.crop.circle"
            )
        } else if let avatar = profileModel?.avatar,
                  let url = URL(string: avatar) {
            avatarImageView.kf.setImage(
                with: url,
                placeholder: UIImage(systemName: "person.crop.circle")
            )
        }
    }
}

// MARK: - ProfileView

extension ProfileViewController: ProfileView {
    
    func displayProfile(_ model: ProfileViewModel) {
        profileModel = model
        updateUI(with: model)
    }
    
    func setLoading(_ isLoading: Bool) {
        if isLoading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }
    
    func showError(_ message: String) {
        showAlert(
            title: "Ошибка",
            message: message
        )
    }
}
