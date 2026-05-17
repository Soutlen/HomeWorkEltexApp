//
//  TradeSimulationUseCase.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import Foundation

protocol TradeSimulationUseCaseProtocol {
    func execute() -> [TradeStep]
}

final class TradeSimulationUseCase {
    private let bots: [TradingСurrencyBot]
    private let config: TradingConfig

    init(bots: [TradingСurrencyBot], config: TradingConfig) {
        self.bots = bots
        self.config = config
    }
}

extension TradeSimulationUseCase: TradeSimulationUseCaseProtocol {
    func execute() -> [TradeStep] {
        var steps: [TradeStep] = []
        var stepNumber = 1

        let workerQueue = DispatchQueue(
            label: "trade.simulation.worker",
            qos: .userInitiated,
            attributes: .concurrent
        )

        for day in 1...config.days {
            let group = DispatchGroup()
            let lock = NSLock()
            var dayResult: [BotDayResult] = []

            for bot in bots {
                let operations = Int.random(in: config.minOperationDay...config.maxOperationDay)
                group.enter()
                workerQueue.async {
                    let result = bot.runDaySync(day: day, operations: operations)
                    lock.lock()
                    dayResult.append(result)
                    lock.unlock()
                    group.leave()
                }
            }

            group.wait()
            let sorted = dayResult.sorted { $0.botName < $1.botName }

            for result in sorted {
                    steps.append(
                        TradeStepFormatter.makeStep(stepNumber: stepNumber, from: result)
                    )
                stepNumber += 1
            }
        }

        return steps
    }
}

enum TradeStepFormatter {
    static func makeStep(stepNumber: Int, from result: BotDayResult) -> TradeStep {
        let income = result.counterDelta
        let incomeText = String(format: "%+.0f", income)
        let description = "\(result.botName) (\(result.pair.base)-\(result.pair.counter)), day = \(result.dayIndex), income = \(incomeText) \(result.pair.counter)"
        return TradeStep(
            step: stepNumber,
            action: income >= 0 ? .buy : .sell,
            price: 0,
            description: description,
            incomeDelta: income
        )
    }
}
