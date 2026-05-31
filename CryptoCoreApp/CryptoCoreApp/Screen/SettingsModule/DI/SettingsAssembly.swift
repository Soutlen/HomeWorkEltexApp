//
//  SettingsAssembly.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit

enum SettingsAssembly {
    static func make(onLogout: @escaping () -> Void) -> UIViewController {
        let viewController = SettingsViewController()
        viewController.onLogout = onLogout
        return viewController
    }
}
