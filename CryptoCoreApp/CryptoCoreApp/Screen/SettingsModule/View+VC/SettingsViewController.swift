//
//  SettingsViewController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit

final class SettingsViewController: UIViewController {
    
    var onLogout: (() -> Void)?
    
    private let logoutButton = ActionButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
}

private extension SettingsViewController {
    func setupUI() {
        title = "Настройки"
        view.backgroundColor = Theme.colorDesignSystem.light
        
        logoutButton.setTitle("Выйти", for: .normal)
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
        
        view.addSubview(logoutButton)
        
        NSLayoutConstraint.activate([
            logoutButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoutButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            logoutButton.heightAnchor.constraint(equalToConstant: 52),
            logoutButton.widthAnchor.constraint(equalToConstant: 200)
        ])
    }
    
    @objc func logoutTapped() {
        let alert = UIAlertController(
            title: "Выход",
            message: "Вы действительно хотите выйти?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Выйти", style: .destructive) { [weak self] _ in
            self?.onLogout?()
        })
        present(alert, animated: true)
    }
}
