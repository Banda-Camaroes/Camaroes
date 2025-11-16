//
//  CustomButton.swift
//  Camaroes
//
//  Created by Tiago Prestes on 16/11/25.
//

import SwiftUI

struct RoundedButton: View {
    var label: String
    var onButtonTap: () -> Void = { }
    
    var body: some View {
        Button {
            onButtonTap()
        } label: {
            Text(label)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .padding(.horizontal, 20)
        }
        .buttonStyle(.glassProminent)
        .tint(.appOrange)
    }
}

#Preview {
    RoundedButton(label: "asd")
}
