//
//  MemoryCache.swift
//  MeioFio
//
//  Created by Tiago Prestes on 20/11/25.
//

import Foundation
import SwiftData

class MemoryCache {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func add(memories: [Memory]) {
        if memories.isEmpty { return }
        
        let cached = loadAll()
        let cachedIds = Set(cached.map(\.id))
        let newMemories = memories.filter { !cachedIds.contains($0.id) }
        
        if newMemories.count <= 0 { return }
        
        for mem in newMemories {
            context.insert(CachedMemory(from: mem))
        }
        
        do {
            try context.save()
            NSLog("Wrote to cache \(newMemories.count) new memories")
        } catch {
            NSLog("Failed to write to cache")
        }
    }
    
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
        
        do {
            try context.save()
            NSLog("Rewrote cache")
        } catch {
            NSLog("Failed to write to cache")
        }
    }
    
    // Carrega todas as memórias do cache local
    func loadAll() -> [Memory] {
        let descriptor = FetchDescriptor<CachedMemory>()
        
        guard let cached = try? context.fetch(descriptor) else {
            return []
        }
        
        NSLog("Found \(cached.count) memories in cache")
        return cached.map { Memory(from: $0) }
    }
    
}
