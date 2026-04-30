//
//  P2PModels.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/26/26.
//

import Foundation

struct P2PPair: Equatable {
    let send: String
    let receive: String
}

struct ApiRatesResponse: Decodable {
    let rates: [String: Double]
}

struct P2POffer: Hashable {
    let id: UUID
    let sellerName: String
    let pair: P2PPair
    let rate: Double
    let reserve: Double
}

enum P2PError: Error {
    case noInternet
    case parsingFailed
    case forbidden
    case serverError
    case unknown
    case insufficientBalance
    case invalidAmount
    
    var message: String {
        switch self {
        case .noInternet: "Нет подключения к интернету."
        case .parsingFailed: "Что-то пошло не так, попробуйте позже."
        case .forbidden: "У вас нет прав на просмотр данного раздела."
        case .serverError: "Ошибка сервера. Повторите позже."
        case .unknown: "Неизвестная ошибка."
        case .insufficientBalance: "Недостаточно средств для обмена."
        case .invalidAmount: "Некорректная сумма."
        }
    }
}
