//
//  TradeScreenAssembly.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import UIKit

enum TradeScreenAssembly {
    static func makeTradeScreen() -> UIViewController {
        let wallet = AppServices.wallet
        let config = TradingConfig.standard

        let identities: [BotIdentity] = [
            BotIdentity(name: "BotBtcMaster",   pair: BotPair(base: .btc, counter: .usd)),
            BotIdentity(name: "BotCryptoGenius",pair: BotPair(base: .btc, counter: .usd)),
            BotIdentity(name: "BotBTCMaestro",  pair: BotPair(base: .btc, counter: .usd)),
            BotIdentity(name: "BotFiatToEth",   pair: BotPair(base: .eth, counter: .rub)),
            BotIdentity(name: "BotEthMaster",   pair: BotPair(base: .eth, counter: .rub))
        ]

        let bots: [TradingСurrencyBot] = identities.map { identity in
            let exchange = ExchangeCurrencySimulation(wallet: wallet, pair: identity.pair)
            let strategy = TradeStrategyExchangeCurrency(
                buyDiscount: config.buyDiscount,
                sellPremium: config.sellPremium
            )
            let generator = PriceGeneratorCurrency(
                startPrice: startPrice(for: identity.pair.counter),
                driftRange: config.driftRange,
                floorFactor: config.priceFloorFactor
            )
            return TradingСurrencyBot(
                identity: identity,
                exchangeCurrencySimulation: exchange,
                strategy: strategy,
                priceGenerator: generator,
                fractionRange: config.fractionRange
            )
        }

        let useCase = TradeSimulationUseCase(bots: bots, config: config)
        let presenter = TradeScreenPresenter(useCase: useCase)
        let viewController = TradeScreenViewController(presenter: presenter, wallet: wallet)
        presenter.view = viewController
        return viewController
    }
    
    private static func startPrice(for counter: CurrencyCode) -> Double {
        switch counter {
        case .usd: return 3000
        case .rub: return 25_000
        default: return 1_000
        }
    }
}
