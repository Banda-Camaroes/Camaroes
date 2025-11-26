//
//  ProfileView.swift
//  MeioFio
//
//  Created by Joje on 24/11/25.
//

import SwiftUI

struct ProfileView: View {
    
    @StateObject private var profileVM = ProfileViewModel()
    
    @State private var selectedTab = 0
    @State private var selectedMemory: Memory?
    
    @State private var showingSettingsSheet = false
    @State private var showingDeleteAlert = false
    @State private var showingSignOutAlert = false
    
    var body: some View {
        ZStack(alignment: .top) {
            
            NavigationStack {
                VStack(spacing: 0) {
                    Picker("Memórias", selection: $selectedTab) {
                        Text("Criadas").tag(0)
                        Text("Salvos").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.vertical)
                    
                    List {
                        if selectedTab == 0 {
                            createdMemoriesContent
                        } else {
                            savedMemoriesContent
                        }
                    }
                    .listStyle(.plain)
                }
                .padding(.horizontal, 24)
                .navigationTitle(profileVM.getUserName())
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                showingSettingsSheet.toggle()
                            }
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .foregroundStyle(Color(uiColor: .appOrange))
                        }
                        .opacity(showingSettingsSheet ? 0 : 1)
                    }
                }
                .overlay {
                    if profileVM.isLoading {
                        ProgressView().scaleEffect(1.5)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color.black.opacity(0.2))
                    }
                }
                .onAppear {
                    profileVM.fetchUserData()
                }
            }
            .disabled(showingSettingsSheet)
            
            .alert("Excluir Conta", isPresented: $showingDeleteAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Excluir", role: .destructive) { profileVM.deleteAccount() }
            } message: {
                Text("Tem certeza? Essa ação é permanente e seus dados serão perdidos.")
            }
            .alert("Desconectar", isPresented: $showingSignOutAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Desconectar", role: .destructive) { profileVM.signOut() }
            } message: {
                Text("Você voltará à tela de início.")
            }
            
            if let _ = selectedMemory {
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation { selectedMemory = nil }
                        }
                    
                    NearMemoryOverlay(
                        memory: Binding(
                            get: { selectedMemory! },
                            set: { selectedMemory = $0 }
                        ),
                        onButtonTap: {
                            withAnimation { selectedMemory = nil }
                        },
                        onSave: { memory in
                            return await profileVM.toggleArchive(memory)
                        }
                    )
                    .transition(.scale.combined(with: .opacity))
                }
                .zIndex(2)
            }
            
            if showingSettingsSheet {
                Color.black.opacity(0.2)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation { showingSettingsSheet = false }
                    }
                    .transition(.opacity)
                    .zIndex(3)
                
                TopSettingsSheet(
                    onClose: { withAnimation { showingSettingsSheet = false } },
                    onTapSignOut: {
                        withAnimation { showingSettingsSheet = false }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { showingSignOutAlert = true }
                    },
                    onTapDelete: {
                        withAnimation { showingSettingsSheet = false }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { showingDeleteAlert = true }
                    }
                )
                .transition(.move(edge: .top))
                .zIndex(4)
            }
        }
    }
    
    @ViewBuilder
    private var createdMemoriesContent: some View {
        if profileVM.userMemories.isEmpty {
            ContentUnavailableView("Nenhuma memória", systemImage: "photo.on.rectangle.angled", description: Text("Você ainda não criou memórias."))
                .listRowSeparator(.hidden)
        } else {
            ForEach(profileVM.userMemories, id: \.id) { memory in
                Button {
                    var memoryToOpen = memory
                    let savedIDs = profileVM.getArchivedMemories()
                    memoryToOpen.isArchived = savedIDs.contains(memory.id)
                    
                    withAnimation(.spring()) {
                        selectedMemory = memoryToOpen
                    }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(memory.title)
                                .font(.headline)
                                .lineLimit(1)
                                .foregroundStyle(.primary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color(uiColor: .tertiaryLabel))
                    }
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .onDelete(perform: profileVM.deleteMemory)
        }
    }
    
    @ViewBuilder
    private var savedMemoriesContent: some View {
        if profileVM.savedMemories.isEmpty {
            ContentUnavailableView("Nenhum salvo", systemImage: "bookmark", description: Text("Você não tem memórias salvas."))
                .listRowSeparator(.hidden)
        } else {
            ForEach(profileVM.savedMemories, id: \.id) { memory in
                Button {
                    var memoryToOpen = memory
                    let savedIDs = profileVM.getArchivedMemories()
                    memoryToOpen.isArchived = savedIDs.contains(memory.id)
                    
                    withAnimation(.spring()) {
                        selectedMemory = memoryToOpen
                    }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(memory.title)
                                .font(.headline)
                                .lineLimit(1)
                                .foregroundStyle(.primary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color(uiColor: .tertiaryLabel))
                    }
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct TopSettingsSheet: View {
    var onClose: () -> Void
    var onTapSignOut: () -> Void
    var onTapDelete: () -> Void
    @State private var dragOffset: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                Button(action: onTapSignOut) {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Desconectar")
                            .fontWeight(.medium)
                        Spacer()
                    }
                    .padding()
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .cornerRadius(12)
                }
                .foregroundStyle(.primary)
                
                Button(action: onTapDelete) {
                    HStack {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Excluir Conta")
                            .fontWeight(.medium)
                        Spacer()
                    }
                    .padding()
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .cornerRadius(12)
                }
                .foregroundStyle(.red)
            }
            .padding(.horizontal, 20)
            .padding(.top, 110)
            
            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 40, height: 5)
                .padding(.vertical, 16)
        }
        .background(.ultraThinMaterial)
        .cornerRadius(30, corners: [.bottomLeft, .bottomRight])
        .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 5)
        .offset(y: dragOffset)
        .gesture(
            DragGesture()
                .onChanged { value in
                    if value.translation.height < 0 {
                        dragOffset = value.translation.height
                    }
                }
                .onEnded { value in
                    if value.translation.height < -40 {
                        onClose()
                    } else {
                        withAnimation(.spring()) { dragOffset = 0 }
                    }
                }
        )
        .edgesIgnoringSafeArea(.top)
    }
}

struct SavedMemoryDetailView: View {
    let memoryID: String
    var body: some View {
        Text(memoryID).navigationTitle("Detalhes")
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

#Preview {
    ProfileView()
}
