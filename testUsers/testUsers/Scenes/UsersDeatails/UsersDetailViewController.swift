import UIKit

final class UserDetailsViewController: UIViewController {
    private let user: User

    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil)
        title = "Details"
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        let imageView = UIImageView()
        let nameLabel = UILabel()
        let genderLabel = UILabel()
        let emailLabel = UILabel()
        let addressLabel = UILabel()

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true

        if let url = user.photoURL {
            ImageLoader.shared.load(url: url) { image in
                imageView.image = image
            }
        }

        nameLabel.text = "Name: \(user.fullName)"
        genderLabel.text = "Gender: \(user.gender)"
        emailLabel.text = "Email: \(user.email)"
        addressLabel.text = "Address: \(user.address)"

        let stack = UIStackView(arrangedSubviews: [imageView, nameLabel, genderLabel, emailLabel, addressLabel])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            imageView.heightAnchor.constraint(equalToConstant: 200)
        ])
    }
}
