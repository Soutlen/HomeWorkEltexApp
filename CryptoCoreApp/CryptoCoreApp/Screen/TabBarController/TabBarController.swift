//
//  TabBarController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import UIKit
final class TabBarController: UITabBarController {
    
    private let p2pNavigationController: UINavigationController
    private let onLogout: () -> Void
    
    init(
        p2pNavigationController: UINavigationController,
        onLogout: @escaping () -> Void
    ) {
        self.p2pNavigationController = p2pNavigationController
        self.onLogout = onLogout
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
    }
}
private extension TabBarController {
    func setupTabBar() {
        let pairNav = UINavigationController(
            rootViewController: CurrencyPairScreenAssembly.makeCurrencyPairScreen()
        )
        pairNav.tabBarItem = UITabBarItem(
            title: "Пара",
            image: UIImage(systemName: "dollarsign.arrow.circlepath"),
            selectedImage: nil
        )
        
        let tradeNav = UINavigationController(
            rootViewController: TradeScreenAssembly.makeTradeScreen()
        )
        tradeNav.tabBarItem = UITabBarItem(
            title: "Симуляция",
            image: UIImage(systemName: "play.circle"),
            selectedImage: nil
        )
        
        p2pNavigationController.tabBarItem = UITabBarItem(
            title: "P2P",
            image: UIImage(systemName: "arrow.left.arrow.right.circle"),
            selectedImage: nil
        )
        
        let settingsVC = SettingsAssembly.make { [weak self] in
            self?.onLogout()
        }
        
        let settingsNav = UINavigationController(rootViewController: settingsVC)
        settingsNav.tabBarItem = UITabBarItem(
            title: "Настройки",
            image: UIImage(systemName: "gearshape"),
            selectedImage: nil
        )
        
        viewControllers = [tradeNav, pairNav, p2pNavigationController, settingsNav]
        
        tabBar.tintColor = .systemBlue
        tabBar.unselectedItemTintColor = .gray
    }
}
