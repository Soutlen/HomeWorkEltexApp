//
//  AuthView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit
import Combine
import SwiftUI

final class AuthView: UIView {
    
    private let loginSubject = PassthroughSubject<String, Never>()
    private let passwordSubject = PassthroughSubject<String, Never>()
    private let modeSubject = PassthroughSubject<AuthMode, Never>()
    private let submitSubject = PassthroughSubject<Void, Never>()
    private let feedbackSubject = PassthroughSubject<Void, Never>()
    
    var loginPublisher: AnyPublisher<String, Never> {
        loginSubject.eraseToAnyPublisher()
    }
    var passwordPublisher: AnyPublisher<String, Never> {
        passwordSubject.eraseToAnyPublisher()
    }
    var modePublisher: AnyPublisher<AuthMode, Never> {
        modeSubject.eraseToAnyPublisher()
    }
    var submitPublisher: AnyPublisher<Void, Never> {
        submitSubject.eraseToAnyPublisher()
    }
    
    var feedbackPublisher: AnyPublisher<Void, Never> {
        feedbackSubject.eraseToAnyPublisher()
    }
    
    private let titleLabel = UILabel()
    private let loginField = UITextField()
    private let passwordField = UITextField()
    private let submitButton = ActionButton()
    private let segmented = UISegmentedControl(items: AuthMode.allCases.map(\.title))
    private let stack = UIStackView()
    private let feedbackButton = UIButton(type: .system)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setSubmitEnabled(_ enabled: Bool) {
        submitButton.isEnabled = enabled
        submitButton.alpha = enabled ? 1.0 : 0.5
    }
    
    func setMode(_ mode: AuthMode) {
        guard let index = AuthMode.allCases.firstIndex(of: mode) else { return }
        segmented.selectedSegmentIndex = index
    }
    
    func resetFields() {
        loginField.text = ""
        passwordField.text = ""
        loginSubject.send("")
        passwordSubject.send("")
    }
}

private extension AuthView {
    func setupUI() {
        backgroundColor = Theme.colorDesignSystem.light
        
        titleLabel.text = "Авторизация"
        titleLabel.font = Theme.fontDesignSystem.bold(size: 28)
        titleLabel.textAlignment = .center
        
        styleField(loginField, placeholder: "Логин", isSecure: false, returnKey: .next)
        styleField(passwordField, placeholder: "Пароль", isSecure: true, returnKey: .done)
        
        loginField.addTarget(self, action: #selector(loginChanged), for: .editingChanged)
        passwordField.addTarget(self, action: #selector(passwordChanged), for: .editingChanged)
        loginField.delegate = self
        passwordField.delegate = self
        
        submitButton.setTitle("Вперёд", for: .normal)
        submitButton.addTarget(self, action: #selector(submitTapped), for: .touchUpInside)
        setSubmitEnabled(false)
        
        feedbackButton.setTitle("Не получается войти?", for: .normal)
        feedbackButton.titleLabel?.font = Theme.fontDesignSystem.regular(size: 15)
        feedbackButton.addTarget(self, action: #selector(feedbackTapped), for: .touchUpInside)
        
        segmented.selectedSegmentIndex = 0
        segmented.addTarget(self, action: #selector(modeChanged), for: .valueChanged)
        
        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .vertical)
        
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(loginField)
        stack.addArrangedSubview(passwordField)
        stack.addArrangedSubview(spacer)
        stack.addArrangedSubview(submitButton)
        stack.addArrangedSubview(feedbackButton)
        stack.addArrangedSubview(segmented)
        
        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 32),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            stack.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -24),
            
            submitButton.heightAnchor.constraint(equalToConstant: 52),
            loginField.heightAnchor.constraint(equalToConstant: 44),
            passwordField.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    func styleField(
        _ field: UITextField,
        placeholder: String,
        isSecure: Bool,
        returnKey: UIReturnKeyType
    ) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.isSecureTextEntry = isSecure
        field.returnKeyType = returnKey
        field.font = Theme.fontDesignSystem.regular(size: 16)
    }
    
    @objc func loginChanged() {
        loginSubject.send(loginField.text ?? "")
    }
    
    @objc func passwordChanged() {
        passwordSubject.send(passwordField.text ?? "")
    }
    
    @objc func submitTapped() {
        submitSubject.send()
    }
    
    @objc func modeChanged() {
        guard AuthMode.allCases.indices.contains(segmented.selectedSegmentIndex) else { return }
        modeSubject.send(AuthMode.allCases[segmented.selectedSegmentIndex])
    }
    
    @objc func feedbackTapped() {
        feedbackSubject.send()
    }
}

extension AuthView: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == loginField {
            passwordField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            if submitButton.isEnabled {
                submitSubject.send()
            }
        }
        return true
    }
}
