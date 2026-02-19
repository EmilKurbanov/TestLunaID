//
//  UsersPresenter.swift
//  testUsers
//
//  Created by emil kurbanov on 10.02.2026.
//
import Foundation

protocol UsersPresentationLogic {
    func presentUsers(_ users: [User])
    func presentError(_ error: Error)
}

final class UsersPresenter: UsersPresentationLogic {
    weak var viewController: UsersDisplayLogic?

    func presentUsers(_ users: [User]) {
        viewController?.displayUsers(users)
    }

    func presentError(_ error: Error) {
        viewController?.displayError(error.localizedDescription)
    }
}


