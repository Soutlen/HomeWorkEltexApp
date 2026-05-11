//
//  SplashScreenViewController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/21/26.
//

import UIKit

final class SplashScreenViewController: UIViewController {
    var onFinish: (() -> Void)?
    
    private let contentView: SplashScreenView
    private var didStartSplashFlow = false
    
    init() {
        self.contentView = SplashScreenView()
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        view = contentView
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didStartSplashFlow else { return }
        didStartSplashFlow = true
        contentView.startIconAnimations()
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.contentView.stopIconAnimations()
            self?.onFinish?()
        }
    }
}
