//
//  NetworkError.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/5/26.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case noInternet
    case forbidden
    case rateLimited
    case clientError(Int)
    case serverError
    case noData
    case decodingFailed
    case unknown
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:           return "Некорректный URL."
        case .noInternet:           return "Нет подключения к интернету."
        case .forbidden:            return "Доступ запрещён."
        case .rateLimited:          return "Слишком много запросов. Попробуйте позже."
        case .clientError(let code):
            return "Ошибка запроса (код \(code))."
        case .serverError:          return "Ошибка сервера. Повторите позже."
        case .noData:               return "Сервер не вернул данные."
        case .decodingFailed:       return "Не удалось разобрать ответ."
        case .unknown:              return "Неизвестная ошибка."
        }
    }
}
