import SwiftUI
import UIKit

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var originalBrightness: CGFloat?
    @State private var isTorchOn = true

    var body: some View {
        Color(isTorchOn ? .white : .black)
            .ignoresSafeArea()
            .statusBarHidden(true)
            .persistentSystemOverlays(.hidden)
            .onTapGesture(count: 2) {
                isTorchOn.toggle()
                if isTorchOn {
                    enableTorch()
                } else {
                    restoreSystem()
                }
            }
            .onAppear {
                if isTorchOn { enableTorch() }
            }
            .onDisappear {
                restoreSystem()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active, isTorchOn {
                    enableTorch()
                } else if newPhase != .active {
                    restoreSystem()
                }
            }
    }

    private func currentScreen() -> UIScreen? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.screen
    }

    private func enableTorch() {
        UIApplication.shared.isIdleTimerDisabled = true
        guard let screen = currentScreen() else { return }
        if originalBrightness == nil {
            originalBrightness = screen.brightness
        }
        screen.brightness = 1.0
    }

    private func restoreSystem() {
        UIApplication.shared.isIdleTimerDisabled = false
        if let saved = originalBrightness, let screen = currentScreen() {
            screen.brightness = saved
            originalBrightness = nil
        }
    }
}
