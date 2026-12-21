import SwiftUI
import UIKit

/// Full-screen host for the embedded simulator. Keeps the status bar hidden,
/// defers edge swipes / home-indicator gestures, and shows a small native
/// reload guard only if the page fails to load or the web process dies.
struct SimulatorScreen: View {
    @StateObject private var model = SimulatorModel()

    var body: some View {
        ZStack {
            Color(red: 0.043, green: 0.067, blue: 0.102)
            SimulatorWebView(model: model)
            if let message = model.errorMessage {
                VStack(spacing: 14) {
                    Text(message)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Button {
                        model.reloadRequested += 1
                    } label: {
                        Text("重新載入模擬器")
                            .font(.system(size: 15, weight: .bold))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Color(red: 0.01, green: 0.52, blue: 0.78))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .padding(24)
                .background(Color.black.opacity(0.75))
                .cornerRadius(16)
                .padding(40)
            }
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
    }
}

final class SimulatorModel: ObservableObject {
    @Published var errorMessage: String? = nil
    @Published var reloadRequested: Int = 0
}

/// View controller that owns the WKWebView and applies immersive settings.
final class SimulatorViewController: UIViewController {
    let model: SimulatorModel
    private(set) var webView: WKWebViewContainer!

    init(model: SimulatorModel) {
        self.model = model
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func loadView() {
        webView = WKWebViewContainer(model: model)
        view = webView
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        UIDevice.current.userInterfaceIdiom == .pad ? .all : .allButUpsideDown
    }
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation { .landscapeRight }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setNeedsStatusBarAppearanceUpdate()
        setNeedsUpdateOfHomeIndicatorAutoHidden()
        setNeedsUpdateOfScreenEdgesDeferringSystemGestures()
    }
}

import WebKit

struct SimulatorWebView: UIViewControllerRepresentable {
    @ObservedObject var model: SimulatorModel

    func makeUIViewController(context: Context) -> SimulatorViewController {
        let vc = SimulatorViewController(model: model)
        context.coordinator.lastReload = model.reloadRequested
        return vc
    }

    func updateUIViewController(_ vc: SimulatorViewController, context: Context) {
        if context.coordinator.lastReload != model.reloadRequested {
            context.coordinator.lastReload = model.reloadRequested
            vc.webView.reloadSimulator()
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }
    final class Coordinator { var lastReload = 0 }
}
