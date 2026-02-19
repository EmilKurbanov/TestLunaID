//
//  UserInteractor.swift
//  testUsers
//
//  Created by emil kurbanov on 10.02.2026.
//

//import Foundation
//
//final class UsersInteractor {
//    func loadUsers() -> [User] {
//        NetworkService.shared.fetchUsers(count: 50)
//    }
//}
//
import Foundation

protocol UsersBusinessLogic {
    func loadUsers()
}

protocol UsersDataStore {
    var users: [User] { get set }
}

final class UsersInteractor: UsersBusinessLogic, UsersDataStore {
    var presenter: UsersPresentationLogic?
    var users: [User] = []

    func loadUsers() {
        Task {
            do {
                let fetchedUsers = try await NetworkService.shared.fetchUsers(count: 50)
                self.users = fetchedUsers
                presenter?.presentUsers(fetchedUsers)
            } catch {
                presenter?.presentError(error)
            }
        }
    }
}

