//
//  CurrencyCode.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/6/26.
//

import Foundation

enum CurrencyCode: Hashable {
    case rub
    case usd
    case eth
    case btc
    case other(String)
    
    var rawValue: String {
        switch self {
        case .rub: return "RUB"
        case .usd: return "USD"
        case .eth: return "ETH"
        case .btc: return "BTC"
        case .other(let code): return code
        }
    }
    
    init?(_ string: String) {
        let trimmed = string
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        guard !trimmed.isEmpty else { return nil }
        
        switch trimmed {
        case "USD": self = .usd
        case "RUB": self = .rub
        case "BTC": self = .btc
        case "ETH": self = .eth
        default:    self = .other(trimmed)
        }
    }
}

extension CurrencyCode: CustomStringConvertible {
    var description: String { rawValue }
}

extension CurrencyCode {
    static let allCore: [CurrencyCode] = [.usd, .rub, .btc, .eth]
}
