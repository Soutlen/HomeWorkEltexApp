//
//  HTTPClient.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/4/26.
//

import Foundation

protocol ApiRequestProtocol: AnyObject {
    func fetch<E: Endpoint, Response: Decodable>(
        _ endpoint: E,
        as responseType: Response.Type,
        completion: @escaping (Result<Response, NetworkError>) -> Void
    )
}

final class ApiRequest: ApiRequestProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(
        session: URLSession = .shared,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.session = session
        self.decoder = decoder
    }
    
    func fetch<E: Endpoint, Response: Decodable>(
        _ endpoint: E,
        as responseType: Response.Type,
        completion: @escaping (Result<Response, NetworkError>) -> Void
    ) {
        guard let request = endpoint.makeRequest() else {
            completion(.failure(.invalidURL))
            return
        }
        
        session.dataTask(with: request) { [decoder] data, response, error in
            if let urlError = error as? URLError {
                if urlError.code == .notConnectedToInternet {
                    completion(.failure(.noInternet))
                } else {
                    completion(.failure(.unknown))
                }
                return
            }
            
            if let http = response as? HTTPURLResponse {
                switch http.statusCode {
                case 200...299:
                    break
                case 403:
                    completion(.failure(.forbidden))
                    return
                case 429:
                    completion(.failure(.rateLimited))
                    return
                case let code where (400...499).contains(code):
                    completion(.failure(.clientError(code)))
                    return
                case 500...599:
                    completion(.failure(.serverError))
                    return
                default:
                    completion(.failure(.unknown))
                    return
                }
            }
            
            guard let data else {
                completion(.failure(.noData))
                return
            }
            
            do {
                let decoded = try decoder.decode(Response.self, from: data)
                completion(.success(decoded))
            } catch {
                completion(.failure(.decodingFailed))
            }
        }.resume()
    }
}
