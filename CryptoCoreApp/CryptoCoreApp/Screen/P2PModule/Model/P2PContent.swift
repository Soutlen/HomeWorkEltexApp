//
//  P2PContent.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import Foundation

struct P2PContent: Equatable {
    let pair: P2PPair
    let sendBalance: Double
    let receiveBalance: Double
    let offers: [P2POffer]
}
