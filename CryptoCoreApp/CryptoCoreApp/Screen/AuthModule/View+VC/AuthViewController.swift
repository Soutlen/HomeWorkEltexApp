//
//  AuthViewController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit

protocol AuthViewInput: AnyObject {
    func setSubmitEnabled(_ enabled: Bool)
    func setMode(_ mode: AuthMode)
    func resetFields()
    func showError(_ message: String)
}

protocol AuthViewOutput: AnyObject {
    func viewDidLoad()
    func didChangeLogin(_ login: String)
    func didChangePassword(_ password: String)
    func didChangeMode(_ mode: AuthMode)
    func didTapSubmit()
}

final class AuthViewController: UIViewController {
    
    private let contentView = AuthView()
    private let output: AuthViewOutput
    
    init(output: AuthViewOutput) {
        self.output = output
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        wireView()
        output.viewDidLoad()
    }
    
    private func wireView() {
        contentView.onLoginChanged = { [weak self] login in
            self?.output.didChangeLogin(login)
        }
        contentView.onPasswordChanged = { [weak self] password in
            self?.output.didChangePassword(password)
        }
        contentView.onModeChanged = { [weak self] mode in
            self?.output.didChangeMode(mode)
        }
        contentView.onSubmit = { [weak self] in
            self?.output.didTapSubmit()
        }
    }
}
extension AuthViewController: AuthViewInput {
    func setSubmitEnabled(_ enabled: Bool) {
        contentView.setSubmitEnabled(enabled)
    }
    
    func setMode(_ mode: AuthMode) {
        contentView.setMode(mode)
    }
    
    func resetFields() {
        contentView.resetFields()
    }
    
    func showError(_ message: String) {
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
