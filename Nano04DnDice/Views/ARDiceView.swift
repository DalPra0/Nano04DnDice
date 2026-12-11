
import SwiftUI
import RealityKit
import ARKit
import AVFoundation

struct ARDiceView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var arCoordinator = ARDiceCoordinator()
    @ObservedObject var themeManager: ThemeManager
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    
    @State private var isDragging = false
    @State private var dragOffset: CGSize = .zero
    @State private var showResult = false
    @State private var cameraPermissionStatus: AVAuthorizationStatus = .notDetermined
    @State private var showPermissionAlert = false
    
    private var currentTheme: DiceCustomization {
        themeManager.currentTheme
    }
    
    var body: some View {
        ZStack {
            // Check camera permission first
            if cameraPermissionStatus == .authorized {
                ARViewContainer(coordinator: arCoordinator)
                    .edgesIgnoringSafeArea(.all)
                
                VStack {
                    HStack {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(.white)
                                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                        }
                        .accessibilityLabel("Close AR view")
                        .accessibilityHint("Returns to the main screen")
                        .padding(DesignSystem.Spacing.lg)  // 20pt→24pt arredondado
                        
                        Spacer()
                    }
                    
                    if !arCoordinator.surfaceDetected {
                        Text("Point the camera at a flat surface")
                            .font(.custom("PlayfairDisplay-Regular", size: 16))
                            .foregroundStyle(.white)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusMedium)
                                    .fill(Color.black.opacity(0.6))
                            )
                            .padding(.top, 20)
                            .accessibilityLabel("Looking for a surface")
                            .accessibilityHint("Move the device slowly over a flat surface such as a table or the floor")
                    }
                    
                    Spacer()
                    
                    if showResult, let result = arCoordinator.diceResult {
                        VStack(spacing: 8) {
                            Text("RESULTADO")
                                .font(.custom("PlayfairDisplay-Bold", size: 16))
                                .foregroundStyle(DesignSystem.Colors.textSecondary)
                                .tracking(3)
                            
                            Text("\(result)")
                                .font(.custom("PlayfairDisplay-Black", size: 72))
                                .foregroundStyle(currentTheme.accentColor.color)
                                .shadow(color: currentTheme.accentColor.color.opacity(0.5), radius: 20, x: 0, y: 0)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusXLarge)
                                .fill(DesignSystem.Colors.surfaceOverlay)
                        )
                        .padding(.bottom, 200)
                        .transition(.scale.combined(with: .opacity))
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Result: \(result)")
                        .accessibilityAddTraits(.updatesFrequently)
                    }
                    
                    Spacer()
                    
                    diceThrowArea
                        .padding(.bottom, 40)
                }
            } else if cameraPermissionStatus == .denied || cameraPermissionStatus == .restricted {
                cameraPermissionDeniedView
            } else {
                // Loading state while checking permission
                ProgressView("Checking permissions...")
                    .foregroundStyle(.white)
            }
        }
        .onAppear {
            checkCameraPermission()
        }
        .onDisappear {
            if cameraPermissionStatus == .authorized {
                arCoordinator.stopSession()
            }
        }
        .alert("Camera Access Needed", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsURL)
                }
            }
            Button("Cancelar", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("To use AR, allow camera access in Settings.")
        }
        .onChange(of: arCoordinator.diceResult) { oldValue, newResult in
            if let result = newResult {
                if reduceMotion {
                    showResult = true
                } else {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        showResult = true
                    }
                }
                
                UIAccessibility.post(notification: .announcement, argument: "Result: \(result)")
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    if reduceMotion {
                        showResult = false
                    } else {
                        withAnimation {
                            showResult = false
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var diceThrowArea: some View {
        VStack(spacing: 12) {
            if arCoordinator.surfaceDetected && !arCoordinator.isDiceThrown {
                Text("SEGURE E ARRASTE PARA ARREMESSAR")
                    .font(.custom("PlayfairDisplay-Bold", size: 14))
                    .foregroundStyle(currentTheme.accentColor.color)
                    .tracking(2)
                    .opacity(isDragging ? 0.3 : 1.0)
                    .accessibilityLabel("Arraste o dado para arremessar")
                    .accessibilityHint("Drag in any direction. The farther you drag, the harder the throw")
            }
            
            ZStack {
                if !arCoordinator.isDiceThrown {
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    gradient: Gradient(colors: [
                                        currentTheme.accentColor.color.opacity(0.3),
                                        Color.clear
                                    ]),
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 80
                                )
                            )
                            .frame(width: 160, height: 160)
                        
                        Image(systemName: "dice.fill")
                            .font(.system(size: 70))
                            .foregroundStyle(currentTheme.accentColor.color)
                            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                        
                        Circle()
                            .stroke(currentTheme.accentColor.color, lineWidth: 3)
                            .frame(width: 100, height: 100)
                            .opacity(isDragging ? 0.8 : 0.3)
                            .scaleEffect(isDragging ? 1.1 : 1.0)
                        
                        if arCoordinator.surfaceDetected {
                            Circle()
                                .stroke(currentTheme.accentColor.color, lineWidth: 2)
                                .frame(width: 120, height: 120)
                                .scaleEffect(arCoordinator.pulseAnimation ? 1.3 : 1.0)
                                .opacity(arCoordinator.pulseAnimation ? 0 : 0.6)
                        }
                    }
                    .offset(x: isDragging ? dragOffset.width : 0,
                           y: isDragging ? dragOffset.height : 0)
                    .scaleEffect(isDragging ? 1.2 : 1.0)
                    .animation(reduceMotion ? .none : .spring(response: 0.3, dampingFraction: 0.6), value: isDragging)
                    .accessibilityLabel(arCoordinator.surfaceDetected ? "Die ready to throw" : "Waiting to detect a surface")
                    .accessibilityHint(arCoordinator.surfaceDetected ? "Double tap to throw forward with medium force" : "")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction {
                        if arCoordinator.surfaceDetected {
                            arCoordinator.throwDice(
                                force: 4.0,
                                direction: SIMD3<Float>(0, 0, -1),
                                at: CGPoint(x: 200, y: 400)
                            )
                            UIAccessibility.post(notification: .announcement, argument: "Die thrown")
                            let generator = UIImpactFeedbackGenerator(style: .heavy)
                            generator.impactOccurred()
                        }
                    }
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(.green)
                        Text("Die thrown!")
                            .font(.custom("PlayfairDisplay-Regular", size: 14))
                            .foregroundStyle(.white)
                    }
                    .transition(.scale.combined(with: .opacity))
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Die thrown")
                    .accessibilityHint("Aguardando resultado")
                }
            }
            .frame(height: 200)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if arCoordinator.surfaceDetected && !arCoordinator.isDiceThrown {
                            isDragging = true
                            dragOffset = CGSize(
                                width: value.translation.width,
                                height: value.translation.height
                            )
                        }
                    }
                    .onEnded { value in
                        isDragging = false
                        
                        if arCoordinator.surfaceDetected && !arCoordinator.isDiceThrown {
                            
                            let dragDistance = sqrt(
                                pow(value.translation.width, 2) +
                                pow(value.translation.height, 2)
                            )
                            
                            let dragVelocity = sqrt(
                                pow(value.predictedEndTranslation.width, 2) +
                                pow(value.predictedEndTranslation.height, 2)
                            )
                            
                            let throwForce = min((dragDistance + dragVelocity) / 150, 8.0)
                            
                            let directionX = Float(value.translation.width / max(dragDistance, 1))
                            let directionY = Float(value.translation.height / max(dragDistance, 1))
                            
                            let touchPoint = value.location
                            
                            if dragDistance > 30 { // Mínimo de arrasto para ativar
                                arCoordinator.throwDice(
                                    force: Float(throwForce),
                                    direction: SIMD3<Float>(directionX, -directionY, -1),
                                    at: touchPoint
                                )
                                
                                let generator = UIImpactFeedbackGenerator(style: .heavy)
                                generator.impactOccurred()
                            }
                        }
                        
                        if reduceMotion {
                            dragOffset = .zero
                        } else {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                dragOffset = .zero
                            }
                        }
                    }
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.black.opacity(0.6))
        )
        .padding(.horizontal, 20)
    }
    
    // MARK: - Camera Permission Handling
    
    private func checkCameraPermission() {
        cameraPermissionStatus = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch cameraPermissionStatus {
        case .notDetermined:
            // Request permission
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    cameraPermissionStatus = granted ? .authorized : .denied
                    if granted {
                        arCoordinator.startSession()
                    } else {
                        showPermissionAlert = true
                    }
                }
            }
        case .authorized:
            // Already authorized, start session
            arCoordinator.startSession()
        case .denied, .restricted:
            // Show alert
            showPermissionAlert = true
        @unknown default:
            showPermissionAlert = true
        }
    }
    
    private var cameraPermissionDeniedView: some View {
        VStack(spacing: 24) {
            Image(systemName: "camera.fill")
                .font(.system(size: 72))
                .foregroundStyle(DesignSystem.Colors.textTertiary)
            
            Text("Camera Access Needed")
                .font(.custom("PlayfairDisplay-Bold", size: 24))
                .foregroundStyle(.white)
            
            Text("To use the AR view, allow camera access in Settings.")
                .font(.custom("PlayfairDisplay-Regular", size: 16))
                .foregroundStyle(DesignSystem.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsURL)
                }
            }) {
                Text("Open Settings")
                    .font(.custom("PlayfairDisplay-Bold", size: 18))
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: 280)
                    .background(
                        RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusLarge)
                            .fill(currentTheme.accentColor.color)
                    )
            }
            
            Button(action: {
                dismiss()
            }) {
                Text("Voltar")
                    .font(.custom("PlayfairDisplay-Regular", size: 16))
                    .foregroundStyle(DesignSystem.Colors.textSecondary)
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
    
    #if DEBUG
    @ObserveInjection var forceRedraw
    #endif
}

// MARK: - AR View Container

struct ARViewContainer: UIViewRepresentable {
    let coordinator: ARDiceCoordinator
    
    func makeUIView(context: Context) -> ARView {
        return coordinator.arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
    }
}
