//
//  TradeScreenAssembly.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import UIKit

enum TradeScreenAssembly {
    static func makeTradeScreen() -> UIViewController {
        let wallet = Wallet(
            initialBalances: [
                "USD": 1000,
                "BTC": 0.25,
                "RUB": 15000,
                "ETH": 0.25
            ]
        )

        let config = TradingConfig.standard

        let identities: [BotIdentity] = [
            BotIdentity(name: "BotBtcMaster", pair: BotPair(base: "BTC", counter: "USD")),
            BotIdentity(name: "BotCryptoGenius", pair: BotPair(base: "BTC", counter: "USD")),
            BotIdentity(name: "BotBTCMaestro", pair: BotPair(base: "BTC", counter: "USD")),
            BotIdentity(name: "BotFiatToEth", pair: BotPair(base: "ETH", counter: "RUB")),
            BotIdentity(name: "BotEthMaster", pair: BotPair(base: "ETH", counter: "RUB"))
        ]

        let bots: [TradingСurrencyBot] = identities.map { identity in
            let exchange = ExchangeCurrencySimulation(wallet: wallet, pair: identity.pair)
            let strategy = TradeStrategyExchangeCurrency()
            let startPrice = identity.pair.counter == "USD" ? 3000.0 : 25000.0
            let generator = PriceGeneratorCurrency(startPrice: startPrice)

            return TradingСurrencyBot(
                identity: identity,
                exchangeCurrencySimulation: exchange,
                strategy: strategy,
                priceGenerator: generator
            )
        }

        let useCase = TradeSimulationUseCase(bots: bots, config: config)
        let presenter = TradeScreenPresenter(useCase: useCase)
        let viewController = TradeScreenViewController(presenter: presenter, wallet: wallet)
        presenter.view = viewController

        return viewController
    }
}
