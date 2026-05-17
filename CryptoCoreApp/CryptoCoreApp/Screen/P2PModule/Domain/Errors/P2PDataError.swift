//
//  P2PDataError.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/17/26.
//

import Foundation

enum P2PDataError: Error {
    case network(NetworkError)
    case parseFailed
    case noOffers
    case exchange(ExchangeError)
    case unknown
}

extension P2PDataError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .network(let error):
            return error.localizedDescription
        case .parseFailed:
            return "Не удалось разобрать ответ."
        case .noOffers:
            return "Не удалось построить офферы для пары."
        case .exchange(let error):
            return error.localizedDescription
        case .unknown:
            return "Неизвестная ошибка."
        }
    }
}
