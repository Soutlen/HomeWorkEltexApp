//
//  AuthStore.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import Foundation

protocol AuthStoreProtocol: AnyObject {
    func save(_ credentials: AuthCredentials) throws
    func load() -> AuthCredentials?
    func clear()
}

final class KeychainAuthStore: AuthStoreProtocol {
    private let keychain: KeychainHelper
    private let defaults: UserDefaults
    private let service: String
    private let loginKey = "auth.savedLogin"
    
    init(
        keychain: KeychainHelper = .shared,
        defaults: UserDefaults = .standard,
        service: String = (Bundle.main.bundleIdentifier ?? "com.crypto") + ".auth"
    ) {
        self.keychain = keychain
        self.defaults = defaults
        self.service = service
    }
}

extension KeychainAuthStore {
    func save(_ credentials: AuthCredentials) throws {
        if let oldLogin = defaults.string(forKey: loginKey),
           oldLogin != credentials.login {
            try? keychain.delete(service: service, account: oldLogin)
        }
        
        guard let passwordData = credentials.password.data(using: .utf8) else {
            throw AuthError.storageFailure
        }
        
        do {
            try keychain.save(passwordData, service: service, account: credentials.login)
            defaults.set(credentials.login, forKey: loginKey)
        } catch {
            throw AuthError.storageFailure
        }
    }
    
    func load() -> AuthCredentials? {
        guard let login = defaults.string(forKey: loginKey) else { return nil }
        guard let data = try? keychain.read(service: service, account: login) else { return nil }
        guard let password = String(data: data, encoding: .utf8) else { return nil }
        return AuthCredentials(login: login, password: password)
    }
    
    func clear() {
        if let login = defaults.string(forKey: loginKey) {
            try? keychain.delete(service: service, account: login)
        }
        defaults.removeObject(forKey: loginKey)
    }
}
