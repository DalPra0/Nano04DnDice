
import SwiftUI
import Combine

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: DiceCustomization
    @Published var savedThemes: [DiceCustomization] = []
    
    // NOTE: iCloud sync removed - was non-functional placeholder
    // To re-enable: configure CloudKit container in entitlements and implement proper sync
    
    private let userDefaultsKey = "savedThemes"
    private let currentThemeKey = "currentTheme"
    private let defaults: UserDefaults
    
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: currentThemeKey),
           let theme = try? JSONDecoder().decode(DiceCustomization.self, from: data) {
            self.currentTheme = theme
        } else {
            self.currentTheme = PresetThemes.classic
        }
        
        loadSavedThemes()
        renameClassicTheme()
    }
    
    /// 1.0 named the default preset after the trademark; rename the saved copies.
    private func renameClassicTheme() {
        let old = "Classic D&D"
        if currentTheme.name == old {
            currentTheme.name = PresetThemes.classic.name
            saveCurrentTheme()
        }
        if let index = savedThemes.firstIndex(where: { $0.name == old }) {
            savedThemes[index].name = PresetThemes.classic.name
            saveToDisk()
        }
    }
    
    
    func applyTheme(_ theme: DiceCustomization) {
        currentTheme = theme
        saveCurrentTheme()
    }
    
    func saveCustomTheme(_ theme: DiceCustomization) {
        if let index = savedThemes.firstIndex(where: { $0.id == theme.id }) {
            savedThemes[index] = theme
        } else {
            savedThemes.append(theme)
        }
        saveToDisk()
    }
    
    func deleteTheme(_ theme: DiceCustomization) {
        savedThemes.removeAll { $0.id == theme.id }
        saveToDisk()
    }
    
    func duplicateTheme(_ theme: DiceCustomization) -> DiceCustomization {
        var newTheme = theme
        newTheme.id = UUID()
        newTheme.name = "\(theme.name) (Copy)"
        return newTheme
    }
    
    
    private func saveCurrentTheme() {
        if let encoded = try? JSONEncoder().encode(currentTheme) {
            defaults.set(encoded, forKey: currentThemeKey)
        }
    }
    
    private func saveToDisk() {
        if let encoded = try? JSONEncoder().encode(savedThemes) {
            defaults.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func loadSavedThemes() {
        if let data = defaults.data(forKey: userDefaultsKey),
           let themes = try? JSONDecoder().decode([DiceCustomization].self, from: data) {
            self.savedThemes = themes
        } else {
            self.savedThemes = PresetThemes.allThemes
            saveToDisk()
        }
    }
    
    
    func loadPresetThemes() {
        let presets = PresetThemes.allThemes
        for preset in presets {
            if !savedThemes.contains(where: { $0.name == preset.name }) {
                savedThemes.append(preset)
            }
        }
        saveToDisk()
    }
}

// MARK: - Supporting Types

extension DiceCustomization {
    var isPreset: Bool {
        // Preset themes have specific names
        let presetNames = PresetThemes.allThemes.map { $0.name }
        return presetNames.contains(name)
    }
}

