//
//  KeyboardObserver.swift
//  Camaroes
//
//  Created by Tiago Prestes on 18/11/25.
//


import SwiftUI
import Combine

class KeyboardObserver: ObservableObject {
    @Published var keyboardHeight: CGFloat = 0
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        let willShow = NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)
            .compactMap { $0.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect }
            .map { $0.height }
        
        let willHide = NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)
            .map { _ in CGFloat(0) }
        
        willShow.merge(with: willHide)
            .receive(on: RunLoop.main)
            .sink { [weak self] height in
                withAnimation(.easeInOut(duration: 0.28)) {
                    self?.keyboardHeight = height
                }
            }
            .store(in: &cancellables)
    }
}
