//
//  TextInput.swift
//  Camaroes
//
//  Created by Tiago Prestes on 16/11/25.
//

import SwiftUI
import UIKit

enum InputType {
    case inline
    case multiline
    case secure
}

enum InputColoring {
    case dark
    case light
}

struct Input: View {
    var type: InputType
    var label: String
    var placeholder: String
    @Binding var text: String
    
    @FocusState var isFocused: Bool
    
    var inputColoring : InputColoring = .light
    
    init(type: InputType, label:String, placeholder: String, text: Binding<String>) {
        self.type = type
        self.label = label
        self.placeholder = placeholder
        self._text = text
        
        UITextView.appearance().textContainerInset = .init(top: 16, left: 12, bottom: 16, right: 12)
    }
    
    init(type: InputType, coloring: InputColoring,  label:String, placeholder: String, text: Binding<String>) {
        self.type = type
        self.inputColoring = coloring
        self.label = label
        self.placeholder = placeholder
        self._text = text
        
        UITextView.appearance().textContainerInset = .init(top: 16, left: 12, bottom: 16, right: 12)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            
            Text(label)
                .font(.callout)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(inputColoring == .dark ? Color.white : Color.black)
            
            switch type {
            case .inline: inlineField
            case .multiline: multilineField
            case .secure: secureField
            }
        }
    }
    
    var inlineField: some View {
        TextField(placeholder, text: $text)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background()
            .clipShape(.capsule)
    }
    
    var multilineField: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $text)
                .focused($isFocused)
                .frame(minHeight: 160, maxHeight: 200)
                .clipShape(.rect(cornerRadius: 24))
            
            if text.isEmpty {
                Text(placeholder)
                    .font(.callout)
                    .foregroundStyle(.tertiary)
                    .padding()
                    .disabled(true)
            }
        }
        .onTapGesture {
            isFocused = true
        }
    }
    
    var secureField: some View {
        SecureField(placeholder, text: $text)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background()
            .clipShape(.capsule)
    }
}

#Preview {
    @State var text: String = ""
    Input(type: .secure, label: "Teste", placeholder: "Insira sua senha", text: $text)
}
