import UIKit

protocol UsersDisplayLogic: AnyObject {
    func displayUsers(_ users: [User])
    func displayError(_ message: String)
}

final class UsersViewController: UIViewController {

    private var users: [User] = []
    private var filteredUsers: [User] = []

    private let tableView = UITableView()
    private let searchBar = UISearchBar()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Users"
        view.backgroundColor = .systemBackground

        setupSearchBar()
        setupTableView()
        loadUsers()
    }

    private func setupSearchBar() {
        searchBar.placeholder = "Search by name or email"
        searchBar.delegate = self
        searchBar.sizeToFit()
    }

    private func setupTableView() {
        tableView.frame = view.bounds
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.tableHeaderView = searchBar 
        view.addSubview(tableView)
    }

    private func loadUsers() {
        Task {
            do {
                let fetchedUsers = try await NetworkService.shared.fetchUsers(count: 50)
                self.users = fetchedUsers
                self.filteredUsers = fetchedUsers
                self.tableView.reloadData()
            } catch let error as NetworkError {
                showRetryAlert(message: error.errorDescription ?? "Ошибка сети")
            } catch {
                showRetryAlert(message: error.localizedDescription)
            }
        }
    }

    private func showRetryAlert(message: String) {
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "ОК", style: .default, handler: { _ in
            self.loadUsers()
        }))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension UsersViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredUsers.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let user = filteredUsers[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)

        var config = cell.defaultContentConfiguration()
        config.text = user.fullName
        config.secondaryText = user.email
        cell.contentConfiguration = config

        if let url = user.photoURL {
            ImageLoader.shared.load(url: url) { image in
                DispatchQueue.main.async {
                    config.image = image
                    cell.contentConfiguration = config
                }
            }
        }

        return cell
    }
}

// MARK: - UITableViewDelegate
extension UsersViewController: UITableViewDelegate {}

// MARK: - UISearchBarDelegate
extension UsersViewController: UISearchBarDelegate {

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        guard !searchText.isEmpty else {
            filteredUsers = users
            tableView.reloadData()
            return
        }

        filteredUsers = users.filter {
            $0.fullName.lowercased().contains(searchText.lowercased()) ||
            $0.email.lowercased().contains(searchText.lowercased())
        }
        tableView.reloadData()
    }
}

