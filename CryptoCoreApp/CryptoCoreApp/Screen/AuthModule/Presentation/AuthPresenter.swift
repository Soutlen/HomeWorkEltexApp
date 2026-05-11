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
        do {
            switch mode {
            case .signIn:
                try authService.login(credentials)
            case .signUp:
                try authService.register(credentials)
            }
            onAuthenticated?()
        } catch let error as AuthError {
            view?.showError(error.localizedDescription)
        } catch {
            view?.showError("Неизвестная ошибка.")
        }
    }
}
