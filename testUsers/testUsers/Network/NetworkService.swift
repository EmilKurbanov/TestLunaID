import Foundation

enum NetworkError: Error, LocalizedError {
    case badURL
    case invalidData
    case emptyResults
    case apiError(String)
    
    var errorDescription: String? {
        switch self {
        case .badURL:
            return "Некорректный URL"
        case .invalidData:
            return "Ошибка получения данных"
        case .emptyResults:
            return "Список пользователей пуст"
        case .apiError(let msg):
            return msg
        }
    }
}

final class NetworkService {
    static let shared = NetworkService()
    private init() {}
    
    /// Загружает пользователей
    func fetchUsers(count: Int) async throws -> [User] {
        guard let url = URL(string: "http://randomuser.me/api/?results=\(count)") else {
            throw NetworkError.badURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // Проверка HTTP статуса
        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw NetworkError.apiError("Сервер вернул статус \(http.statusCode)")
        }
        
        guard let jsonObject = try? JSONSerialization.jsonObject(with: data),
              let jsonDict = jsonObject as? [String: Any] else {
            throw NetworkError.invalidData
        }
        
        // Если сервер вернул ошибку прямо в JSON
        if let errorMsg = jsonDict["error"] as? String {
            throw NetworkError.apiError(errorMsg)
        }
        
        guard let results = jsonDict["results"] as? [[String: Any]] else {
            throw NetworkError.invalidData
        }
        
        if results.isEmpty {
            throw NetworkError.emptyResults
        }
        
        var users = [User]()
        for item in results {
            guard
                let login = item["login"] as? [String: Any],
                let uuid = login["uuid"] as? String,
                let name = item["name"] as? [String: Any],
                let first = name["first"] as? String,
                let last = name["last"] as? String,
                let email = item["email"] as? String,
                let phone = item["phone"] as? String,
                let gender = item["gender"] as? String,
                let location = item["location"] as? [String: Any],
                let street = location["street"] as? [String: Any],
                let streetName = street["name"] as? String,
                let streetNumber = street["number"] as? Int,
                let city = location["city"] as? String,
                let picture = item["picture"] as? [String: Any],
                let photoURLString = picture["large"] as? String
            else { continue }
            
            let address = "\(streetName) \(streetNumber), \(city)"
            let user = User(
                uuid: uuid,
                fullName: "\(first) \(last)",
                email: email,
                phone: phone,
                gender: gender,
                address: address,
                photoURL: URL(string: photoURLString)
            )
            users.append(user)
        }
        
        // Убираем дубликаты
        return Array(Set(users))
    }
}
