//
//  Repo.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/17/26.
//

import Foundation

enum APIError: Error{
    case badResponse
}

enum Config {
    static let apiBaseUrl = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as! String
}

struct APIClient {
    func getUser(username: String, password: String) async throws -> User {
        let url = URL(string: "\(Config.apiBaseUrl)/user/get")!
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw APIError.badResponse
        }
        return try JSONDecoder().decode(User.self, from: data)
    }
    
    func createUser(username: String, password: String) async throws -> User {
        let url = URL(string: "\(Config.apiBaseUrl)/user/create")!
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw APIError.badResponse
        }
        
        return try JSONDecoder().decode(User.self, from: data)
    }
    
    func updateUser(user: User) async throws -> User {
        var url = URLRequest(url: URL(string: "\(Config.apiBaseUrl)/user/create")!)
        url.httpMethod = "POST"
        url.setValue("Authorization", forHTTPHeaderField: "Bearer \(user.access_token)")
        
        url.httpBody = try JSONEncoder().encode(user)
        let (data, response) = try await URLSession.shared.data(for: url)
        
        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw APIError.badResponse
        }
        
        return try JSONDecoder().decode(User.self, from: data)
    }
}
