
import SwiftUI

struct AudioSettingsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var audioManager = AudioManager.shared
    @ObservedObject var themeManager: ThemeManager
    
    private var accentColor: Color {
        themeManager.currentTheme.accentColor.color
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.black.ignoresSafeArea().preferredColorScheme(.dark)
            
            RadialGradient(
                colors: [Color.black.opacity(0.8), Color.black],
                center: .center,
                startRadius: 100,
                endRadius: 500
            ).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Header
                customHeader
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 32) {
                        mainIconHeader
                        
                        // Master Controls
                        VStack(alignment: .leading, spacing: 16) {
                            sectionLabel("MASTER CONTROLS")
                            
                            VStack(spacing: 1) {
                                sfxToggleRow
                                volumeSliderRow
                            }
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                        }
                        
                        // Sound Customization
                        VStack(alignment: .leading, spacing: 16) {
                            sectionLabel("SOUNDSCAPES")
                            
                            VStack(spacing: 12) {
                                ForEach(SoundType.listed, id: \.self) { soundType in
                                    SoundRow(
                                        soundType: soundType,
                                        accentColor: accentColor,
                                        onTest: { audioManager.playSFX(soundType) }
                                    )
                                }
                            }
                        }
                        
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    private var customHeader: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(accentColor)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Back")
                
                Spacer()
                
                Text("AUDIO SETTINGS")
                    .font(.custom("PlayfairDisplay-Black", size: 18))
                    .foregroundStyle(.white)
                    .tracking(2)
                
                Spacer()
                
                // Placeholder to balance HStack
                Color.clear.frame(width: 44, height: 44)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            
            LinearGradient(
                colors: [Color.clear, accentColor.opacity(0.5), Color.clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(height: 1)
        }
        .background(Color.black.opacity(0.8))
    }
    
    private var mainIconHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "waveform.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(accentColor)
                    .shadow(color: accentColor.opacity(0.5), radius: 15)
            }
            
            VStack(spacing: 4) {
                Text("Sonic Experience")
                    .font(.custom("PlayfairDisplay-Bold", size: 24))
                    .foregroundStyle(.white)
                
                Text("Fine-tune the sounds of your destiny")
                    .font(.custom("PlayfairDisplay-Regular", size: 14))
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
            }
        }
    }
    
    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.custom("PlayfairDisplay-Bold", size: 12))
            .foregroundStyle(accentColor.opacity(0.8))
            .tracking(3)
            .padding(.leading, 8)
    }
    
    private var sfxToggleRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Sound Effects")
                    .font(.custom("PlayfairDisplay-Bold", size: 18))
                    .foregroundStyle(.white)
                Text(audioManager.isSFXEnabled ? "Magic sounds active" : "Silent rolling")
                    .font(.custom("PlayfairDisplay-Regular", size: 12))
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
            }
            Spacer()
            Toggle("", isOn: $audioManager.isSFXEnabled)
                .tint(accentColor)
                .labelsHidden()
        }
        .padding(20)
        .background(Color.white.opacity(0.02))
    }
    
    private var volumeSliderRow: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Master Volume")
                    .font(.custom("PlayfairDisplay-Bold", size: 18))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(Int(audioManager.masterVolume * 100))%")
                    .font(.custom("PlayfairDisplay-Black", size: 16))
                    .foregroundStyle(accentColor)
            }
            
            HStack(spacing: 16) {
                Image(systemName: "speaker.fill")
                    .foregroundStyle(DesignSystem.Colors.textTertiary)
                
                Slider(value: $audioManager.masterVolume, in: 0...1)
                    .tint(accentColor)
                
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundStyle(accentColor)
            }
            
            Button(action: { audioManager.playDiceRoll() }) {
                HStack {
                    Image(systemName: "play.circle.fill")
                    Text("Test Current Volume")
                }
                .font(.custom("PlayfairDisplay-Bold", size: 14))
                .foregroundStyle(accentColor)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(accentColor.opacity(0.1))
                .cornerRadius(8)
            }
        }
        .padding(20)
    }
}

struct SoundRow: View {
    let soundType: SoundType
    let accentColor: Color
    let onTest: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Text(soundType.displayName)
                .font(.custom("PlayfairDisplay-Bold", size: 16))
                .foregroundStyle(.white)
            
            Spacer()
            
            Button(action: onTest) {
                Label("Preview", systemImage: "play.fill")
                    .font(.custom("PlayfairDisplay-Bold", size: 13))
                    .foregroundStyle(accentColor)
                    .padding(.horizontal, 20)
                    .frame(minHeight: 44)
                    .background(accentColor.opacity(0.1))
                    .cornerRadius(8)
            }
            .accessibilityLabel("Preview \(soundType.displayName)")
        }
        .padding(16)
        .background(Color.white.opacity(0.04))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}
