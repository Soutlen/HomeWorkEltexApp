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
            AppLog.network.error("Invalid URL. endpointPath=\(endpoint.path)")
            completion(.failure(.invalidURL))
            return
        }
        
        AppLog.network.info("Request started. method=\(endpoint.method.rawValue), url=\(request.url?.absoluteString ?? "nil")")
        
        session.dataTask(with: request) { [decoder] data, response, error in
            if let urlError = error as? URLError {
                AppLog.network.error("URLSession failed. url=\(request.url?.absoluteString ?? "nil")", error: urlError)
                
                if urlError.code == .notConnectedToInternet {
                    completion(.failure(.noInternet))
                } else {
                    completion(.failure(.unknown))
                }
                return
            }
            
            if let http = response as? HTTPURLResponse {
                AppLog.network.info("Response received. statusCode=\(http.statusCode), url=\(request.url?.absoluteString ?? "nil")")

                switch http.statusCode {
                case 200...299:
                    break
                    
                case 403:
                    completion(.failure(.forbidden))
                    AppLog.network.warning("Request forbidden. statusCode=403")
                    return
                    
                case 429:
                    AppLog.network.warning("Request rate limited. statusCode=429")
                    completion(.failure(.rateLimited))
                    return
                    
                case let code where (400...499).contains(code):
                    AppLog.network.warning("Client error. statusCode=\(code)")
                    completion(.failure(.clientError(code)))
                    return
                    
                case 500...599:
                    AppLog.network.error("Server error. statusCode=\(http.statusCode)")
                    completion(.failure(.serverError))
                    return
                    
                default:
                    AppLog.network.error("Unknown HTTP status. statusCode=\(http.statusCode)")
                    completion(.failure(.unknown))
                    return
                }
            }
            
            guard let data else {
                AppLog.network.error("Response has no data. url=\(request.url?.absoluteString ?? "nil")")
                completion(.failure(.noData))
                return
            }
            
            do {
                let decoded = try decoder.decode(Response.self, from: data)
                AppLog.network.info("Response decoded successfully. responseType=\(Response.self)")
                completion(.success(decoded))
            } catch {
                AppLog.network.error("Response decoding failed. responseType=\(Response.self)", error: error)
                completion(.failure(.decodingFailed))
            }
        }.resume()
    }
}
