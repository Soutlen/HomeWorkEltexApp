//
//  HeatmapView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/30/26.
//

import SwiftUI

struct HeatmapView: View {
    private let coins: [HeatmapCoin] = [
        HeatmapCoin(symbol: "BTC", name: "Bitcoin", change: 4.28, weight: 2.2, color: .green),
        HeatmapCoin(symbol: "ETH", name: "Ethereum", change: 2.14, weight: 1.8, color: .green.opacity(0.85)),
        HeatmapCoin(symbol: "SOL", name: "Solana", change: -3.45, weight: 1.5, color: .red),
        HeatmapCoin(symbol: "BNB", name: "BNB", change: 1.12, weight: 1.2, color: .green.opacity(0.7)),
        HeatmapCoin(symbol: "XRP", name: "XRP", change: -1.76, weight: 1.1, color: .red.opacity(0.75)),
        HeatmapCoin(symbol: "ADA", name: "Cardano", change: 0.86, weight: 1.0, color: .green.opacity(0.6)),
        HeatmapCoin(symbol: "DOGE", name: "Dogecoin", change: -4.92, weight: 1.3, color: .red.opacity(0.9)),
        HeatmapCoin(symbol: "TON", name: "Toncoin", change: 3.01, weight: 1.4, color: .green.opacity(0.8)),
        HeatmapCoin(symbol: "DOT", name: "Polkadot", change: -0.64, weight: 0.9, color: .red.opacity(0.55)),
        HeatmapCoin(symbol: "AVAX", name: "Avalanche", change: 5.32, weight: 1.6, color: .green),
        HeatmapCoin(symbol: "LINK", name: "Chainlink", change: 1.94, weight: 1.0, color: .green.opacity(0.65)),
        HeatmapCoin(symbol: "MATIC", name: "Polygon", change: -2.21, weight: 1.0, color: .red.opacity(0.7))
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 8) {
                    headerView
                    heatmapView
                }
                .padding()
            }
            .background(Color.black)
            .navigationTitle("Heatmap")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Crypto Market")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                
                Text("Static heatmap demo")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 6) {
                Text("24h")
                    .font(.headline)
                    .foregroundStyle(.gray)
                
                Text("change")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
        }
    }
    
    private var heatmapView: some View {
        VStack(spacing: 8) {
            VStack(spacing: 8) {
                HeatmapGrid(coin: coins[0])
                    .frame(height: 180)
                
                VStack(spacing: 8) {
                    HeatmapGrid(coin: coins[1])
                    HeatmapGrid(coin: coins[2])
                }
                .frame(height: 180)
                
                HStack(spacing: 8) {
                    HeatmapGrid(coin: coins[3])
                    HeatmapGrid(coin: coins[4])
                    HeatmapGrid(coin: coins[5])
                }
                .frame(height: 120)
                
                HStack(spacing: 8) {
                    VStack(spacing: 8) {
                        HeatmapGrid(coin: coins[6])
                        HeatmapGrid(coin: coins[7])
                    }
                    
                    HeatmapGrid(coin: coins[8])
                    
                    VStack(spacing: 8) {
                        HeatmapGrid(coin: coins[9])
                        
                        HStack(spacing: 8) {
                            HeatmapGrid(coin: coins[10])
                            HeatmapGrid(coin: coins[11])
                        }
                    }
                }
                .frame(height: 220)
            }
        }
    }
}

//#Preview {
//    ContentView()
//}

