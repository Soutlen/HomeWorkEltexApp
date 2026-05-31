//
//  FeedbackViewModel.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/31/26.
//

import Foundation
import Combine

final class FeedbackViewModel: ObservableObject {
    @Published var authorName = ""
    @Published var messageText = ""
    @Published var isAgreementChecked = false
    @Published var isAgreementVisible = false
    @Published var isSentAlertVisible = false
    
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
        isSentAlertVisible = true
    }
    
    private var isAuthorNameValid: Bool {
        authorName.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
    }
    
    private var isMessageTextValid: Bool {
        messageText.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10
    }
}
