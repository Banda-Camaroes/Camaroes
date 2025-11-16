//
//  FloatingButton.swift
//  Camaroes
//
//  Created by Tiago Prestes on 16/11/25.
//

import SwiftUI

struct ActionButton: View {
    var onButtonTap: () -> Void
    
    var body: some View {
        Button {
            onButtonTap()
        } label: {
            Image(systemName: "plus")
                .frame(width: 56, height: 56)
                .font(.system(size: 32))
                .fontWeight(.semibold)
                
        }
        .buttonStyle(.glassProminent)
        .clipShape(.circle)
        .tint(.appOrange)
    }
}

#Preview {
    ActionButton {
        print("hey")
    }
}
