//
//  FeedbackViewModel.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/31/26.
//

import SwiftUI
import Combine

final class FeedbackViewModel: ObservableObject {
    @Published var authorName: String = ""
    @Published var messageText: String = ""
    @Published var isAgreementChecked: Bool = false
    @Published var isAgreementVisible: Bool = false
    @Published var isSentAlertVisible: Bool = false

    @Published var selectedDirections: Set<String> = []
    
    @Published var isBotCheckVisible: Bool = false
    @Published var currentBotCommand: BotSwipeDirection = .leftToRight
    @Published var activeAlert: FeedbackAlert?
    
    private var botCommands: [BotSwipeDirection] = []
    private var currentCommandIndex: Int = 0

    let availableDirections: [String] = [
        "Проблема с выводом",
        "Проблема с ботом",
        "P2P продавец не отвечает",
        "Ошибка при обмене",
        "Не приходит код",
        "Другое"
    ]

    var isSubmitEnabled: Bool {
        isAuthorNameValid && isMessageTextValid && isAgreementChecked
    }

    var authorNameError: String? {
        if authorName.isEmpty {
            return nil
        }

        if !isAuthorNameValid {
            return "Имя должно содержать минимум 2 символа."
        }

        return nil
    }

    var messageTextError: String? {
        if messageText.isEmpty {
            return nil
        }

        if !isMessageTextValid {
            return "Обращение должно содержать минимум 10 символов."
        }

        return nil
    }

    func toggleAgreement() {
        isAgreementChecked.toggle()
    }

    func showAgreement() {
        isAgreementVisible = true
    }

    func hideAgreement() {
        isAgreementVisible = false
    }

    func sendFeedback() {
        guard isSubmitEnabled else { return }
        startBotCheck()
    }
    
    func handleSwipe(translation: CGSize) {
        guard let detectedDirection = detectDirection(from: translation) else {
            failBotCheck()
            return
        }
        guard detectedDirection == currentBotCommand else {
            failBotCheck()
            return
        }
        moveToNextBotCommand()
    }
    
    private func startBotCheck() {
        botCommands = Array(BotSwipeDirection.allCases.shuffled().prefix(3))
        currentCommandIndex = 0
        currentBotCommand = botCommands[currentCommandIndex]
        isBotCheckVisible = true
    }
    
    private func moveToNextBotCommand() {
        let nextIndex = currentCommandIndex + 1
        guard nextIndex < botCommands.count else {
            completeBotCheck()
            return
        }
        currentCommandIndex = nextIndex
        currentBotCommand = botCommands[currentCommandIndex]
    }
    
    private func completeBotCheck() {
        isBotCheckVisible = false
        clearForm()
        activeAlert = .success
    }
    
    private func failBotCheck() {
        isBotCheckVisible = false
        activeAlert = .botCheckFailed
    }
    
    private func clearForm() {
        authorName = ""
        messageText = ""
        isAgreementChecked = false
        selectedDirections.removeAll()
    }
    
    private func detectDirection(from translation: CGSize) -> BotSwipeDirection? {
        let horizontal = translation.width
        let vertical = translation.height
        let minDistance: CGFloat = 40
        
        guard abs(horizontal) > minDistance || abs(vertical) > minDistance else {
            return nil
        }
        
        if abs(horizontal) > abs(vertical) {
            return horizontal > 0 ? .leftToRight : .rightToLeft
        } else {
            return vertical > 0 ? .topToBottom : .bottomToTop
        }
    }

    private var isAuthorNameValid: Bool {
        authorName.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
    }

    private var isMessageTextValid: Bool {
        messageText.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10
    }
}
