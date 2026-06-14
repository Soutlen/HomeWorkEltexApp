//
//  HeatmapCoin.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/30/26.
//

import SwiftUI

struct HeatmapCoin: Identifiable {
    let id = UUID()
    let symbol: String
    let name: String
    let change: Double
    let weight: Double
    let color: Color
    
    var changeText: String {
        let sing = change > 0 ? "+" : ""
        return "\(sing)\(String(format: "%.2f", change))%"
    }
}

