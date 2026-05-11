//
//  P2PViewModel.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import Foundation
import Combine

protocol P2PCoordinatorDelegate: AnyObject {
    func p2pDidRequestCurrencyPicker(
        slot: CurrencyPairSlot,
        currentPair: P2PPair,
        apiOnly: Bool,
        apiCurrencies: [CurrencyCode]
    )
    func p2pDidRequestWallet()
    func p2pDidRequestSellerInfo(_ seller: SellerInfo)
    func p2pDidRequestExchangeInput(for offer: P2POffer)
}

final class P2PViewModel {
    weak var coordinator: P2PCoordinatorDelegate?
    
    @Published private(set) var content: P2PContent
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var apiOnly: Bool = false
    
    var errorPublisher: AnyPublisher<String, Never> {
        errorSubject.eraseToAnyPublisher()
    }
    var successPublisher: AnyPublisher<String, Never> {
        successSubject.eraseToAnyPublisher()
    }
    
    private(set) var apiCurrencies: [CurrencyCode] = []
    
    private let errorSubject = PassthroughSubject<String, Never>()
    private let successSubject = PassthroughSubject<String, Never>()
    
    private let wallet: Wallet
    private let apiRequest: ApiRequestProtocol
    private let offerBuilder: OfferBuilderProtocol
    private let exchangeService: ExchangeServiceProtocol
    
    init(
        wallet: Wallet,
        apiRequest: ApiRequestProtocol,
        offerBuilder: OfferBuilderProtocol,
        exchangeService: ExchangeServiceProtocol,
        initialPair: P2PPair = .usdRub
    ) {
        self.wallet = wallet
        self.apiRequest = apiRequest
        self.offerBuilder = offerBuilder
        self.exchangeService = exchangeService
        self.content = P2PContent(
            pair: initialPair,
            sendBalance: wallet.balance(of: initialPair.send),
            receiveBalance: wallet.balance(of: initialPair.receive),
            offers: []
        )
    }
}

extension P2PViewModel {
    func onAppear() {
        refreshBalances()
        loadOffers()
    }
    
    func refresh() {
        loadOffers()
    }
    
    func setApiOnly(_ on: Bool) {
        apiOnly = on
    }
    
    func pickSendTapped() {
        coordinator?.p2pDidRequestCurrencyPicker(
            slot: .base,
            currentPair: content.pair,
            apiOnly: apiOnly,
            apiCurrencies: apiCurrencies
        )
    }
    
    func pickReceiveTapped() {
        coordinator?.p2pDidRequestCurrencyPicker(
            slot: .counter,
            currentPair: content.pair,
            apiOnly: apiOnly,
            apiCurrencies: apiCurrencies
        )
    }
    
    func currencyPicked(slot: CurrencyPairSlot, code: CurrencyCode) {
        let candidate: P2PPair?
        switch slot {
        case .base:
            candidate = P2PPair(send: code, receive: content.pair.receive)
        case .counter:
            candidate = P2PPair(send: content.pair.send, receive: code)
        }
        guard let pair = candidate else {
            errorSubject.send("Валюты должны различаться.")
            return
        }
        content = makeContent(pair: pair, offers: [])
        loadOffers()
    }
    
    func walletTapped() {
        coordinator?.p2pDidRequestWallet()
    }
    
    func offerTapped(_ offer: P2POffer) {
        let seller = SellerInfoMockGenerator.make(
            from: offer,
            allOffers: content.offers
        )
        coordinator?.p2pDidRequestSellerInfo(seller)
    }
    
    func exchangeRequested(for offer: P2POffer) {
        coordinator?.p2pDidRequestExchangeInput(for: offer)
    }
    
    func amountEntered(_ amountText: String, for offer: P2POffer) {
        let normalized = amountText.replacingOccurrences(of: ",", with: ".")
        guard let amount = Double(normalized), amount > 0 else {
            errorSubject.send("Некорректная сумма.")
            return
        }
        executeExchange(amount: amount, offer: offer)
    }
}

private extension P2PViewModel {
    func loadOffers() {
        isLoading = true
        let endpoint = CoinbaseEndpoint.exchangeRates(base: CurrencyCode.btc.rawValue)
        
        apiRequest.fetch(
            endpoint,
            as: CoinbaseRatesEnvelope.self
        ) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isLoading = false
                switch result {
                case .success(let envelope):
                    self.handleRatesSuccess(envelope)
                case .failure(let error):
                    self.handleRatesFailure(error)
                }
            }
        }
    }
    
    func handleRatesSuccess(_ envelope: CoinbaseRatesEnvelope) {
        guard let rates = CoinbaseRatesMapper.map(envelope) else {
            content = makeContent(pair: content.pair, offers: [])
            errorSubject.send("Не удалось разобрать ответ.")
            return
        }
        apiCurrencies = rates.keys.sorted { $0.rawValue < $1.rawValue }
        let built = offerBuilder.buildOffers(pair: content.pair, rates: rates)
        content = makeContent(pair: content.pair, offers: built)
        if built.isEmpty {
            errorSubject.send("Не удалось построить офферы для пары.")
        }
    }
    
    func handleRatesFailure(_ error: Error) {
        content = makeContent(pair: content.pair, offers: [])
        errorSubject.send(error.localizedDescription)
    }
    
    func executeExchange(amount: Double, offer: P2POffer) {
        exchangeService.exchange(
            amountSend: amount,
            offer: offer,
            wallet: wallet
        ) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success:
                    self.refreshBalances()
                    self.successSubject.send("Обмен выполнен успешно")
                case .failure(let error):
                    self.errorSubject.send(error.localizedDescription)
                }
            }
        }
    }
    
    func refreshBalances() {
        content = makeContent(pair: content.pair, offers: content.offers)
    }
    
    func makeContent(pair: P2PPair, offers: [P2POffer]) -> P2PContent {
        P2PContent(
            pair: pair,
            sendBalance: wallet.balance(of: pair.send),
            receiveBalance: wallet.balance(of: pair.receive),
            offers: offers
        )
    }
}
