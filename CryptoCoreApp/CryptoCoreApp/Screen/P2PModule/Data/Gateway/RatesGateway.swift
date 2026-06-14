//
//  RatesGateway.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/17/26.
//

import Foundation

protocol RatesGatewayProtocol: AnyObject {
    func fetchRates(
        completion: @escaping (Result<CoinbaseRatesEnvelope, NetworkError>) -> Void
    )
}

final class RatesGateway: RatesGatewayProtocol {
    private let apiRequest: ApiRequestProtocol
    
    init(apiRequest: ApiRequestProtocol) {
        self.apiRequest = apiRequest
    }
    
    func fetchRates(
        completion: @escaping (Result<CoinbaseRatesEnvelope, NetworkError>) -> Void
    ) {
        let endpoint = CoinbaseEndpoint.exchangeRates(base: CurrencyCode.btc.rawValue)

        AppLog.network.info("Fetching Coinbase rates. base=\(CurrencyCode.btc.rawValue)")

        apiRequest.fetch(endpoint, as: CoinbaseRatesEnvelope.self) { result in
            switch result {
            case .success(let envelope):
                AppLog.network.info("Coinbase rates loaded. base=\(envelope.data.currency), ratesCount=\(envelope.data.rates.count)")

            case .failure(let error):
                AppLog.network.error("Failed to fetch Coinbase rates", error: error)
            }

            completion(result)
        }
    }
}
