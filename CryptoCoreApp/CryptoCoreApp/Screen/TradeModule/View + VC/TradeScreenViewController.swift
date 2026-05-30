//
//  TradeScreenViewController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import UIKit

final class TradeScreenViewController: UIViewController {

    private let contentView = TradeScreenView()
    private let presenter: TradeScreenPresenterProtocol
    private let wallet: Wallet

    init(presenter: TradeScreenPresenterProtocol, wallet: Wallet) {
        self.presenter = presenter
        self.wallet = wallet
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
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "wallet.pass"),
            style: .plain,
            target: self,
            action: #selector(openBalances)
        )
        actionButtonRun()
    }

    @objc
    private func openBalances() {
        let sheet = WalletBalanceViewController(wallet: wallet)
        let nav = UINavigationController(rootViewController: sheet)
        present(nav, animated: true)
    }

    private func actionButtonRun() {
        contentView.onRunTap = { [weak self] in
            self?.presenter.didTapRunButton()
        }
        presenter.didLoad()
    }
}

extension TradeScreenViewController: TradeScreenViewProtocol {
    func showSteps(_ steps: [TradeStep]) {
        contentView.updateTableView(with: steps)
    }

    func setSimulationStarted(_ started: Bool) {
        contentView.setSimulationStarted(started)
    }
}
