//
//  CustomButton.swift
//  Camaroes
//
//  Created by Tiago Prestes on 16/11/25.
//

import SwiftUI

enum ButtonType {
    case filled
    case outlined
    case lightFilled
    case darkOutlined
}

struct RoundedButton: View {
    var type: ButtonType
    var label: String
    var systemName: String?
    var onButtonTap: () -> Void
    
    var body: some View {
        switch type {
        case .filled:
            Button {
                onButtonTap()
            } label: {
                customLabel
            }
            .buttonStyle(.glassProminent)
            .tint(.appOrange)

        case .outlined:
            Button {
                onButtonTap()
            } label: {
                customLabel
            }
            .buttonStyle(.glass)
            .tint(.appOrange)
            
        case .lightFilled:
            Button {
                onButtonTap()
            } label: {
                customLabel
            }
            .buttonStyle(.glassProminent)
            .tint(.appOrange2)
            
        case .darkOutlined:
            Button {
                onButtonTap()
            } label: {
                customLabel
            }
            .buttonStyle(.glass)
            .tint(.appDarkPurple)
        }
    }
    
    private var customLabel: some View {
        HStack(spacing: 4) {
            if let systemName {
                Image(systemName: systemName)
                    .font(.headline)
                    .fontWeight(.medium)
            }
            
            Text(label)
                .font(.headline)
                .fontWeight(.medium)
            
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .padding(.horizontal, 20)
    }
}

#Preview {
    RoundedButton(type: .filled, label: "Asd", systemName: "checkmark") {
        print("hey")
    }
    RoundedButton(type: .outlined, label: "Asd", systemName: "checkmark") {
        print("hey")
    }
    RoundedButton(type: .lightFilled, label: "Asd", systemName: "checkmark") {
        print("hey")
    }
    RoundedButton(type: .darkOutlined, label: "Asd", systemName: "checkmark") {
        print("hey")
    }
}
