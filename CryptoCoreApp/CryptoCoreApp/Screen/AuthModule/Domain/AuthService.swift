//
//  AuthService.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import Foundation

protocol AuthServiceProtocol: AnyObject {
    func register(_ credentials: AuthCredentials) throws
    func login(_ credentials: AuthCredentials) throws
}

final class AuthService: AuthServiceProtocol {
    private let store: AuthStoreProtocol
    
    init(store: AuthStoreProtocol) {
        self.store = store
    }
    
    func register(_ credentials: AuthCredentials) throws {
        try CredentialsValidator.validate(credentials)
        try store.save(credentials)
    }
    
    func login(_ credentials: AuthCredentials) throws {
        try CredentialsValidator.validate(credentials)
        
        guard let stored = store.load() else {
            throw AuthError.userNotFound
        }
        guard stored == credentials else {
            throw AuthError.invalidCredentials
        }
    }
}
