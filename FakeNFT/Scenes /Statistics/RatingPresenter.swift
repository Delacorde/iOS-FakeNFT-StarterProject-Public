//
//  RatingPresenter.swift
//  FakeNFT
//
//  Created by Anton Rachkov on 19.12.2026.
//

import Foundation

protocol RatingView: AnyObject, ErrorView, LoadingView {
    func displayUsers(_ users: [StatisticsUser])
}

enum RatingSort: String {
    case name
    case rating
}

final class RatingPresenter {

    weak var view: RatingView?
    private let service: StatisticsService
    private var users: [StatisticsUser] = []
    private var sort = RatingSort(rawValue: UserDefaults.standard.string(forKey: "ratingSort") ?? "") ?? .rating
    init(service: StatisticsService) {
        self.service = service
    }

    func viewDidLoad() {
        loadUsers()
    }

    func changeSort(_ newSort: RatingSort) {
        sort = newSort
        UserDefaults.standard.set(newSort.rawValue, forKey: "ratingSort")
        showUsers()
    }

    private func loadUsers() {
        view?.showLoading()
        service.loadUsers(page: 0, size: 100) { [weak self] result in
            self?.view?.hideLoading()
            switch result {
            case .success(let users):
                self?.users = users
                self?.showUsers()
            case .failure:
                self?.showError()
            }
        }
    }

    private func showUsers() {
        let sortedUsers: [StatisticsUser]
        switch sort {
        case .name:
            sortedUsers = users.sorted { $0.name < $1.name }
        case .rating:
            sortedUsers = users.sorted { $0.rating < $1.rating }
        }
        view?.displayUsers(sortedUsers)
    }

    private func showError() {
        let model = ErrorModel(
            message: NSLocalizedString("Error.network", comment: ""),
            actionText: NSLocalizedString("Error.repeat", comment: "")
        ) { [weak self] in
            self?.loadUsers()
        }
        view?.showError(model)
    }
}
