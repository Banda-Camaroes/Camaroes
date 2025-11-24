//
//  ProfileView 2.swift
//  MeioFio
//
//  Created by Joje on 24/11/25.
//

import SwiftUI

struct ProfileView: View {
    
    @StateObject private var profileVM = ProfileViewModel()
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            List {
                
                    MemoriesSegmentedSection(
                        createdMemories: profileVM.userMemories,
                        savedMemoriesIDs: profileVM.getArchivedMemories()
                    )
                
                Section {
                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        Label("Excluir Conta", systemImage: "trash")
                    }
                }
                
                Section {
                    Button {
                        profileVM.signOut()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Sair")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                    .foregroundStyle(.red)
                }
            }
            .navigationTitle(profileVM.getUserName())
            .navigationBarTitleDisplayMode(.large)
            .overlay {
                if profileVM.isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.2))
                }
            }
            .alert("Excluir Conta", isPresented: $showingDeleteAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Excluir", role: .destructive) {
                    profileVM.deleteAccount()
                }
            } message: {
                Text("Tem certeza que deseja excluir sua conta? Esta ação não pode ser desfeita e todos os seus dados serão permanentemente apagados.")
            }
            .onAppear {
                profileVM.fetchUserData()
            }
        }
    }
}

// MARK: - Supporting Views

struct MemoriesSegmentedSection: View {
    let createdMemories: [Memory]
    let savedMemoriesIDs: [String]
    
    @State private var selectedTab = 0
    
    var body: some View {
        VStack(spacing: 16) {
            Picker("Memórias", selection: $selectedTab) {
                Text("Criadas (\(createdMemories.count))").tag(0)
                Text("Salvos (\(savedMemoriesIDs.count))").tag(1)
            }
            .pickerStyle(.segmented)
            
            if selectedTab == 0 {
                if createdMemories.isEmpty {
                    Text("Nenhuma memória criada")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 20)
                } else {
                    ForEach(createdMemories.prefix(3), id: \.id) { memory in
                        NavigationLink {
                            MemoryDetailView(memory: memory)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(memory.title)
                                    .font(.headline)
                                
                                Text(memory.description)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                        }
                    }
                    
                    if createdMemories.count > 3 {
                        NavigationLink {
                            AllCreatedMemoriesView(memories: createdMemories)
                        } label: {
                            HStack {
                                Spacer()
                                Text("Ver todas (\(createdMemories.count))")
                                    .font(.subheadline)
                                    .foregroundStyle(.blue)
                                Spacer()
                            }
                        }
                    }
                }
            } else {
                if savedMemoriesIDs.isEmpty {
                    Text("Nenhuma memória salva")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 20)
                } else {
                    ForEach(savedMemoriesIDs.prefix(3), id: \.self) { id in
                        NavigationLink {
                            SavedMemoryDetailView(memoryID: id)
                        } label: {
                            Text(id)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    if savedMemoriesIDs.count > 3 {
                        NavigationLink {
                            AllSavedMemoriesView(savedIDs: savedMemoriesIDs)
                        } label: {
                            HStack {
                                Spacer()
                                Text("Ver todos (\(savedMemoriesIDs.count))")
                                    .font(.subheadline)
                                    .foregroundStyle(.blue)
                                Spacer()
                            }
                        }
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
}

struct MemoryDetailView: View {
    let memory: Memory
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(memory.title)
                    .font(.title)
                    .fontWeight(.bold)
                
                Text(memory.description)
                    .font(.body)
                
                HStack {
                    Image(systemName: "calendar")
                    Text(memory.createdAt)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                HStack {
                    Image(systemName: "location")
                    Text("Lat: \(memory.latitude, specifier: "%.4f"), Lon: \(memory.longitude, specifier: "%.4f")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Detalhes")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SavedMemoryDetailView: View {
    let memoryID: String
    
    var body: some View {
        VStack {
            Text("Memória Salva")
                .font(.title2)
            Text("ID: \(memoryID)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .navigationTitle("Detalhes")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AllCreatedMemoriesView: View {
    let memories: [Memory]
    
    var body: some View {
        List(memories, id: \.id) { memory in
            NavigationLink {
                MemoryDetailView(memory: memory)
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    Text(memory.title)
                        .font(.headline)
                    
                    Text(memory.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                    
                    Text(memory.createdAt)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Memórias Criadas")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AllSavedMemoriesView: View {
    let savedIDs: [String]
    
    var body: some View {
        List(savedIDs, id: \.self) { id in
            NavigationLink {
                SavedMemoryDetailView(memoryID: id)
            } label: {
                Text(id)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Memórias Salvas")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CreatedMemoriesView: View {
    let memories: [Memory]
    
    var body: some View {
        List(memories, id: \.id) { memory in
            VStack(alignment: .leading, spacing: 8) {
                Text(memory.title)
                    .font(.headline)
                
                Text(memory.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                
                Text(memory.createdAt)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 4)
        }
        .listStyle(.plain)
        .overlay {
            if memories.isEmpty {
                ContentUnavailableView(
                    "Nenhuma Memória Criada",
                    systemImage: "photo.on.rectangle.angled",
                    description: Text("Você ainda não criou nenhuma memória")
                )
            }
        }
    }
}

struct SavedMemoriesView: View {
    let savedIDs: [String]
    
    var body: some View {
        List(savedIDs, id: \.self) { id in
            Text(id)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .listStyle(.plain)
        .overlay {
            if savedIDs.isEmpty {
                ContentUnavailableView(
                    "Nenhuma Memória Salva",
                    systemImage: "bookmark",
                    description: Text("Você não tem memórias salvas")
                )
            }
        }
    }
}

#Preview {
    ProfileView()
}
