//
//  CoinbaseEndpoint.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/5/26.
//

import Foundation

enum CoinbaseEndpoint {
    case exchangeRates(base: String)
}

extension CoinbaseEndpoint: Endpoint {
    var host: String { "api.coinbase.com" }
    
    var path: String {
        switch self {
        case .exchangeRates:
            return "/v2/exchange-rates"
        }
    }
    
    var queryItems: [URLQueryItem] {
        switch self {
        case .exchangeRates(let base):
            return [URLQueryItem(name: "currency", value: base)]
        }
    }
}
