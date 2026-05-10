import Foundation

final class TradingСurrencyBot {
    private let identity: BotIdentity
    private let exchangeCurrencySimulation: ExchangeCurrencySimulation
    private let tradeStrategy: TradeStrategyExchangeCurrency
    private let priceGenerator: PriceGeneratorCurrency
    private let fractionRange: ClosedRange<Double>
    private var lastBuyPrice: Double?

    init(
        identity: BotIdentity,
        exchangeCurrencySimulation: ExchangeCurrencySimulation,
        strategy: TradeStrategyExchangeCurrency,
        priceGenerator: PriceGeneratorCurrency,
        fractionRange: ClosedRange<Double> = 0.01...0.05
    ) {
        self.identity = identity
        self.exchangeCurrencySimulation = exchangeCurrencySimulation
        self.tradeStrategy = strategy
        self.priceGenerator = priceGenerator
        self.fractionRange = fractionRange
    }

    func runDaySync(day: Int, operations: Int) -> BotDayResult {
        let startCounter = exchangeCurrencySimulation.counterBalanceSnapshot()
        let startBase = exchangeCurrencySimulation.baseBalanceSnapshot()
        
        for _ in 0..<operations {
            let price = priceGenerator.nextPrice()
            let counter = exchangeCurrencySimulation.counterBalanceSnapshot()
            let base = exchangeCurrencySimulation.baseBalanceSnapshot()
            
            let action = tradeStrategy.chooseAction(
                price: price,
                baseBalance: base,
                counterBalance: counter,
                buyPrice: lastBuyPrice,
                priceAnchor: priceGenerator.startPrice
            )
            
            let fraction = Double.random(in: fractionRange)
            
            switch action {
            case .buy:
                if exchangeCurrencySimulation.trade(
                    isBuying: true,
                    price: price,
                    group: fraction
                ) {
                    lastBuyPrice = price
                }
            case .sell:
                if exchangeCurrencySimulation.trade(isBuying: false, price: price, group: fraction) {
                    lastBuyPrice = nil
                }
            case .hold:
                break
            }
        }
        
        return BotDayResult(
            dayIndex: day,
            botName: identity.name,
            pair: identity.pair,
            baseStart: startBase,
            baseEnd: exchangeCurrencySimulation.baseBalanceSnapshot(),
            counterStart: startCounter,
            counterEnd: exchangeCurrencySimulation.counterBalanceSnapshot()
        )
    }
}
