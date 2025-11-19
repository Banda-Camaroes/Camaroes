//
//  PermissionView.swift
//  Camaroes
//
//  Created by Tiago Prestes on 17/11/25.
//

import SwiftUI

struct PermissionView: View {
    private var locationService = LocationService()
    
    var body: some View {
        VStack(spacing: 48) {
            
            Image(systemName: "map.fill")
                .font(.system(size: 160))
                .foregroundStyle(.appPurple2)
            
            VStack(spacing: 16) {
                Text("Permitir acesso à sua localização")
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                
                Text("Usamos sua localização para mostrar experiências e memórias próximas a você. Ela possibilita que o app te conecte com o que está ao seu redor.")
                    .font(.callout)
                    .fontWeight(.regular)
            }
            
            RoundedButton(
                type: .filled,
                label: "Permitir",
                onButtonTap: locationService.requestAuthorization
            )
            
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    PermissionView()
}
