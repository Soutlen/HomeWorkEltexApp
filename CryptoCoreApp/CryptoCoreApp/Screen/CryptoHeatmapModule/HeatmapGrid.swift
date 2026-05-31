//
//  HeatmapGrid.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/30/26.
//

import SwiftUI

struct HeatmapGrid: View {
    let coin: HeatmapCoin
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(coin.color.gradient)
            
            VStack(spacing: 6) {
                Text(coin.symbol)
                    .font(.system(size: fontSize, weight: .bold))
                    .foregroundStyle(.white)
                
                Text(coin.changeText)
                    .font(.system(size: fontSize, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.95))
                
                if coin.weight > 1.2 {
                    Text(coin.name)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .minimumScaleFactor(0.6)
            .padding(8)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        )
    }
    
    private var fontSize: CGFloat {
        switch coin.weight {
        case 2...:
            return 34
        case 1.5..<2:
            return 28
        case 1.2..<1.5:
            return 24
        default:
            return 20
        }
    }
}

