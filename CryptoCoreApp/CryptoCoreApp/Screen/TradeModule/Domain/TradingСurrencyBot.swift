import Foundation

final class TradingСurrencyBot {
    private let identity: BotIdentity
    private let exchangeCurrencySimulation: ExchangeCurrencySimulation
    private let tradeStrategy: TradeStrategyExchangeCurrency
    private let priceGenerator: PriceGeneratorCurrency

    private var lastBuyPrice: Double?

    init(
        identity: BotIdentity,
        exchangeCurrencySimulation: ExchangeCurrencySimulation,
        strategy: TradeStrategyExchangeCurrency,
        priceGenerator: PriceGeneratorCurrency
    ) {
        self.identity = identity
        self.exchangeCurrencySimulation = exchangeCurrencySimulation
        self.tradeStrategy = strategy
        self.priceGenerator = priceGenerator
    }

    func runDaySync(day: Int, operations: Int) -> TradeStep {
        let pair = identity.pair

        let startCounter = exchangeCurrencySimulation.counterBalanceSnapshot()
        let startBase = exchangeCurrencySimulation.baseBalanceSnapshot()

        for _ in 0..<operations {
            let price = priceGenerator.nextPrice()

            let base = exchangeCurrencySimulation.baseBalanceSnapshot()
            let counter = exchangeCurrencySimulation.counterBalanceSnapshot()

            let action = tradeStrategy.chooseAction(
                price: price,
                baseBalance: base,
                counterBalance: counter,
                buyPrice: lastBuyPrice,
                priceAnchor: priceGenerator.startPrice
            )

            let fraction = Double.random(in: 0.01...0.05)

            switch action {
            case .buy:
                let ok = exchangeCurrencySimulation.trade(
                    isBuying: true,
                    price: price,
                    group: fraction
                )
                if ok { lastBuyPrice = price }

            case .sell:
                let ok = exchangeCurrencySimulation.trade(
                    isBuying: false,
                    price: price,
                    group: fraction
                )
                if ok { lastBuyPrice = nil }

            case .hold:
                break
            }
        }

        let endCounter = exchangeCurrencySimulation.counterBalanceSnapshot()
        
        let income = endCounter - startCounter
        
        let incomeText = String(format: "%+.0f", income)
        
        let description = "\(identity.name) (\(pair.base)-\(pair.counter)), day = \(day), income = \(incomeText)$"
        
        return TradeStep(
            step: 0,
            action: income >= 0 ? .buy : .sell,
            price: 0,
            description: description,
            incomeDelta: income
        )
    }
}
