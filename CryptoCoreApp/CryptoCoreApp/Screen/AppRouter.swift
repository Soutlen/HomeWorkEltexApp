//
//  AppRouter.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit
final class AppRouter {
    private let window: UIWindow
    private let authStore: AuthStoreProtocol
    
    private var p2pCoordinator: P2PCoordinator?
    
    init(window: UIWindow, authStore: AuthStoreProtocol) {
        self.window = window
        self.authStore = authStore
    }
    
    func start() {
        showSplash()
    }
}

private extension AppRouter {
    func showSplash() {
        let splash = SplashScreenViewController()
        splash.onFinish = { [weak self] in
            self?.showAuth()
        }
        
        setRoot(splash, animated: false)
    }
    
    func showAuth() {
        let authVC = AuthAssembly.make { [weak self] in
            self?.showMain()
        }
        
        let nav = UINavigationController(rootViewController: authVC)
        setRoot(nav, animated: true)
    }
    
    func showMain() {
        let (p2pNav, p2pCoordinator) = P2PAssembly.makeP2PTab()
        self.p2pCoordinator = p2pCoordinator
        
        let tabBar = TabBarController(
            p2pNavigationController: p2pNav,
            onLogout: { [weak self] in
                self?.logout()
            }
        )
        
        setRoot(tabBar, animated: true)
    }
    
    func logout() {
        p2pCoordinator = nil
        authStore.clear()
        showAuth()
    }
    
    func setRoot(_ viewController: UIViewController, animated: Bool) {
        if animated, window.rootViewController != nil {
            viewController.view.frame = window.bounds
            viewController.view.layoutIfNeeded()
            
            UIView.transition(
                with: window,
                duration: 0.35,
                options: .transitionCrossDissolve,
                animations: { self.window.rootViewController = viewController },
                completion: nil
            )
        } else {
            window.rootViewController = viewController
        }
    }
}
