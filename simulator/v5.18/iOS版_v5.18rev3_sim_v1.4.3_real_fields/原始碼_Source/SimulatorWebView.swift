import UIKit
import WebKit
import AVFoundation
import GameController

/// Hosts the verbatim v5.18 rev3 SIM v1.4.3 real-fields HTML from the app bundle in a WKWebView and adds
/// native, non-invasive enhancements. The HTML file itself is never modified.
final class WKWebViewContainer: UIView, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {

    static let htmlName = "x40_v5.18rev3_sim_v1.4.3_real_fields_offline"

    private let model: SimulatorModel
    private(set) var webView: WKWebView!
    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let notify = UINotificationFeedbackGenerator()
    private var crashReloads = 0

    init(model: SimulatorModel) {
        self.model = model
        super.init(frame: .zero)
        backgroundColor = UIColor(red: 0.043, green: 0.067, blue: 0.102, alpha: 1)
        configureAudioSession()
        buildWebView()
        observeControllers()
        reloadSimulator()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    deinit {
        NotificationCenter.default.removeObserver(self)
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: "x40native")
    }

    // MARK: Setup

    private func configureAudioSession() {
        // Let the simulator's Web Audio play even when the ring/silent switch is on,
        // and mix politely with other audio.
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            NSLog("X40 audio session: \(error)")
        }
    }

    private func buildWebView() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsPictureInPictureMediaPlayback = false
        config.websiteDataStore = .default()
        config.preferences.javaScriptCanOpenWindowsAutomatically = false

        let ucc = config.userContentController
        ucc.add(WeakScriptMessageProxy(self), name: "x40native")
        ucc.addUserScript(WKUserScript(source: Self.bridgeScript,
                                       injectionTime: .atDocumentStart,
                                       forMainFrameOnly: true))

        webView = WKWebView(frame: bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = backgroundColor
        webView.scrollView.backgroundColor = backgroundColor
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsLinkPreview = false
        if #available(iOS 16.4, *) { webView.isInspectable = true }

        let sv = webView.scrollView
        sv.bounces = false
        sv.alwaysBounceVertical = false
        sv.alwaysBounceHorizontal = false
        sv.isScrollEnabled = false
        sv.contentInsetAdjustmentBehavior = .never
        sv.showsVerticalScrollIndicator = false
        sv.showsHorizontalScrollIndicator = false
        sv.pinchGestureRecognizer?.isEnabled = false
        sv.minimumZoomScale = 1
        sv.maximumZoomScale = 1
        sv.delaysContentTouches = false
        // The page handles multi-touch itself (virtual sticks, pinch-to-zoom camera).
        sv.isMultipleTouchEnabled = true
        webView.isMultipleTouchEnabled = true

        addSubview(webView)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        webView.frame = bounds
    }

    // MARK: Loading

    func reloadSimulator() {
        model.errorMessage = nil
        guard let url = Bundle.main.url(forResource: Self.htmlName, withExtension: "html") else {
            model.errorMessage = "找不到內建的模擬器檔案 \(Self.htmlName).html"
            return
        }
        // Read access to the bundle's Resources folder; file is loaded byte-for-byte.
        let dir = url.deletingLastPathComponent()
        webView.loadFileURL(url, allowingReadAccessTo: dir)
    }

    // MARK: WKNavigationDelegate

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        crashReloads = 0
        model.errorMessage = nil
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        model.errorMessage = "模擬器載入失敗：\(error.localizedDescription)"
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        model.errorMessage = "模擬器載入失敗：\(error.localizedDescription)"
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        // Auto-recover once or twice; then offer a manual reload.
        if crashReloads < 2 {
            crashReloads += 1
            reloadSimulator()
        } else {
            model.errorMessage = "模擬器畫面程序已停止，請重新載入"
        }
    }

    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // Keep navigation inside the bundled simulator only.
        if let u = navigationAction.request.url, u.isFileURL || u.scheme == "about" {
            decisionHandler(.allow)
        } else {
            decisionHandler(.cancel)
        }
    }

    // MARK: Haptics bridge (JS -> native)

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "x40native", let body = message.body as? [String: Any],
              let type = body["type"] as? String else { return }
        switch type {
        case "haptic":
            let kind = body["kind"] as? String ?? "light"
            switch kind {
            case "medium": impactMedium.impactOccurred()
            case "warning": notify.notificationOccurred(.warning)
            case "success": notify.notificationOccurred(.success)
            default: impactLight.impactOccurred()
            }
        case "prepare":
            impactLight.prepare(); impactMedium.prepare()
        case "log":
            if let m = body["message"] as? String { NSLog("X40JS: \(m)") }
        default:
            break
        }
    }

    // MARK: Game controllers (native -> JS keyboard events the simulator already understands)

    private var pressedCodes = Set<String>()

    private func observeControllers() {
        NotificationCenter.default.addObserver(self, selector: #selector(controllerConnected(_:)),
                                               name: .GCControllerDidConnect, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(controllerDisconnected(_:)),
                                               name: .GCControllerDidDisconnect, object: nil)
        for c in GCController.controllers() { attach(c) }
    }

    @objc private func controllerConnected(_ n: Notification) {
        if let c = n.object as? GCController { attach(c) }
    }

    @objc private func controllerDisconnected(_ n: Notification) {
        releaseAllKeys()
    }

    private func attach(_ controller: GCController) {
        guard let gp = controller.extendedGamepad else { return }
        // Left stick: throttle (up/down) + rudder (left/right)  -> ArrowUp/ArrowDown, Q/E
        gp.leftThumbstick.valueChangedHandler = { [weak self] _, x, y in
            self?.setKey("ArrowUp", y > 0.5)
            self?.setKey("ArrowDown", y < -0.5)
            self?.setKey("KeyE", x > 0.5)
            self?.setKey("KeyQ", x < -0.5)
        }
        // Right stick: pitch (up = push = nose down) + roll -> W/S, A/D
        gp.rightThumbstick.valueChangedHandler = { [weak self] _, x, y in
            self?.setKey("KeyW", y > 0.5)
            self?.setKey("KeyS", y < -0.5)
            self?.setKey("KeyD", x > 0.5)
            self?.setKey("KeyA", x < -0.5)
        }
        gp.dpad.valueChangedHandler = { [weak self] _, x, y in
            self?.setKey("KeyD", x > 0.5)
            self?.setKey("KeyA", x < -0.5)
            self?.setKey("KeyS", y > 0.5)
            self?.setKey("KeyW", y < -0.5)
        }
        gp.buttonA.pressedChangedHandler = { [weak self] _, _, p in self?.tapKey("KeyR", p) }   // reset runway
        gp.buttonB.pressedChangedHandler = { [weak self] _, _, p in self?.tapKey("KeyV", p) }   // camera
        gp.buttonX.pressedChangedHandler = { [weak self] _, _, p in self?.tapKey("KeyM", p) }   // flight mode
        gp.buttonY.pressedChangedHandler = { [weak self] _, _, p in self?.tapKey("KeyL", p) }   // airborne launch
        gp.leftShoulder.pressedChangedHandler = { [weak self] _, _, p in self?.tapKey("KeyG", p) } // gear
        gp.rightShoulder.pressedChangedHandler = { [weak self] _, _, p in self?.tapKey("KeyF", p) } // motor fail
    }

    /// Hold keys (axes): send keydown on press edge, keyup on release edge.
    private func setKey(_ code: String, _ down: Bool) {
        DispatchQueue.main.async {
            if down && !self.pressedCodes.contains(code) {
                self.pressedCodes.insert(code)
                self.sendKey(code, down: true, isRepeat: false)
            } else if !down && self.pressedCodes.contains(code) {
                self.pressedCodes.remove(code)
                self.sendKey(code, down: false, isRepeat: false)
            }
        }
    }

    /// Momentary keys (buttons): one keydown (non-repeat) + keyup per press.
    private func tapKey(_ code: String, _ pressed: Bool) {
        DispatchQueue.main.async {
            if pressed {
                self.sendKey(code, down: true, isRepeat: false)
                self.impactLight.impactOccurred()
            } else {
                self.sendKey(code, down: false, isRepeat: false)
            }
        }
    }

    private func releaseAllKeys() {
        DispatchQueue.main.async {
            for c in self.pressedCodes { self.sendKey(c, down: false, isRepeat: false) }
            self.pressedCodes.removeAll()
        }
    }

    private func sendKey(_ code: String, down: Bool, isRepeat: Bool) {
        let js = "window.__x40NativeKey && window.__x40NativeKey(\(Self.jsString(code)), \(down), \(isRepeat));"
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    private static func jsString(_ s: String) -> String {
        let data = try? JSONSerialization.data(withJSONObject: [s])
        let arr = data.flatMap { String(data: $0, encoding: .utf8) } ?? "[\"\"]"
        return String(arr.dropFirst().dropLast())
    }

    // MARK: Injected bridge script (runs before the page; does not change simulator code)

    static let bridgeScript = #"""
    (function () {
      if (window.__x40NativeInstalled) return;
      window.__x40NativeInstalled = true;
      var post = function (m) {
        try { window.webkit.messageHandlers.x40native.postMessage(m); } catch (e) {}
      };
      window.__x40NativePost = post;

      // 1) Safe area: let the page draw edge-to-edge so env(safe-area-inset-*) is non-zero,
      //    then pad only the controls that sit near the Dynamic Island / corners.
      var applySafeArea = function () {
        var meta = document.querySelector('meta[name="viewport"]');
        if (meta && meta.content.indexOf('viewport-fit') === -1) {
          meta.content = meta.content + ', viewport-fit=cover';
        }
        if (!document.getElementById('x40-native-style')) {
          var st = document.createElement('style');
          st.id = 'x40-native-style';
          st.textContent = [
            'html, body { -webkit-touch-callout: none; -webkit-tap-highlight-color: transparent; }',
            'button, select, .stick-pad, input[type=range] { -webkit-touch-callout: none; -webkit-user-select: none; touch-action: manipulation; }',
            'input[type=range] { touch-action: pan-x; }',
            '.stick-pad, #viewport { touch-action: none; }',
            '@media (orientation: landscape) {',
            '  header { padding-left: env(safe-area-inset-left) !important; padding-right: env(safe-area-inset-right) !important; }',
            '  #assemblyPanel, #flightPanel { margin-left: env(safe-area-inset-left) !important; }',
            '  #camToolbar { margin-right: env(safe-area-inset-right) !important; }',
            '  #flightUI > div.fixed.left-3.right-3 { padding-left: env(safe-area-inset-left) !important; padding-right: env(safe-area-inset-right) !important; }',
            '}',
            '@media (orientation: portrait) {',
            '  header { padding-top: env(safe-area-inset-top) !important; }',
            '}'
          ].join('\n');
          (document.head || document.documentElement).appendChild(st);
        }
      };
      if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', applySafeArea);
      } else { applySafeArea(); }

      // 2) Block page-level pinch / double-tap zoom gestures (iOS gesture events),
      //    without interfering with the canvas pointer events used for camera pinch.
      ['gesturestart', 'gesturechange', 'gestureend'].forEach(function (t) {
        document.addEventListener(t, function (e) { e.preventDefault(); }, { passive: false });
      });
      var lastTouchEnd = 0;
      document.addEventListener('touchend', function (e) {
        var now = Date.now();
        if (now - lastTouchEnd <= 300 && e.target && e.target.closest &&
            e.target.closest('button, select, .stick-pad')) {
          // Do not call preventDefault here: on iOS it can swallow the button's click.
          // Double-tap zoom is already disabled by touch-action: manipulation above.
        }
        lastTouchEnd = now;
      }, { passive: false });
      document.addEventListener('contextmenu', function (e) {
        if (e.target && e.target.closest && e.target.closest('button, select, .stick-pad, header')) e.preventDefault();
      });

      // 3) Haptics: light tap on buttons, medium when grabbing a virtual stick.
      document.addEventListener('pointerdown', function (e) {
        var t = e.target;
        if (!t || !t.closest) return;
        if (t.closest('.stick-pad')) { post({ type: 'haptic', kind: 'medium' }); }
        else if (t.closest('button')) { post({ type: 'haptic', kind: 'light' }); }
      }, { passive: true, capture: true });

      // 4) Audio unlock: the simulator creates its AudioContext inside a private closure,
      //    so wrap the AudioContext constructor (before page scripts run) to track instances,
      //    then resume any suspended context on the next user gesture. No simulator code changes.
      var trackedCtx = [];
      var wrapCtor = function (name) {
        var Orig = window[name];
        if (typeof Orig !== 'function') return;
        var Wrapped = function (opts) {
          var c = (opts === undefined) ? new Orig() : new Orig(opts);
          trackedCtx.push(c);
          return c;
        };
        Wrapped.prototype = Orig.prototype;
        try { window[name] = Wrapped; } catch (e) {}
      };
      try { wrapCtor('AudioContext'); wrapCtor('webkitAudioContext'); } catch (e) {}
      var unlock = function () {
        for (var i = 0; i < trackedCtx.length; i++) {
          var c = trackedCtx[i];
          if (c && c.state === 'suspended') { try { c.resume().catch(function () {}); } catch (e) {} }
        }
      };
      ['pointerdown', 'touchend', 'click'].forEach(function (t) {
        document.addEventListener(t, unlock, { passive: true, capture: true });
      });

      // 5) Native game controller -> keyboard events that the simulator already handles.
      window.__x40NativeKey = function (code, down, repeat) {
        var keyMap = { ArrowUp: 'ArrowUp', ArrowDown: 'ArrowDown', KeyW: 'w', KeyS: 's', KeyA: 'a',
                       KeyD: 'd', KeyQ: 'q', KeyE: 'e', KeyR: 'r', KeyV: 'v', KeyM: 'm', KeyL: 'l',
                       KeyG: 'g', KeyF: 'f' };
        var ev = new KeyboardEvent(down ? 'keydown' : 'keyup', {
          code: code, key: keyMap[code] || code, bubbles: true, cancelable: true, repeat: !!repeat
        });
        window.dispatchEvent(ev);
      };

      // 6) Forward JS errors to native log (diagnostics only).
      window.addEventListener('error', function (e) {
        post({ type: 'log', message: 'error: ' + (e.message || '') + ' @' + (e.filename || '') + ':' + (e.lineno || '') });
      });
    })();
    """#
}

/// Avoids the retain cycle WKUserContentController -> handler -> view.
final class WeakScriptMessageProxy: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(_ target: WKScriptMessageHandler) { self.target = target }
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(userContentController, didReceive: message)
    }
}
