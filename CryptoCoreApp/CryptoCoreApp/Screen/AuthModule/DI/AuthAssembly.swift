//
//  AuthAssembly.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit

enum AuthAssembly {
    static func make(onAuthenticated: @escaping () -> Void) -> UIViewController {
        let presenter = AuthPresenter(authService: AppServices.authService)
        presenter.onAuthenticated = onAuthenticated
        
        let viewController = AuthViewController(output: presenter)
        presenter.view = viewController
        
        return viewController
    }
}
