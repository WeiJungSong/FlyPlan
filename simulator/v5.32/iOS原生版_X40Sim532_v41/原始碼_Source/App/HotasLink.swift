// Local-network link: the Mac reads the HOTAS and sends control frames to the iPhone.
// iOS has no public API that can read a generic USB HID joystick such as the T.Flight Hotas NEO.
import Foundation
import Network

final class HotasLink: ObservableObject {
    static let shared = HotasLink()
    static let service = "_x40hotas._udp"

    @Published var status = "未連線"
    @Published var pairCode = ""
    @Published var paired = false
    @Published var peers: [String] = []
    @Published private(set) var remote: HotasPacket?
    private(set) var lastPacket = Date.distantPast

    private var listener: NWListener?
    private var browser: NWBrowser?
    private var connection: NWConnection?
    private var seq: UInt32 = 0
    private var pendingCode = ""
    private var macSide = false
    private var results: [NWBrowser.Result] = []

    var linkAlive: Bool { paired && Date().timeIntervalSince(lastPacket) < 0.4 }

    /// iPhone: advertise and wait for the Mac.
    func startPhone() {
        macSide = false
        guard listener == nil else { return }
        do {
            let l = try NWListener(using: .udp)
            l.service = NWListener.Service(name: "X-40 iPhone", type: HotasLink.service)
            l.newConnectionHandler = { [weak self] c in self?.accept(c) }
            l.stateUpdateHandler = { [weak self] st in
                DispatchQueue.main.async { self?.status = "等待 Mac 連線（\(st)）" }
            }
            l.start(queue: .main)
            listener = l
            status = "等待 Mac 連線"
        } catch {
            status = "無法開啟區域網路"
        }
    }

    /// Mac: look for the iPhone app.
    func startMacBrowse() {
        macSide = true
        guard browser == nil else { return }
        let b = NWBrowser(for: .bonjour(type: HotasLink.service, domain: nil), using: .udp)
        b.browseResultsChangedHandler = { [weak self] found, _ in
            guard let self else { return }
            self.results = Array(found)
            let names = found.compactMap { r -> String? in
                if case let .service(name, _, _, _) = r.endpoint { return name }
                return nil
            }
            DispatchQueue.main.async { self.peers = names; if self.status == "未連線" { self.status = names.isEmpty ? "找不到 iPhone" : "找到 iPhone" } }
        }
        b.start(queue: .main)
        browser = b
    }

    func connect(to name: String) {
        guard let r = results.first(where: {
            if case let .service(n, _, _, _) = $0.endpoint { return n == name }
            return false
        }) else { return }
        let code = String(format: "%04d", Int.random(in: 0...9999))
        pendingCode = code
        pairCode = code
        paired = false
        status = "請在兩邊確認代碼 \(code)"
        let c = NWConnection(to: r.endpoint, using: .udp)
        connection = c
        c.stateUpdateHandler = { [weak self] st in
            if case .ready = st { self?.sendPair(code) ; self?.receive(c) }
        }
        c.start(queue: .main)
    }

    func confirmPair() {
        guard !pendingCode.isEmpty else { return }
        paired = true
        status = "已配對"
        sendRaw(Data("OK\(pendingCode)".utf8))
    }

    func stop() {
        connection?.cancel(); connection = nil
        paired = false; pairCode = ""; status = "未連線"; remote = nil
    }

    func send(_ packet: HotasPacket) {
        guard paired, macSide, let connection else { return }
        var p = packet
        seq &+= 1
        p.seq = seq
        connection.send(content: p.encode(), completion: .contentProcessed { _ in })
    }

    private func accept(_ c: NWConnection) {
        connection?.cancel()
        connection = c
        c.stateUpdateHandler = { [weak self] st in
            if case .ready = st { self?.receive(c) }
        }
        c.start(queue: .main)
    }

    private func sendPair(_ code: String) { sendRaw(Data("PAIR\(code)".utf8)) }

    private func sendRaw(_ data: Data) {
        connection?.send(content: data, completion: .contentProcessed { _ in })
    }

    private func receive(_ c: NWConnection) {
        c.receiveMessage { [weak self] data, _, _, _ in
            guard let self else { return }
            if let data { self.handle(data) }
            if self.connection === c { self.receive(c) }
        }
    }

    private func handle(_ data: Data) {
        if let text = String(data: data, encoding: .utf8) {
            if text.hasPrefix("PAIR"), text.count == 8 {
                let code = String(text.suffix(4))
                DispatchQueue.main.async { self.pendingCode = code; self.pairCode = code; self.status = "請確認代碼 \(code)"; self.paired = false }
                return
            }
            if text.hasPrefix("OK"), text.count == 6, String(text.suffix(4)) == pendingCode {
                DispatchQueue.main.async { self.paired = true; self.status = "已配對" }
                return
            }
        }
        guard let pkt = HotasPacket.decode(data) else { return }
        DispatchQueue.main.async {
            self.remote = pkt
            self.lastPacket = Date()
            if !self.paired { self.paired = true; self.status = "已連線" }
        }
    }
}
