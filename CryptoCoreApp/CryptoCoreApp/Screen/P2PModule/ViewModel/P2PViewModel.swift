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
    
    @Published private(set) var apiOnly: Bool = false
    @Published private(set) var state: P2PScreenState = .idle
    
    private(set) var apiCurrencies: [CurrencyCode] = []
    
    private let loadOffersUseCase: LoadP2POffersUseCaseProtocol
    private let getBalancesUseCase: GetP2PBalancesUseCaseProtocol
    private let exchangeUseCase: ExchangeP2POfferUseCaseProtocol
    
    private let successSubject = PassthroughSubject<String, Never>()
    private let validationErrorSubject = PassthroughSubject<String, Never>()
    
    var successPublisher: AnyPublisher<String, Never> {
        successSubject.eraseToAnyPublisher()
    }
    var validationErrorPublisher: AnyPublisher<String, Never> {
        validationErrorSubject.eraseToAnyPublisher()
    }
    
    init(
        loadOffers: LoadP2POffersUseCaseProtocol,
        getBalances: GetP2PBalancesUseCaseProtocol,
        exchange: ExchangeP2POfferUseCaseProtocol,
        initialPair: P2PPair = .usdRub
    ) {
        self.loadOffersUseCase = loadOffers
        self.getBalancesUseCase = getBalances
        self.exchangeUseCase = exchange
        
        let balances = getBalances.execute(pair: initialPair)
        let initialContent = P2PContent(
            pair: initialPair,
            sendBalance: balances.send,
            receiveBalance: balances.receive,
            offers: []
        )
        self.state = .loaded(initialContent)
    }
}

extension P2PViewModel {
    func onAppear() {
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
            currentPair: currentPair,
            apiOnly: apiOnly,
            apiCurrencies: apiCurrencies
        )
    }
    
    func pickReceiveTapped() {
        coordinator?.p2pDidRequestCurrencyPicker(
            slot: .counter,
            currentPair: currentPair,
            apiOnly: apiOnly,
            apiCurrencies: apiCurrencies
        )
    }
    
    func currencyPicked(slot: CurrencyPairSlot, code: CurrencyCode) {
        let candidate: P2PPair?
        let oldPair = currentPair
        switch slot {
        case .base:
            candidate = P2PPair(send: code, receive: oldPair.receive)
        case .counter:
            candidate = P2PPair(send: oldPair.send, receive: code)
        }
        guard let pair = candidate else {
            validationErrorSubject.send("Валюты должны различаться.")
            return
        }
        
        let balances = getBalancesUseCase.execute(pair: pair)
        let emptyContent = makeContent(pair: pair, offers: [], balances: balances)
        state = .loaded(emptyContent)
        loadOffers()
    }
    
    func walletTapped() {
        coordinator?.p2pDidRequestWallet()
    }
    
    func offerTapped(_ offer: P2POffer) {
      let offers = currentContent?.offers ?? []
      let seller = SellerInfoMockGenerator.make(from: offer, allOffers: offers)
      coordinator?.p2pDidRequestSellerInfo(seller)
    }
    
    func exchangeRequested(for offer: P2POffer) {
        coordinator?.p2pDidRequestExchangeInput(for: offer)
    }
    
    func amountEntered(_ amountText: String, for offer: P2POffer) {
        let normalized = amountText.replacingOccurrences(of: ",", with: ".")
        guard let amount = Double(normalized), amount > 0 else {
            validationErrorSubject.send("Некорректная сумма.")
            return
        }
        executeExchange(amount: amount, offer: offer)
    }
}

private extension P2PViewModel {
    func loadOffers() {
        let previous = currentContent
        state = .loading(previous)
        
        let pair = currentPair
        
        loadOffersUseCase.execute(pair: pair) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let data):
                    self.apiCurrencies = data.apiCurrencies
                    let balances = self.getBalancesUseCase.execute(pair: pair)
                    let content = self.makeContent(
                        pair: pair,
                        offers: data.offers,
                        balances: balances
                    )
                    self.state = .loaded(content)
                    
                case .failure(let error):
                    self.state = .error(previous, message: error.localizedDescription)
                }
            }
        }
    }
    
    func executeExchange(amount: Double, offer: P2POffer) {
        exchangeUseCase.execute(amount: amount, offer: offer) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success:
                    let pair = self.currentPair
                    let balances = self.getBalancesUseCase.execute(pair: pair)
                    let offers = self.currentContent?.offers ?? []
                    let content = self.makeContent(
                        pair: pair,
                        offers: offers,
                        balances: balances
                    )
                    self.state = .loaded(content)
                    self.successSubject.send("Обмен выполнен успешно")
                case .failure(let error):
                    self.state = .error(self.currentContent, message: error.localizedDescription)
                }
            }
        }
    }
}

private extension P2PViewModel {
    var currentPair: P2PPair {
        switch state {
        case .loaded(let c):
            return c.pair
        case .loading(let c):
            return c?.pair ?? .usdRub
        case .error(let c, _):
            return c?.pair ?? .usdRub
        case .idle:
            return .usdRub
        }
    }
    
    var currentContent: P2PContent? {
        switch state {
        case .loaded(let c): return c
        case .loading(let c): return c
        case .error(let c, _): return c
        case .idle: return nil
        }
    }
    
    func makeContent(
        pair: P2PPair,
        offers: [P2POffer],
        balances: (send: Double, receive: Double)
    ) -> P2PContent {
        P2PContent(
            pair: pair,
            sendBalance: balances.send,
            receiveBalance: balances.receive,
            offers: offers
        )
    }
}
