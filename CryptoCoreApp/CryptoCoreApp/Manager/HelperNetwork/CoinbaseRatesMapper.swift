//
//  CoinbaseRatesMapper.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/10/26.
//

import Foundation

enum CoinbaseRatesMapper {
    static func map(
        _ envelope: CoinbaseRatesEnvelope,
        base: CurrencyCode = .usd,
        currencies: [CurrencyCode] = CurrencyCode.allCore
    ) -> [CurrencyCode: Double]? {
        let envelopeBase = CurrencyCode(envelope.data.currency)
        var perEnvelopeBase: [CurrencyCode: Double] = [:]
        for code in currencies {
            if code == envelopeBase {
                perEnvelopeBase[code] = 1.0
                continue
            }
            guard
                let raw = envelope.data.rates[code.rawValue],
                let value = Double(raw),
                value > 0
            else { return nil }
            perEnvelopeBase[code] = value
        }
        guard let baseRate = perEnvelopeBase[base], baseRate > 0 else {
            return nil
        }
        return perEnvelopeBase.mapValues { $0 / baseRate }
    }
}
