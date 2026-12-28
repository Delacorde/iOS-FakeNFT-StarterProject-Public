import Foundation
import UIKit

final class CatalogViewController: UIViewController, LoadingView, ErrorView{
    private let presenter: CatalogPresenterProtocol
    
    private let collectionsTableView: UITableView = {
        let table = UITableView()
        table.translatesAutoresizingMaskIntoConstraints = false
        table.register(CatalogTableViewCell.self, forCellReuseIdentifier: CatalogTableViewCell.identifier)
        table.separatorStyle = .none
        table.rowHeight = UITableView.automaticDimension
        return table
    }()
    
    let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    init(presenter: CatalogPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLoader()
        presenter.loadCollections()
    }
    
    private func setupUI(){
        view.backgroundColor = .whiteDay
        
        collectionsTableView.dataSource = self
        collectionsTableView.delegate = self
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(named: "sort icon"),
            style: .plain,
            target: self,
            action: #selector(didTapSortButton))
        navigationItem.rightBarButtonItem?.tintColor = .blackDay
        navigationItem.rightBarButtonItem?.isEnabled = false
        
        view.addSubview(collectionsTableView)
        
        NSLayoutConstraint.activate([
            collectionsTableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            collectionsTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionsTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionsTableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    func setupLoader(){
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    @objc func didTapSortButton(){
        let alert = UIAlertController(
            title: "Сортировка",
            message: nil,
            preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "По названию", style: .default) { [weak self] _ in
            self?.presenter.sortCollections(by: .name)
        })
        alert.addAction(UIAlertAction(title: "По количеству NFT", style: .default) { [weak self] _ in
            self?.presenter.sortCollections(by: .nftCount)
        })
        alert.addAction(UIAlertAction(title: "Закрыть", style: .cancel))
        present(alert, animated: true)
    }
}

extension CatalogViewController: LoadingStateView{
    func render(state: LoadingState) {
        switch state{
        case .loading:
            showLoading()
        case .success:
            hideLoading()
            navigationItem.rightBarButtonItem?.isEnabled = true
            self.collectionsTableView.reloadData()
        case .error(let message):
            hideLoading()
            showError(ErrorModel(message: message, actionText: "Повторить") { [weak self] in
                self?.presenter.loadCollections()
            })
        }
    }
}

extension CatalogViewController: UITableViewDataSource, UITableViewDelegate{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return presenter.collectionsCount
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CatalogTableViewCell.identifier, for: indexPath) as? CatalogTableViewCell else { return UITableViewCell() }
        let model = presenter.collectionModel(at: indexPath)
        cell.configure(model)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        179
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let model = presenter.collectionModel(at: indexPath)
        let controller = CollectionViewController()
        controller.configure(with: model)
        navigationController?.pushViewController(controller, animated: true)
    }
}
