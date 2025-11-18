//
//  CreateMemoryOverlay.swift
//  Camaroes
//
//  Created by Tiago Prestes on 16/11/25.
//

import SwiftUI

struct CreateMemoryOverlay: View {
    @Binding var titleText: String
    @Binding var descriptionText: String
    var onAdd: () -> Void
    var onCancel: () -> Void
    
    var shouldContinue: Bool {
        !titleText.isEmpty && !descriptionText.isEmpty
    }
    
    var body: some View {
        VStack(spacing: 24) {
            
            Text("Adicionar Memória")
                .font(.title)
                .fontWeight(.semibold)
            
            VStack(spacing: 16) {
                Input(
                    type: .inline,
                    label: "Título",
                    placeholder: "Praia com amigos!",
                    text: $titleText
                )
                .onChange(of: titleText) {
                    titleText = String(titleText.prefix(50))
                }
                // Limitar caracteres do título
                
                Input(
                    type: .multiline,
                    label: "Texto",
                    placeholder: "Hoje fui à praia com meus amigos, tomamos banho de mar e comemos sorvete",
                    text: $descriptionText
                )
                .lineLimit(16)
            }
            
            VStack(spacing: 8) {
                RoundedButton(
                    type: .filled,
                    label: "Adicionar",
                    systemName: "checkmark",
                    onButtonTap: onAdd
                )
                .disabled(!shouldContinue)
                RoundedButton(
                    type: .outlined,
                    label: "Cancelar",
                    systemName: "xmark",
                    onButtonTap: onCancel
                )
            }
            
        }
        .frame(width: 300)
        .padding(24)
        .glassEffect(.regular, in: .rect(cornerRadius: 34))
    }
    
}

#Preview {
    @Previewable @State var titleText: String = ""
    @Previewable @State var descriptionText: String = ""
    
    CreateMemoryOverlay(
        titleText: $titleText,
        descriptionText: $descriptionText) {
            print("hey")
        } onCancel: {
            print("asd")
        }
}
