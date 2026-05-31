//
//  CredentialsValidator.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import Foundation

enum CredentialsValidator {
    static func validate(_ credentials: AuthCredentials) throws {
        guard isLoginValid(credentials.login) else {
            throw AuthError.weakLogin
        }
        guard isPasswordValid(credentials.password) else {
            throw AuthError.weakPassword
        }
    }
    
    static func isLoginValid(_ login: String) -> Bool {
        login.count >= 3 && !login.contains(" ")
    }
    
    static func isPasswordValid(_ password: String) -> Bool {
        password.count >= 6
    }
}
