
import SwiftUI

struct CustomDiceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var diceSides: String
    @Binding var proficiencyBonus: Int
    let onConfirm: () -> Void
    
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.opacity(0.95)
                    .ignoresSafeArea()
                    .preferredColorScheme(.dark)
                
                ScrollView {
                    VStack(spacing: 24) {
                        headerView
                        
                        inputView
                        
                        bonusView
                        
                        quickSelectView
                    }
                    .padding(.vertical, 24)
                }
            }
            // Pinned above the number pad, which has no return key to dismiss it
            .safeAreaInset(edge: .bottom) { confirmButton.padding(.top, 8).background(Color.black) }
            .navigationTitle("Custom Dice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(DesignSystem.Colors.brandGold)
                }
            }
            .onAppear {
                isTextFieldFocused = true
            }
        }
        .enableInjection()
    }

    #if DEBUG
    @ObserveInjection var forceRedraw
    #endif
    
    
    private var headerView: some View {
        // The navigation bar already names the screen; more here pushes the controls under the keyboard
        Text("Enter number of sides (2-100)")
            .font(.custom("PlayfairDisplay-Regular", size: 14))
            .foregroundStyle(DesignSystem.Colors.textSecondary)
    }
    
    private var inputView: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {  // 12pt
            TextField("20", text: $diceSides)
                .keyboardType(.numberPad)
                .font(.custom("PlayfairDisplay-Bold", size: 60))
                .foregroundStyle(DesignSystem.Colors.brandGold)
                .multilineTextAlignment(.center)
                .focused($isTextFieldFocused)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusXLarge)
                        .fill(DesignSystem.Colors.backgroundOverlay)
                        .overlay(
                            RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusXLarge)
                                .stroke(DesignSystem.Colors.brandGold, lineWidth: 2)
                        )
                )
            
            if let sides = Int(diceSides) {
                if sides < 2 || sides > 100 {
                    Text("⚠️ Enter a number between 2 and 100")
                        .font(.custom("PlayfairDisplay-Regular", size: 12))
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(.horizontal, 40)
    }
    
    private var bonusView: some View {
        VStack(spacing: 8) {
            Text("Proficiency Bonus")
                .font(.custom("PlayfairDisplay-Regular", size: 12))
                .foregroundStyle(DesignSystem.Colors.textTertiary)
            
            HStack(spacing: 16) {
                Button(action: {
                    if proficiencyBonus > -10 {
                        proficiencyBonus -= 1
                    }
                }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(DesignSystem.Colors.brandGold)
                }
                .accessibilityLabel("Decrease bonus")
                .disabled(proficiencyBonus <= -10)
                .opacity(proficiencyBonus <= -10 ? 0.3 : 1.0)
                
                Text("\(proficiencyBonus >= 0 ? "+" : "")\(proficiencyBonus)")
                    .font(.custom("PlayfairDisplay-Bold", size: 32))
                    .foregroundStyle(DesignSystem.Colors.brandGold)
                    .frame(minWidth: 80)
                
                Button(action: {
                    if proficiencyBonus < 10 {
                        proficiencyBonus += 1
                    }
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(DesignSystem.Colors.brandGold)
                }
                .accessibilityLabel("Increase bonus")
                .disabled(proficiencyBonus >= 10)
                .opacity(proficiencyBonus >= 10 ? 0.3 : 1.0)
            }
        }
        .padding(.horizontal, 40)
    }
    
    private var quickSelectView: some View {
        VStack(spacing: 12) {
            Text("Quick Shortcuts")
                .font(.custom("PlayfairDisplay-Bold", size: 14))
                .foregroundStyle(DesignSystem.Colors.textSecondary)
            
            LazyVGrid(columns: [GridItem(), GridItem(), GridItem()], spacing: 12) {
                ForEach([30, 50, 100], id: \.self) { sides in
                    Button(action: {
                        diceSides = "\(sides)"
                    }) {
                        Text("D\(sides)")
                            .font(.custom("PlayfairDisplay-Bold", size: 16))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusMedium)
                                    .fill(DesignSystem.Colors.brandGold)
                            )
                    }
                }
            }
        }
        .padding(.horizontal, 40)
    }
    
    private var confirmButton: some View {
        Button(action: onConfirm) {
            Text("CONFIRM")
                .font(.custom("PlayfairDisplay-Bold", size: 18))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusLarge)
                        .fill(DesignSystem.Colors.brandGold)
                        .shadow(color: DesignSystem.Colors.brandGold.opacity(0.5), radius: 10)  // Mantém relativo ao dourado
                )
        }
        .disabled(!isValidInput)
        .opacity(isValidInput ? 1.0 : 0.5)
        .padding(.horizontal, 40)
        .padding(.bottom, 12)
    }
    
    
    private var isValidInput: Bool {
        if let sides = Int(diceSides) {
            return sides >= 2 && sides <= 100
        }
        return false
    }
}
