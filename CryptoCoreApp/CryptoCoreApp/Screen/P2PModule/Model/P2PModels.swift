//
//  P2PModels.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/26/26.
//

import Foundation

struct P2PPair: Equatable, Hashable {
    let send: CurrencyCode
    let receive: CurrencyCode
    
    init?(send: CurrencyCode, receive: CurrencyCode) {
        guard send != receive else { return nil }
        self.send = send
        self.receive = receive
    }
}

extension P2PPair {
    static let usdRub: P2PPair = {
        guard let pair = P2PPair(send: .usd, receive: .rub) else {
            preconditionFailure("Default pair USD/RUB must be valid")
        }
        return pair
    }()
}

struct P2POffer: Hashable, Identifiable {
    let id: String
    let sellerName: String
    let pair: P2PPair
    let rate: Double
    let reserve: Double
}

struct CoinbaseRatesEnvelope: Decodable {
    let data: CoinbaseRatesData
}

struct CoinbaseRatesData: Decodable {
    let currency: String
    let rates: [String: String]
}

