//
//  FeedbackAlert.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 6/1/26.
//

import Foundation

enum FeedbackAlert: Identifiable {
    case success
    case botCheckFailed
    
    var id: String {
        switch self {
        case .success:
            return "success"
        case .botCheckFailed:
            return "botCheckFailed"
        }
    }
    
    var title: String {
        switch self {
        case .success:
            return "Сообщение отправлено."
        case .botCheckFailed:
            return "Проверка не пройдена."
        }
    }
    
    var message: String {
        switch self {
        case .success:
            return "Спасибо за обратную связь!"
        case .botCheckFailed:
            return "Попробуйте еще раз."
        }
    }
}

enum BotSwipeDirection: CaseIterable {
    case topToBottom
    case bottomToTop
    case leftToRight
    case rightToLeft
    
    var title: String {
        switch self {
        case .topToBottom:
            return "сверху-вниз"
        case .bottomToTop:
            return "снизу-вверх"
        case .leftToRight:
            return "слева-направо"
        case .rightToLeft:
            return "справа-налево"
        }
    }
}
