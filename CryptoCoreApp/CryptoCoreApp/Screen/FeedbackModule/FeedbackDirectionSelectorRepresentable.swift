//
//  FeedbackDirectionSelectorRepresentable.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/31/26.
//

import SwiftUI

struct FeedbackDirectionSelectorRepresentable: UIViewRepresentable {
    let directions: [String]
    @Binding var selectedDirections: Set<String>

    func makeUIView(context: Context) -> FeedbackDirectionSelectorView {
        let view = FeedbackDirectionSelectorView()
        view.delegate = context.coordinator
        view.configure(directions: directions, selectedDirections: selectedDirections)
        return view
    }

    func updateUIView(_ uiView: FeedbackDirectionSelectorView, context: Context) {
        uiView.configure(directions: directions, selectedDirections: selectedDirections)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: FeedbackDirectionSelectorViewDelegate {
        private let parent: FeedbackDirectionSelectorRepresentable

        init(_ parent: FeedbackDirectionSelectorRepresentable) {
            self.parent = parent
        }

        func directionSelectorView(
            _ view: FeedbackDirectionSelectorView,
            didChangeSelectedDirections directions: Set<String>
        ) {
            parent.selectedDirections = directions
        }
    }
}
