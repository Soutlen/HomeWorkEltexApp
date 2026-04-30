//
//  NetworkManager.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/27/26.
//

import Foundation

protocol NetworkManagerProtocol: AnyObject {
    func request<T: Decodable> (
        _ urlString: String,
        completion: @escaping (Result<T, P2PError>) -> Void
    )
    
    func fetchRates(
        base: String,
        completion: @escaping (Result <[String : Double], P2PError>) -> Void
    )
    
    func simulationExchange(
        amountSend: Double,
        offer: P2POffer,
        wallet: Wallet,
        completion: @escaping (Result <Void, P2PError>) -> Void
    )
    
    func buildOffer(
        pair: P2PPair,
        rates: [String : Double]
    ) -> [P2POffer]
}

final class NetworkManager {
    private let baseURL = "https://open.er-api.com/v6/latest/"
    private let badURL = "https://example.invalid/fail"
    private let session: URLSession
    
    private let sellers: [String] = [
        "BotBtcMaster",
        "BotSuperBitcoin",
        "BotBTCUSD",
        "BotCryptoGenius",
        "BotBTCMaestro",
        "BotRUBETH",
        "BotFiatToEth",
        "BotEthMaster"
    ]
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    private func performFailureRequest(
        completion: @escaping (Result<Void, P2PError>) -> Void
    ) {
        request(badURL) { (result: Result<ApiRatesResponse, P2PError>) in
            switch result {
            case .success:
                completion(.failure(.serverError))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

//MARK: Network+Protocol
extension NetworkManager: NetworkManagerProtocol {
    func fetchRates(base: String, completion: @escaping (Result <[String : Double], P2PError>) -> Void) {
        let urlString = baseURL + base
        
        request(urlString) { (result: Result<ApiRatesResponse, P2PError>) in
            switch result {
            case .success(let response):
                completion(.success(response.rates))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func simulationExchange(
        amountSend: Double,
        offer: P2POffer,
        wallet: Wallet,
        completion: @escaping (Result <Void, P2PError>) -> Void
    ) {
        guard amountSend > 0 else {
            completion(.failure(.invalidAmount))
            return
        }
        
        let sendBalance = wallet.balance(currency: offer.pair.send)
        guard sendBalance >= amountSend else {
            completion(.failure(.insufficientBalance))
            return
        }
        
        if Bool.random() {
            let ok = wallet.buy(
                base: offer.pair.receive,
                counter: offer.pair.send,
                price: offer.rate,
                amountCounter: amountSend
            )
            completion(ok ? .success(()) : .failure(.unknown))
        } else {
           performFailureRequest(completion: completion)
        }
    }
    
    func buildOffer(
        pair: P2PPair,
        rates: [String : Double]
    ) -> [P2POffer] {
        guard let marketRate = rates[pair.receive], marketRate > 0 else { return [] }
        
        let offers = sellers.map { seller in
            let discount = Double.random(in: 0.001...0.02)
            let offerRate = marketRate * (1 - discount)
            let reserve = Double.random(in: 500...30_000)
            
            return P2POffer(
                id: UUID(),
                sellerName: seller,
                pair: pair,
                rate: offerRate,
                reserve: reserve
            )
        }
        
        return offers.sorted { $0.rate > $1.rate }
    }
    
    func request<T: Decodable>(
        _ urlString: String,
        completion: @escaping (Result<T, P2PError>) -> Void
    ) {
        guard let url = URL(string: urlString) else {
            completion(.failure(.unknown))
            return
        }
        
        session.dataTask(with: url) { data, response, error in
            ///error
            if let urlError = error as? URLError, urlError.code == .notConnectedToInternet {
                completion(.failure(.noInternet))
                return
            }
            
            ///response
            if let httpResponse = response as? HTTPURLResponse, (400...499).contains(httpResponse.statusCode) {
                completion(.failure(.forbidden))
                return
            }
            
            ///data
            guard let data else {
                completion(.failure(.unknown))
                return
            }
            
            do {
                let decoded = try JSONDecoder().decode(T.self, from: data)
                completion(.success(decoded))
            } catch {
                completion(.failure(.parsingFailed))
            }
        }.resume()
    }
}
