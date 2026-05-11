//
//  ExchangeError.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/5/26.
//

import Foundation

enum ExchangeError: Error {
    case invalidAmount
    case invalidPrice
    case insufficientBalance
    case unknownCurrency(String)
    case failed
}

extension ExchangeError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidAmount:        return "Некорректная сумма."
        case .invalidPrice:         return "Некорректная цена."
        case .insufficientBalance:  return "Недостаточно средств для обмена."
        case .unknownCurrency(let currency): return "Неизвестная валюта: \(currency)."
        case .failed:               return "Не удалось выполнить обмен."
        }
    }
}
