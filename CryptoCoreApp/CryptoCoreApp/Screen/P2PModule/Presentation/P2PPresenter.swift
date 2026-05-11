//
//  P2PPresenter.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/26/26.
//

import Foundation

protocol P2PViewInput: AnyObject {
    func showLoading(_ isLoading: Bool)
    func showState(
        pair: P2PPair,
        sendBalance: Double,
        receiveBalance: Double,
        offers: [P2POffer]
    )
    func showError(title: String, message: String)
    func showSuccess(_ text: String)
}

protocol P2PViewOutput: AnyObject {
    func didLoad()
    func didTapRefresh()
    func didPickCurrency(slot: CurrencyPairSlot, code: String)
    func didChangeApiOnly(_ isOn: Bool)
    func didTapOffer(_ offer: P2POffer, amountText: String)
}

final class P2PPresenter {
    weak var view: P2PViewInput?

    private let wallet: Wallet
    private let apiRequest: ApiRequestProtocol
    private let offerBuilder: OfferBuilderProtocol
    private let exchangeService: ExchangeServiceProtocol

    private(set) var currentPair: P2PPair = .usdRub
    private(set) var offers: [P2POffer] = []
    private(set) var apiCurrencies: [CurrencyCode] = []
    private(set) var apiOnly: Bool = false

    init(
        wallet: Wallet,
        apiRequest: ApiRequestProtocol,
        offerBuilder: OfferBuilderProtocol,
        exchangeService: ExchangeServiceProtocol
    ) {
        self.wallet = wallet
        self.apiRequest = apiRequest
        self.offerBuilder = offerBuilder
        self.exchangeService = exchangeService
    }

    private func pushState() {
        let sendBalance = wallet.balance(of: currentPair.send)
        let receiveBalance = wallet.balance(of: currentPair.receive)

        view?.showState(
            pair: currentPair,
            sendBalance: sendBalance,
            receiveBalance: receiveBalance,
            offers: offers
        )
    }

    private func loadOffers() {
        view?.showLoading(true)

        let endpoint = CoinbaseEndpoint.exchangeRates(base: CurrencyCode.btc.rawValue)

        apiRequest.fetch(
            endpoint,
            as: CoinbaseRatesEnvelope.self
        ) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.view?.showLoading(false)

                switch result {
                case .success(let envelope):
                    guard let rates = CoinbaseRatesMapper.map(envelope) else {
                        self.offers = []
                        self.pushState()
                        self.view?.showError(
                            title: "Ошибка данных",
                            message: "Не удалось разобрать ответ."
                        )
                        return
                    }

                    self.apiCurrencies = rates.keys.sorted { $0.rawValue < $1.rawValue }

                    let built = self.offerBuilder.buildOffers(
                        pair: self.currentPair,
                        rates: rates
                    )
                    self.offers = built
                    self.pushState()

                    if built.isEmpty {
                        self.view?.showError(
                            title: "Нет предложений",
                            message: "Не удалось построить офферы для пары."
                        )
                    }

                case .failure(let error):
                    self.offers = []
                    self.pushState()
                    self.view?.showError(
                        title: "Ошибка сети",
                        message: error.localizedDescription
                    )
                }
            }
        }
    }
}

extension P2PPresenter: P2PViewOutput {
    func didLoad() {
        pushState()
        loadOffers()
    }

    func didTapRefresh() {
        loadOffers()
    }

    func didPickCurrency(slot: CurrencyPairSlot, code: String) {
        guard let picked = CurrencyCode(code) else {
            view?.showError(title: "Ошибка", message: "Некорректный код валюты.")
            return
        }
        
        let candidate: P2PPair?
        switch slot {
        case .base:
            candidate = P2PPair(send: picked, receive: currentPair.receive)
        case .counter:
            candidate = P2PPair(send: currentPair.send, receive: picked)
        }
        
        guard let pair = candidate else {
            view?.showError(title: "Ошибка", message: "Валюты должны различаться.")
            return
        }
        
        currentPair = pair
        pushState()
        loadOffers()
    }

    func didChangeApiOnly(_ isOn: Bool) {
        apiOnly = isOn
    }

    func didTapOffer(_ offer: P2POffer, amountText: String) {
        let normalized = amountText.replacingOccurrences(of: ",", with: ".")
        guard let amount = Double(normalized) else {
            view?.showError(title: "Ошибка", message: "Некорректная сумма.")
            return
        }

        exchangeService.exchange(
            amountSend: amount,
            offer: offer,
            wallet: wallet
        ) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success:
                    self.pushState()
                    self.view?.showSuccess("Обмен выполнен успешно")
                case .failure(let error):
                    self.view?.showError(
                        title: "Ошибка обмена",
                        message: error.localizedDescription
                    )
                }
            }
        }
    }
}
