//
//  FeedbackView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/31/26.
//

import SwiftUI

struct FeedbackView: View {
    @StateObject private var viewModel = FeedbackViewModel()
    @State private var isSwipeFieldHighlighted = false
    
    var body: some View {
        ZStack {
            fromContent
            
            if viewModel.isAgreementVisible {
                agreementOverlay
                    .transition(.opacity)
            }
            
            if viewModel.isBotCheckVisible {
                botCheckOverlay
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.isAgreementVisible)
        .animation(.easeInOut(duration: 0.25), value: viewModel.isBotCheckVisible)
        .navigationTitle("Обратная связь")
        .navigationBarTitleDisplayMode(.inline)
        .alert(item: $viewModel.activeAlert) { alert in
            Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }
    
    private var fromContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Форма обращения")
                    .font(.title2.bold())
                
                authorNameField
                messageField
                directionSelector
                agreementRow
                submitButton
                
                Spacer()
            }
            .padding()
        }
    }
    
    private var authorNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Имя автора")
                .font(.headline)
            
            TextField("Введите имя", text: $viewModel.authorName)
                .textFieldStyle(.roundedBorder)
            
            if let error = viewModel.authorNameError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.authorNameError)
    }
    
    private var messageField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Текст обращения")
                .font(.headline)
            
            TextEditor(text: $viewModel.messageText)
                .frame(minHeight: 160)
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.4))
                )
            
            if let error = viewModel.messageTextError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.messageTextError)
    }
    
    private var directionSelector: some View {
        FeedbackDirectionSelectorRepresentable(
            directions: viewModel.availableDirections,
            selectedDirections: $viewModel.selectedDirections
        )
        .fixedSize(horizontal: false, vertical: true)
    }
    
    private var agreementRow: some View {
        HStack(alignment: .top, spacing: 10) {
            Button {
                viewModel.toggleAgreement()
            } label: {
                Image(systemName: viewModel.isAgreementChecked ? "checkmark.square.fill" : "square")
                    .font(.title3)
            }
            
            HStack(spacing: 4) {
                Text("Я согласен на")
                    .foregroundStyle(.primary)
                
                Button {
                    viewModel.showAgreement()
                } label: {
                    Text("обработку данных")
                        .foregroundStyle(.blue)
                        .underline()
                }
            }
            .font(.subheadline)
        }
    }
    
    private var submitButton: some View {
        Button {
            viewModel.sendFeedback()
        } label: {
            Text("Отправить")
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(viewModel.isSubmitEnabled ? Color.blue : Color.gray.opacity(0.5))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .scaleEffect(viewModel.isSubmitEnabled ? 1.0 : 0.98)
        }
        .disabled(!viewModel.isSubmitEnabled)
        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: viewModel.isSubmitEnabled)
    }
    
    private var agreementOverlay: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.hideAgreement()
                }
            
            VStack(spacing: 16) {
                Text("Соглашение об обработке персональных данных")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                
                ScrollView {
                    Text(agreementText)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                Button {
                    viewModel.hideAgreement()
                } label: {
                    Text("Закрыть")
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
            .frame(maxWidth: 340, maxHeight: 520)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(radius: 20)
            .padding()
        }
    }
    
    private var botCheckOverlay: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Text("Проверка на бота")
                    .font(.title3.bold())

                VStack(spacing: 6) {
                    Text("Следующая команда")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(viewModel.currentBotCommand.title)
                        .font(.headline)
                        .foregroundStyle(.blue)
                }

                RoundedRectangle(cornerRadius: 18)
                    .fill(isSwipeFieldHighlighted ? Color.blue.opacity(0.3) : Color.gray.opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.blue.opacity(0.35), lineWidth: 1)
                    )
                    .frame(width: 260, height: 260)
                    .overlay {
                        Text("Сделайте свайп")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .gesture(
                        DragGesture(minimumDistance: 20)
                            .onChanged { _ in
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    isSwipeFieldHighlighted = true
                                }
                            }
                            .onEnded { value in
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    isSwipeFieldHighlighted = false
                                }

                                viewModel.handleSwipe(translation: value.translation)
                            }
                    )

                Text("Выполните команду свайпом по квадрату")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: 340)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(radius: 20)
            .padding()
        }
    }
    
    private var agreementText: String {
                """
                Настоящее соглашение определяет порядок обработки персональных данных пользователя.
                Пользователь подтверждает, что добровольно предоставляет имя автора и текст обращения для обработки в целях рассмотрения обратной связи.
                Данные используются только для обработки обращения и не передаются третьим лицам без необходимости.
                Пользователь имеет право запросить удаление или уточнение предоставленных данных.
                Данный текст является демонстрационным и используется в учебных целях.
                Дополнительный текст для проверки прокрутки:
                1. Обработка данных осуществляется в рамках работы приложения.
                2. Пользователь соглашается с указанными условиями.
                3. Данные не используются для рассылки.
                4. Согласие может быть отозвано.
                5. Приложение не сохраняет данные на сервере в рамках данной реализации.
                """
    }
}
