//
//  P2PCoordinator.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit

struct P2PDependencies {
    let wallet: Wallet
    let apiRequest: ApiRequestProtocol
    let offerBuilder: OfferBuilderProtocol
    let exchangeService: ExchangeServiceProtocol
}

final class P2PCoordinator: Coordinator {
    
    private let navigationController: UINavigationController
    private let dependencies: P2PDependencies
    private weak var viewModel: P2PViewModel?
    
    init(navigationController: UINavigationController, dependencies: P2PDependencies) {
        self.navigationController = navigationController
        self.dependencies = dependencies
    }
    
    func start() {
        let api = dependencies.apiRequest
        let gateway = RatesGateway(apiRequest: api)
        let repository = P2PRepository(
            ratesGateway: gateway,
            offerBuilder: dependencies.offerBuilder,
            wallet: dependencies.wallet,
            exchangeService: dependencies.exchangeService
        )
        let loadOffers = LoadP2POffersUseCase(repository: repository)
        let getBalances = GetP2PBalancesUseCase(repository: repository)
        let exchange = ExchangeP2POfferUseCase(repository: repository)
        let vm = P2PViewModel(
            loadOffers: loadOffers,
            getBalances: getBalances,
            exchange: exchange
        )
        vm.coordinator = self
        viewModel = vm
        let vc = P2PViewController(viewModel: vm)
        navigationController.setViewControllers([vc], animated: false)
    }
}

extension P2PCoordinator: P2PCoordinatorDelegate {
    
    func p2pDidRequestCurrencyPicker(
        slot: CurrencyPairSlot,
        currentPair: P2PPair,
        apiOnly: Bool,
        apiCurrencies: [CurrencyCode]
    ) {
        let currencies = makePickerCurrencies(apiOnly: apiOnly, apiCurrencies: apiCurrencies)
        let pickerPresenter = CurrencyPairScreenPresenter(currencies: currencies)
        
        pickerPresenter.setInitialPair(
            base: Self.toCurrencyModel(currentPair.send),
            counter: Self.toCurrencyModel(currentPair.receive)
        )
        pickerPresenter.selectSlot(slot)
        pickerPresenter.onPairChanged = { [weak self] pair in
            guard let self else { return }
            let pickedString = (slot == .base) ? pair.base.currency : pair.counter.currency
            guard let code = CurrencyCode(pickedString) else { return }
            self.viewModel?.currencyPicked(slot: slot, code: code)
            self.navigationController.popViewController(animated: true)
        }
        
        let vc = CurrencyFullListViewController(presenter: pickerPresenter)
        vc.title = (slot == .base) ? "Отдаю" : "Получаю"
        navigationController.pushViewController(vc, animated: true)
    }
    
    func p2pDidRequestWallet() {
        let vc = WalletBalanceViewController(wallet: dependencies.wallet)
        let nav = UINavigationController(rootViewController: vc)
        navigationController.present(nav, animated: true)
    }
    
    func p2pDidRequestSellerInfo(_ seller: SellerInfo) {
        let vc = SellerInfoAssembly.make(seller: seller) { [weak self] offer in
            self?.viewModel?.exchangeRequested(for: offer)
        }
        navigationController.pushViewController(vc, animated: true)
    }
    
    func p2pDidRequestExchangeInput(for offer: P2POffer) {
        let alert = UIAlertController(
            title: offer.sellerName,
            message: "Сумма \(offer.pair.send)",
            preferredStyle: .alert
        )
        alert.addTextField { $0.keyboardType = .decimalPad }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Выполнить", style: .default) { [weak self, weak alert] _ in
            let text = alert?.textFields?.first?.text ?? ""
            self?.viewModel?.amountEntered(text, for: offer)
        })
        
        navigationController.present(alert, animated: true)
    }
}

private extension P2PCoordinator {
    
    func makePickerCurrencies(apiOnly: Bool, apiCurrencies: [CurrencyCode]) -> [CurrencyModel] {
        if apiOnly {
            let codes = apiCurrencies.isEmpty ? Self.fallbackCodes : apiCurrencies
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
