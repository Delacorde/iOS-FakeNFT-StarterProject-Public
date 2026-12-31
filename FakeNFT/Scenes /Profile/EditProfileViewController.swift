
import UIKit
import Kingfisher

final class EditProfileViewController: UIViewController {
    
    // MARK: - Properties
    
    private let presenter: ProfilePresenter
    private let profileModel: ProfileViewModel
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private var selectedImage: UIImage?
    private var isSaving = false
    private var shouldDeleteAvatar = false
    
    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 35
        imageView.backgroundColor = .systemGray5
        return imageView
    }()
    
    private let cameraButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(
            UIImage(systemName: "camera.fill"),
            for: .normal
        )
        button.tintColor = .label
        button.backgroundColor = UIColor(named: "TextColor")
        button.layer.cornerRadius = 14
        return button
    }()
    
    private let nameTextField: UITextField = {
        let field = UITextField()
        field.backgroundColor = UIColor(named: "TextColor")
        field.layer.cornerRadius = 12
        field.font = .systemFont(ofSize: 16)
        
        field.leftView = UIView(
            frame: CGRect(x: 0, y: 0, width: 15, height: 0)
        )
        field.leftViewMode = .always
        field.autocorrectionType = .no
        
        return field
    }()
    
    private let descriptionTextView: UITextView = {
        let textView = UITextView()
        textView.backgroundColor = UIColor(named: "TextColor")
        textView.layer.cornerRadius = 12
        textView.font = .systemFont(ofSize: 16)
        
        textView.textContainerInset = UIEdgeInsets(
            top: 12,
            left: 10,
            bottom: 12,
            right: 10
        )
        
        return textView
    }()
    
    private let websiteTextField: UITextField = {
        let field = UITextField()
        field.backgroundColor = UIColor(named: "TextColor")
        field.layer.cornerRadius = 12
        field.font = .systemFont(ofSize: 16)
        
        field.leftView = UIView(
            frame: CGRect(x: 0, y: 0, width: 15, height: 0)
        )
        field.leftViewMode = .always
        
        field.keyboardType = .URL
        field.autocorrectionType = .no
        
        return field
    }()
    
    // MARK: - Init
    
    init(
        presenter: ProfilePresenter,
        profileModel: ProfileViewModel
    ) {
        self.presenter = presenter
        self.profileModel = profileModel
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
        fillFields()
    }
    
    // MARK: - Navigation
    
    private func setupNavigationBar() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        
        navigationItem.leftBarButtonItem?.tintColor = .label
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Сохранить",
            style: .done,
            target: self,
            action: #selector(saveButtonTapped)
        )
    }
    
    // MARK: - Scroll View
    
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
    
    // MARK: - Content
    
    private func setupContent() {

        // MARK: - Avatar Container

        let avatarContainer = UIView()
        avatarContainer.translatesAutoresizingMaskIntoConstraints = false

        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        cameraButton.translatesAutoresizingMaskIntoConstraints = false

        avatarContainer.addSubview(avatarImageView)
        avatarContainer.addSubview(cameraButton)

        NSLayoutConstraint.activate([

            avatarContainer.heightAnchor.constraint(
                equalToConstant: 80
            ),

            avatarImageView.centerXAnchor.constraint(
                equalTo: avatarContainer.centerXAnchor
            ),

            avatarImageView.centerYAnchor.constraint(
                equalTo: avatarContainer.centerYAnchor
            ),

            avatarImageView.widthAnchor.constraint(
                equalToConstant: 70
            ),

            avatarImageView.heightAnchor.constraint(
                equalToConstant: 70
            ),

            cameraButton.trailingAnchor.constraint(
                equalTo: avatarImageView.trailingAnchor,
                constant: 4
            ),

            cameraButton.bottomAnchor.constraint(
                equalTo: avatarImageView.bottomAnchor,
                constant: 4
            ),

            cameraButton.widthAnchor.constraint(
                equalToConstant: 28
            ),

            cameraButton.heightAnchor.constraint(
                equalToConstant: 28
            )
        ])

        cameraButton.addTarget(
            self,
            action: #selector(changeAvatar),
            for: .touchUpInside
        )

        // MARK: - Field Stacks

        let nameStack = makeFieldStack(
            title: "Имя",
            field: nameTextField
        )

        let descriptionStack = makeFieldStack(
            title: "Описание",
            field: descriptionTextView
        )

        let websiteStack = makeFieldStack(
            title: "Сайт",
            field: websiteTextField
        )

        descriptionTextView.heightAnchor.constraint(
            equalToConstant: 126
        ).isActive = true

        // MARK: - Main Stack

        let mainStack = UIStackView(
            arrangedSubviews: [
                avatarContainer,
                nameStack,
                descriptionStack,
                websiteStack
            ]
        )
        descriptionTextView.heightAnchor.constraint(equalToConstant: 132).isActive = true
        nameTextField.heightAnchor.constraint(
            equalToConstant: 44
        ).isActive = true

        websiteTextField.heightAnchor.constraint(
            equalToConstant: 44
        ).isActive = true

        mainStack.axis = .vertical
        mainStack.alignment = .fill
        mainStack.spacing = 24
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(mainStack)

        NSLayoutConstraint.activate([

            mainStack.topAnchor.constraint(
                equalTo: contentView.topAnchor,
                constant: 24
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
                constant: -24
            )
        ])
    }
    
    private func makeFieldStack(
        title: String,
        field: UIView
    ) -> UIStackView {
        
        let label = UILabel()
        label.text = title
        label.font = .systemFont(
            ofSize: 22,
            weight: .bold
        )
        label.textColor = .label
        
        let stack = UIStackView(
            arrangedSubviews: [label, field]
        )
        
        stack.axis = .vertical
        stack.spacing = 8
        
        return stack
    }
    
    // MARK: - Activity Indicator
    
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
    private func setSaving(_ saving: Bool) {
        isSaving = saving
        
        navigationItem.rightBarButtonItem?.isEnabled = !saving
        navigationItem.leftBarButtonItem?.isEnabled = !saving
        
        nameTextField.isEnabled = !saving
        websiteTextField.isEnabled = !saving
        descriptionTextView.isEditable = !saving
        cameraButton.isEnabled = !saving
        
        if saving {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }
    
    // MARK: - Fill Fields
    
    private func fillFields() {
        nameTextField.text = profileModel.name
        descriptionTextView.text = profileModel.description
        websiteTextField.text = profileModel.website
        
        if let localImage = AvatarStorage.load() {
            avatarImageView.image = localImage
        } else if AvatarStorage.isDeleted {
            avatarImageView.image = UIImage(
                systemName: "person.crop.circle"
            )
        } else if let url = URL(string: profileModel.avatar) {
            avatarImageView.kf.setImage(
                with: url,
                placeholder: UIImage(systemName: "person.crop.circle")
            )
        }
        nameTextField.placeholder = "Введите имя"
        websiteTextField.placeholder = "Необязательно"
    }
    
    // MARK: - Actions
    
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func saveButtonTapped() {
        saveProfile()
    }
    
    // MARK: - Avatar Actions
    
    @objc private func changeAvatar() {
        let alert = UIAlertController(
            title: "Фото профиля",
            message: nil,
            preferredStyle: .actionSheet
        )
        
        let changeAction = UIAlertAction(
            title: "Изменить фото",
            style: .default
        ) { [weak self] _ in
            self?.openPhotoLibrary()
        }
        
        let deleteAction = UIAlertAction(
            title: "Удалить фото",
            style: .destructive
        ) { [weak self] _ in
            self?.deleteAvatar()
        }
        
        let cancelAction = UIAlertAction(
            title: "Отмена",
            style: .cancel
        )
        
        alert.addAction(changeAction)
        alert.addAction(deleteAction)
        alert.addAction(cancelAction)
        
        present(alert, animated: true)
    }
    
    private func openPhotoLibrary() {
        guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else {
            showError("Галерея недоступна")
            return
        }
        
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        picker.allowsEditing = true
        
        present(picker, animated: true)
    }
    
    private func deleteAvatar() {
        selectedImage = nil
        shouldDeleteAvatar = true
        
        avatarImageView.kf.cancelDownloadTask()
        
        avatarImageView.image = UIImage(
            systemName: "person.crop.circle"
        )
    }
    
    // MARK: - Save Profile
    
    private func saveProfile() {
        
        guard !isSaving else {
            return
        }
        
        let name = nameTextField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let description = descriptionTextView.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let website = websiteTextField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        guard !name.isEmpty else {
            showError("Введите имя")
            return
        }
        
        
        let descriptionValue = description
        
        
        let websiteValue: String
        
        if website.isEmpty {
            websiteValue = ""
        } else {
            guard let url = makeWebsiteURL(website) else {
                showError("Введите корректную ссылку на сайт")
                return
            }
            
            websiteValue = url.absoluteString
        }
        
        let dto = UpdateProfileDto(
            likes: nil,
            name: name,
            description: description,
            avatar: nil,
            website: websiteValue
        )
        setSaving(true)
        presenter.updateProfile(dto) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
                
            case .success:
                do {
                    if let image = self.selectedImage {
                        try AvatarStorage.save(image)
                    } else if self.shouldDeleteAvatar {
                        AvatarStorage.delete()
                    }
                    
                    self.setSaving(false)
                    
                    self.navigationController?.popViewController(
                        animated: true
                    )
                    
                } catch {
                    self.setSaving(false)
                    
                    self.showError(
                        "Не удалось сохранить фотографию: \(error.localizedDescription)"
                    )
                }
                
            case .failure(let error):
                self.setSaving(false)
                
                self.showError(error.localizedDescription)
            }
        }
    }
    
    private func makeWebsiteURL(_ website: String) -> URL? {
        let address: String
        
        if website.hasPrefix("https://") ||
            website.hasPrefix("http://") {
            address = website
        } else {
            address = "https://\(website)"
        }
        
        guard
            let url = URL(string: address),
            let scheme = url.scheme?.lowercased(),
            ["http", "https"].contains(scheme),
            url.host != nil
        else {
            return nil
        }
        
        return url
    }
    
    // MARK: - Error
    
    private func showError(_ message: String) {
        let alert = UIAlertController(
            title: "Ошибка",
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(
            UIAlertAction(title: "OK", style: .default)
        )
        
        present(alert, animated: true)
    }
}

// MARK: - Image Picker

extension EditProfileViewController:
    UIImagePickerControllerDelegate,
    UINavigationControllerDelegate {
    
    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
    ) {
        let image = (
            info[.editedImage] as? UIImage
        ) ?? (
            info[.originalImage] as? UIImage
        )
        
        if let image = image {
            selectedImage = image
            shouldDeleteAvatar = false
            avatarImageView.image = image
        }
        
        picker.dismiss(animated: true)
    }
}
