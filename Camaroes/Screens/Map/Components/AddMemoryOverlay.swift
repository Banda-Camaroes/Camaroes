//
//  CreateMemoryOverlay.swift
//  Camaroes
//
//  Created by Tiago Prestes on 16/11/25.
//

import SwiftUI

struct AddMemoryOverlay: View {
    var onAdd: () -> Void = {}
    var onCancel: () -> Void = {}
    
    @State var text: String = ""
    
    var body: some View {
        VStack(spacing: 24) {
            
            Text("Adicionar Memória")
                .font(.title)
                .fontWeight(.semibold)
            
            VStack(spacing: 16) {
                Input(type: .inline, label: "Título", text: $text)
                Input(type: .multiline, label: "Texto", text: $text)
            }
            
            VStack(spacing: 8) {
                RoundedButton(
                    type: .filled,
                    label: "Adicionar",
                    systemName: "checkmark",
                    onButtonTap: onAdd
                )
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
    AddMemoryOverlay()
}
