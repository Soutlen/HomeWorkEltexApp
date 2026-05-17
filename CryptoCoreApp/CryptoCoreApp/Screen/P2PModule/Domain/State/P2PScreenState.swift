//
//  P2PScreenState.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/17/26.
//

import Foundation

struct P2PContent: Equatable {
    let pair: P2PPair
    let sendBalance: Double
    let receiveBalance: Double
    let offers: [P2POffer]
}

enum P2PScreenState: Equatable {
    case idle
    case loading(P2PContent?)
    case loaded(P2PContent)
    case error(P2PContent?, message: String)
}
