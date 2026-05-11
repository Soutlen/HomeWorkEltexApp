//
//  P2PViewController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/26/26.
//

import UIKit

final class P2PViewController: UIViewController {

    private let contentView = P2PView()
    private let presenter: P2PPresenter

    init(presenter: P2PPresenter) {
        self.presenter = presenter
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
        title = "P2P"

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "wallet.pass"),
            style: .plain,
            target: self,
            action: #selector(openWallet)
        )

        presenter.view = self

        contentView.renderPair(presenter.currentPair)

        contentView.onPickSend = { [weak self] in
            self?.openCurrencyPicker(for: .base)
        }

        contentView.onPickReceive = { [weak self] in
            self?.openCurrencyPicker(for: .counter)
        }

        contentView.onRefresh = { [weak self] in
            self?.presenter.didTapRefresh()
        }

        contentView.onApiOnlyChanged = { [weak self] isOn in
            self?.presenter.didChangeApiOnly(isOn)
        }

        contentView.onOfferTap = { [weak self] offer in
            self?.showAmountAlert(offer: offer)
        }

        presenter.didLoad()
    }

    @objc private func openWallet() {
        let vc = WalletBalanceViewController(wallet: AppServices.wallet)
        let nav = UINavigationController(rootViewController: vc)
        present(nav, animated: true)
    }

    private func showAmountAlert(offer: P2POffer) {
        let alert = UIAlertController(
            title: offer.sellerName,
            message: "Сумма \(offer.pair.send)",
            preferredStyle: .alert
        )

        alert.addTextField { $0.keyboardType = .decimalPad }

        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Выполнить", style: .default, handler: { [weak self] _ in
            let text = alert.textFields?.first?.text ?? ""
            self?.presenter.didTapOffer(offer, amountText: text)
        }))

        present(alert, animated: true)
    }
}

private extension P2PViewController {
    func openCurrencyPicker(for slot: CurrencyPairSlot) {
        let currencies = makeCurrencies(apiOnly: presenter.apiOnly)
        let pickerPresenter = CurrencyPairScreenPresenter(currencies: currencies)
        let baseModel = Self.toCurrencyModel(presenter.currentPair.send)
        let counterModel = Self.toCurrencyModel(presenter.currentPair.receive)
        pickerPresenter.setInitialPair(base: baseModel, counter: counterModel)
        pickerPresenter.selectSlot(slot)
        pickerPresenter.onPairChanged = { [weak self] pair in
            guard let self else { return }
            let pickedString = (slot == .base) ? pair.base.currency : pair.counter.currency
            self.presenter.didPickCurrency(slot: slot, code: pickedString)
            self.navigationController?.popViewController(animated: true)
        }
        let vc = CurrencyFullListViewController(presenter: pickerPresenter)
        vc.title = (slot == .base) ? "Отдаю" : "Получаю"
        navigationController?.pushViewController(vc, animated: true)
    }

    func makeCurrencies(apiOnly: Bool) -> [CurrencyModel] {
        if apiOnly {
            let codes = presenter.apiCurrencies.isEmpty
                ? Self.fallbackCodes
                : presenter.apiCurrencies

            return codes.map(Self.toCurrencyModel)
        }

        let core = Self.fallbackCodes.map(Self.toCurrencyModel)
        return core + CurrencyPairModelGenerator.generateCurrencies(count: 40)
    }

    static let fallbackCodes: [CurrencyCode] = [.usd, .rub, .btc, .eth]
    static let knownFiat: Set<String> = ["USD", "RUB", "EUR", "GBP", "JPY"]

    static func toCurrencyModel(_ code: CurrencyCode) -> CurrencyModel {
        let raw = code.rawValue
        return CurrencyModel(
            currency: raw,
            type: knownFiat.contains(raw) ? .fiat : .crypto,
            isFavorite: false
        )
    }
}

extension P2PViewController: P2PViewInput {
    func showLoading(_ isLoading: Bool) {
        contentView.setLoading(isLoading)
    }

    func showState(pair: P2PPair, sendBalance: Double, receiveBalance: Double, offers: [P2POffer]) {
        contentView.render(
            pair: pair,
            sendBalance: sendBalance,
            receiveBalance: receiveBalance,
            offers: offers
        )
    }

    func showSuccess(_ text: String) {
        let alert = UIAlertController(title: "Готово", message: text, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    func showError(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
