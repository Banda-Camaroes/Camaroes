//
//  PermissionView.swift
//  Camaroes
//
//  Created by Tiago Prestes on 17/11/25.
//

import SwiftUI

struct PermissionView: View {
    
    @EnvironmentObject var permissionManager: PermissionManager

    private func onTap() {
        if permissionManager.isDenied {
            UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
            return
        }
        
        permissionManager.requestAuthorization()
    }
    
    var body: some View {
        VStack(spacing: 48) {
            
            Image(systemName: "map.fill")
                .font(.system(size: 160))
                .foregroundStyle(.appOrange)
            
            VStack(spacing: 24) {
                Text("Permitir acesso à sua localização")
                    .foregroundStyle(.white)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                
                if permissionManager.isDenied {
                    deniedPermissionInstructions
                        .fontWeight(.regular)
                } else {
                    Text("Usamos sua localização para mostrar experiências e memórias próximas a você. Ela possibilita que o app te conecte com o que está ao seu redor.")
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .font(.callout)
                        .fontWeight(.regular)
                }
            }
            
            RoundedButton(
                type: .lightFilled,
                label: permissionManager.isDenied ? "Ir para Configurações"  : "Permitir",
                onButtonTap: onTap
            )
            
        }
        .frame(maxHeight: .infinity, alignment: .center)
        .padding(.horizontal, 24)
        .background(.appDarkPurple)
        .ignoresSafeArea()
    }
    
    private var deniedPermissionInstructions: some View {
        VStack(spacing: 8) {
            Text("Opa! Vimos que você recusou totalmente o acesso a sua localização. Para habilitá-lo, siga os passos abaixo:")
                .foregroundStyle(.white)
                .font(.callout)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 4) {
                Text("1. Pressione o botão abaixo para acessar as configurações do aplicativo.")
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("""
                2. Pressione na fileira "Localização". 
                """)
                .frame(maxWidth: .infinity, alignment: .leading)

                Text("""
                3. Selecione a opção "Durante o Uso do App".
                """)
                .frame(maxWidth: .infinity, alignment: .leading)

                Text("4. Retorne para o MeioFio.")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.subheadline)
            .foregroundStyle(Color.init(uiColor: .systemGray4))
        }
    }
    
}

#Preview {
    PermissionView()
}
