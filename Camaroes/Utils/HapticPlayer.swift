//
//  HapticPlayer.swift
//  MeioFio
//
//  Created by Tiago Prestes on 23/11/25.
//

import Foundation
import CoreHaptics

class HapticPlayer {
    static let shared = HapticPlayer()
    private var engine: CHHapticEngine?
    private var supportsHaptics: Bool
    
    private init() {
        let capabilities = CHHapticEngine.capabilitiesForHardware()
        supportsHaptics = capabilities.supportsHaptics
        prepareHaptics()
    }
    
    func play() {
        guard supportsHaptics else { return }
        guard let engine else { return }
        
        do {
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.4)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
            
            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [intensity, sharpness],
                relativeTime: 0,
                duration: 0.3
            )
            
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            NSLog("Failed to play haptic: \(error.readableDescription)")
        }
    }
    
    private func prepareHaptics() {
        guard supportsHaptics else { return }
        
        do {
            engine = try CHHapticEngine()
            try engine?.start()
        } catch {
            NSLog("Failed to prepare haptic: \(error.readableDescription)")
        }
    }
}
