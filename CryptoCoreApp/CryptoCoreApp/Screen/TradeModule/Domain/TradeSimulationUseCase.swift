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
        var result: [TradeStep] = []
        var stepNumber = 1

        let workerQueue = DispatchQueue(
            label: "trade.simulation.worker",
            qos: .userInitiated,
            attributes: .concurrent
        )

        for day in 1...config.days {
            let group = DispatchGroup()
            let lock = NSLock()
            var daySteps: [TradeStep] = []

            for bot in bots {
                let operations = Int.random(in: config.minOperationDay...config.maxOperationDay)

                group.enter()
                workerQueue.async {
                    let step = bot.runDaySync(day: day, operations: operations)

                    lock.lock()
                    daySteps.append(step)
                    lock.unlock()

                    group.leave()
                }
            }

            group.wait()

            let sorted = daySteps.sorted { $0.description < $1.description }

            for item in sorted {
                result.append(
                    TradeStep(
                        step: stepNumber,
                        action: item.action,
                        price: item.price,
                        description: item.description,
                        incomeDelta: item.incomeDelta
                    )
                )
                stepNumber += 1
            }
        }

        return result
    }
}
