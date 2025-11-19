//
//  DistantMemoryOverlay.swift
//  Camaroes
//
//  Created by Tiago Prestes on 16/11/25.
//

import SwiftUI

struct DistantMemoryOverlay: View {
    var onButtonTap: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            
            Text("Ops!")
                .font(.headline.bold())
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text("Você ainda está muito distante para interagir com essa memória!")
                .font(.callout)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            RoundedButton(
                type: .filled,
                label: "Entendi",
                onButtonTap: onButtonTap
            )
            
        }
        .frame(width: 300)
        .padding(24)
        .glassEffect(.regular, in: .rect(cornerRadius: 34))
    }
    
}

#Preview {
    DistantMemoryOverlay {
        print("hey")
    }
}
