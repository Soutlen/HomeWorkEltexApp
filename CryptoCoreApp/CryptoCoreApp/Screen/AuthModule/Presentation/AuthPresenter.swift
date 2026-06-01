//
//  AuthPresenter.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import Foundation
import Combine

final class AuthPresenter {
    weak var view: AuthViewInput?
    var onAuthenticated: (() -> Void)?
    
    @Published private(set) var login: String = ""
    @Published private(set) var password: String = ""
    @Published private(set) var mode: AuthMode = .signIn
    
    var isSubmitEnabledPublisher: AnyPublisher<Bool, Never> {
        $login.combineLatest($password)
            .map { login, password in
                CredentialsValidator.isLoginValid(login)
                && CredentialsValidator.isPasswordValid(password)
            }
            .eraseToAnyPublisher()
    }
    
    private let authService: AuthServiceProtocol
    
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
}

extension AuthPresenter: AuthViewOutput {
    func viewDidLoad() {
        view?.setMode(mode)
    }
    
    func didChangeLogin(_ login: String) {
        self.login = login
    }
    
    func didChangePassword(_ password: String) {
        self.password = password
    }
    
    func didChangeMode(_ mode: AuthMode) {
        self.mode = mode
    }
    
    func didTapSubmit() {
        let credentials = AuthCredentials(login: login, password: password)
        
        AppLog.auth.info("Submit tapped. mode=\(mode), loginLength=\(login.count)")
        
        do {
            switch mode {
            case .signIn:
                AppLog.auth.debug("Login attempt started")
                try authService.login(credentials)
            case .signUp:
                AppLog.auth.debug("Registration attempt started")
                try authService.register(credentials)
            }
            AppLog.auth.info("Authentication succeeded. mode=\(mode)")
            onAuthenticated?()
            
        } catch let error as AuthError {
            AppLog.auth.error("Authentication failed. mode=\(mode)", error: error)
            view?.showError(error.localizedDescription)
        } catch {
            AppLog.auth.error("Unknown authentication error. mode=\(mode)", error: error)
            view?.showError("Неизвестная ошибка.")
        }
    }
}
