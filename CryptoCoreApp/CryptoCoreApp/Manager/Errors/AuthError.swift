//
//  AuthError.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/10/26.
//

import Foundation

enum AuthError: Error {
    case weakLogin
    case weakPassword
    case userNotFound
    case invalidCredentials
    case storageFailure
}

extension AuthError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .weakLogin:
            return "Логин должен содержать минимум 3 символа без пробелов."
        case .weakPassword:
            return "Пароль должен содержать минимум 6 символов."
        case .userNotFound:
            return "Пользователь не найден. Сначала зарегистрируйтесь."
        case .invalidCredentials:
            return "Неверный логин или пароль."
        case .storageFailure:
            return "Ошибка сохранения данных. Попробуйте позже."
        }
    }
}
