//
//  TextInput.swift
//  Camaroes
//
//  Created by Tiago Prestes on 16/11/25.
//

import SwiftUI

struct Input: View {
    var body: some View {
        VStack(spacing: 8) {
            
            Text("Título")
                .font(.callout)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            TextField("Título", text: .constant(""))
        }
    }
}

#Preview {
    Input()
}
