//
//  Toast.swift
//  Camaroes
//
//  Created by Tiago Prestes on 18/11/25.
//

import SwiftUI

enum ToastType {
    case success
    case failure
}

struct Toast: View {
    var type: ToastType
    var label: String
    
    private var background: Color {
        return switch type {
        case .failure: .appDestructiveRed
        case .success: .appSuccessGreen
        }
    }
    
    private var systemName: String {
        return switch type {
        case .failure: "x.circle.fill"
        case .success: "checkmark.circle.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemName)
            
            Text(label)
                .font(.callout)
                .fontWeight(.regular)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .foregroundStyle(.white)
        .background(background)
        .clipShape(.rect(cornerRadius: 24))
        .glassEffect(.clear, in: .rect(cornerRadius: 24))
    }
}

#Preview {
    Toast(type: .success, label: "Tudo certo! Seu cadastro foi realizado com sucesso.")
    Toast(type: .failure, label: "E-mail e/ou senha inválido(s). Tente novamente.")
}
