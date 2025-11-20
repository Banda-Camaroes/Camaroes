//
//  MemoryCache.swift
//  MeioFio
//
//  Created by Tiago Prestes on 20/11/25.
//


import SwiftData

class MemoryCache {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    // Apaga tudo e salva o novo snapshot
    func replaceAll(with memories: [Memory]) {
        let descriptor = FetchDescriptor<CachedMemory>()
        if let existing = try? context.fetch(descriptor) {
            for obj in existing {
                context.delete(obj)
            }
        }
        
        for memory in memories {
            let cached = CachedMemory(from: memory)
            context.insert(cached)
        }
        
        try? context.save()
    }
    
    // Carrega todas as memórias do cache local
    func loadAll() -> [Memory] {
        let descriptor = FetchDescriptor<CachedMemory>()
        
        guard let cached = try? context.fetch(descriptor) else {
            return []
        }
        
        return cached.map { Memory(from: $0) }
    }
    
}
