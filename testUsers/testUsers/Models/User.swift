import Foundation

struct User: Hashable {
    let uuid: String
    let fullName: String
    let email: String
    let phone: String
    let gender: String
    let address: String
    let photoURL: URL?
}
