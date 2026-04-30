//
//  P2PPresenter.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/26/26.
//

import Foundation

protocol P2PPresenterInput: AnyObject {
    func showLoading(_ isLoading: Bool)
    func showOffer(_ offers: [P2POffer])
    func showBalance(sendBalance: Double, reciveBalance: Double)
    func showError(_ text: String)
    func showSuccess(_ text: String)
}

protocol P2PPresenterOutput: AnyObject {
    func didLoad()
    func didTapRefresh()
    func didChangePair(send: String, recive: String)
    func didTapOffer(_ offer: P2POffer, amount: String)
}

final class P2PPresenter {
    weak var view: P2PPresenterInput?
    
    private let wallet: Wallet
    private let networkManager: NetworkManagerProtocol
    
    private(set) var currentPair = P2PPair(send: "USD", receive: "BTC")
    private(set) var offers: [P2POffer] = []
    private(set) var apiCurrencies: [String] = []
    
    init(
        wallet: Wallet,
        networkManager: NetworkManagerProtocol = NetworkManager()
    ) {
        self.wallet = wallet
        self.networkManager = networkManager
    }
    
    private func refreshBalances() {
        let sendBalance = wallet.balance(currency: currentPair.send)
        let reciveBalance = wallet.balance(currency: currentPair.receive)
        view?.showBalance(sendBalance: sendBalance, reciveBalance: reciveBalance)
    }
    
    private func loadOffers() {
        view?.showLoading(true)
        
        networkManager.fetchRates(base: currentPair.send) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.view?.showLoading(false)
                
                switch result {
                case .success(let rates):
                    self.apiCurrencies = rates.keys.sorted()
                    self.offers = self.networkManager.buildOffer(pair: self.currentPair, rates: rates)
                    self.view?.showOffer(self.offers)
                case .failure(let error):
                    self.offers = []
                    self.view?.showOffer([])
                    self.view?.showError(error.message)
                }
            }
        }
    }
}

extension P2PPresenter: P2PPresenterInput {
    func showLoading(_ isLoading: Bool) {
        <#code#>
    }
    
    func showOffer(_ offers: [P2POffer]) {
        <#code#>
    }
    
    func showBalance(sendBalance: Double, reciveBalance: Double) {
        <#code#>
    }
    
    func showError(_ text: String) {
        <#code#>
    }
    
    func showSuccess(_ text: String) {
        <#code#>
    }
}

extension P2PPresenter: P2PPresenterOutput {
    func didLoad() {
        <#code#>
    }
    
    func didTapRefresh() {
        <#code#>
    }
    
    func didChangePair(send: String, recive: String) {
        <#code#>
    }
    
    func didTapOffer(_ offer: P2POffer, amount: String) {
        <#code#>
    }
}
