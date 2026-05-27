//
//  AppLogger.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/27/26.
//

import Foundation
import OSLog

struct AppLogger {
    private let logger: Logger
    
    init(category: String) {
        let subSystem = Bundle.main.bundleIdentifier ?? "CryptoCoreApp"
        self.logger = Logger(subsystem: subSystem, category: category)
    }
    
    func debug(_ message: String) {
        logger.debug("\(message, privacy: .public)")
    }
    
    func info(_ message: String) {
        logger.info("\(message, privacy: .public)")
    }
    
    func warning(_ message: String) {
        logger.warning("\(message, privacy: .public)")
    }
    
    func error(_ message: String) {
        logger.error("\(message, privacy: .public)")
    }
    
    func error(_ message: String, error: Error) {
        logger.error("\(message, privacy: .public) error=\(error.localizedDescription, privacy: .public)")
    }
}

enum AppLog {
    static let auth = AppLogger(category: "Auth")
    static let p2p = AppLogger(category: "P2P")
    static let network = AppLogger(category: "Network")
}
