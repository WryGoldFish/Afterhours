import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var app: AppViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.15, green: 0.05, blue: 0.25),
                    Color(red: 0.12, green: 0.08, blue: 0.20)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Group {
                if app.hasEnteredApp {
                    MainTabShell()
                } else {
                    OnboardingView()
                }
            }

            ShakeDetectorView()
                .frame(width: 0, height: 0)
                .allowsHitTesting(false)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                app.refreshForegroundData()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(RatingPreferences())
        .environmentObject(AppViewModel())
        .environmentObject(AdManager())
}
// MARK: - Shake Detector

struct ShakeDetectorView: UIViewRepresentable {
    func makeUIView(context: Context) -> ShakeView { ShakeView() }
    func updateUIView(_ uiView: ShakeView, context: Context) {}
}

class ShakeView: UIView {
    override var canBecomeFirstResponder: Bool { true }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        becomeFirstResponder()
    }

    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        guard motion == .motionShake else { return }
        NotificationCenter.default.post(name: .deviceDidShake, object: nil)
    }
}

extension Notification.Name {
    static let deviceDidShake = Notification.Name("deviceDidShake")
}

