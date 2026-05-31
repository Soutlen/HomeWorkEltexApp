//
//  AuthMode.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/10/26.
//

import Foundation

enum AuthMode: CaseIterable {
    case signIn
    case signUp
    
    var title: String {
        switch self {
        case .signIn: return "Вход"
        case .signUp: return "Регистрация"
        }
    }
}
