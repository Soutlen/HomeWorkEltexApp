//
//  AuthViewController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit
import Combine
import SwiftUI

protocol AuthViewInput: AnyObject {
    func setSubmitEnabled(_ enabled: Bool)
    func setMode(_ mode: AuthMode)
    func resetFields()
    func showError(_ message: String)
}

protocol AuthViewOutput: AnyObject {
    var isSubmitEnabledPublisher: AnyPublisher<Bool, Never> { get }
    
    func viewDidLoad()
    func didChangeLogin(_ login: String)
    func didChangePassword(_ password: String)
    func didChangeMode(_ mode: AuthMode)
    func didTapSubmit()
}

final class AuthViewController: UIViewController {
    
    private let contentView = AuthView()
    private let output: AuthViewOutput
    private var cancellables = Set<AnyCancellable>()
    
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
        bindInputs()
        bindOutputs()
        output.viewDidLoad()
    }
}

private extension AuthViewController {
    func bindInputs() {
        contentView.loginPublisher
            .sink { [weak self] login in
                self?.output.didChangeLogin(login)
            }
            .store(in: &cancellables)
        
        contentView.passwordPublisher
            .sink { [weak self] password in
                self?.output.didChangePassword(password)
            }
            .store(in: &cancellables)
        
        contentView.modePublisher
            .sink { [weak self] mode in
                self?.output.didChangeMode(mode)
            }
            .store(in: &cancellables)
        
        contentView.submitPublisher
            .sink { [weak self] in
                self?.output.didTapSubmit()
            }
            .store(in: &cancellables)
        
        contentView.feedbackPublisher
            .sink { [weak self] in
                self?.openFeedback()
            }
            .store(in: &cancellables)
    }
    
    func bindOutputs() {
        output.isSubmitEnabledPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] enabled in
                self?.contentView.setSubmitEnabled(enabled)
            }
            .store(in: &cancellables)
    }
    
    private func openFeedback() {
        let viewController = UIHostingController(rootView: FeedbackView())
        navigationController?.pushViewController(viewController, animated: true)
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
