//
//  AuthPresenter.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import Foundation

final class AuthPresenter {
    weak var view: AuthViewInput?
    var onAuthenticated: (() -> Void)?
    
    private let authService: AuthServiceProtocol
    private var login: String = ""
    private var password: String = ""
    private var mode: AuthMode = .signIn
    
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
    
    private func updateSubmit() {
        let valid = CredentialsValidator.isLoginValid(login)
            && CredentialsValidator.isPasswordValid(password)
        view?.setSubmitEnabled(valid)
    }
}
extension AuthPresenter: AuthViewOutput {
    func viewDidLoad() {
        view?.setMode(mode)
        updateSubmit()
    }
    
    func didChangeLogin(_ login: String) {
        self.login = login
        updateSubmit()
    }
    
    func didChangePassword(_ password: String) {
        self.password = password
        updateSubmit()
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
