//
//  UserProfilePresenter.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 19.12.2026.
//

import Foundation

protocol UserProfileView: AnyObject, ErrorView, LoadingView {
    func displayUser(_ user: StatisticsUser)
    func openWebsite(_ url: URL)
    func openCollection(nftIds: [String])
}

final class UserProfilePresenter {

    weak var view: UserProfileView?
    private let service: StatisticsService
    private let userId: String
    private var user: StatisticsUser?

    init(userId: String, service: StatisticsService) {
        self.userId = userId
        self.service = service
    }

    func viewDidLoad() {
        loadUser()
    }

    func websiteTapped() {
        guard let url = user?.website else { return }
        view?.openWebsite(url)
    }

    func collectionTapped() {
        guard let user else { return }
        view?.openCollection(nftIds: user.nfts)
    }

    private func loadUser() {
        view?.showLoading()
        service.loadUser(id: userId) { [weak self] result in
            self?.view?.hideLoading()
            switch result {
            case .success(let user):
                self?.user = user
                self?.view?.displayUser(user)
            case .failure:
                self?.showError()
            }
        }
    }

    private func showError() {
        let model = ErrorModel(
            message: NSLocalizedString("Error.network", comment: ""),
            actionText: NSLocalizedString("Error.repeat", comment: "")
        ) { [weak self] in
            self?.loadUser()
        }
        view?.showError(model)
    }
}
