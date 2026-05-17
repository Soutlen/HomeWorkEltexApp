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
        apiRequest.fetch(
            endpoint,
            as: CoinbaseRatesEnvelope.self,
            completion: completion
        )
    }
}
