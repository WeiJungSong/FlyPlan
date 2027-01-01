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
    private var lastSeq: UInt32 = 0
    private var pendingCode = ""
    private var token: UInt64 = 0
    private var localConfirmed = false
    private var remoteConfirmed = false
    private var macSide = false
    private var results: [NWBrowser.Result] = []
    private var lastHandshake = Date.distantPast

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
                DispatchQueue.main.async {
                    if case .failed = st { self?.status = "區域網路無法使用" }
                }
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
        connection?.cancel()
        let code = String(format: "%04d", Int.random(in: 0...9999))
        pendingCode = code
        pairCode = code
        token = UInt64.random(in: 1...UInt64.max)
        localConfirmed = false
        remoteConfirmed = false
        paired = false
        lastSeq = 0
        seq = 0
        remote = nil
        status = "請在兩邊確認代碼 \(code)"
        let c = NWConnection(to: r.endpoint, using: .udp)
        connection = c
        c.stateUpdateHandler = { [weak self] st in
            guard let self else { return }
            if case .ready = st { self.sendPair(); self.receive(c) }
            if case .failed = st { self.drop("連線中斷") }
            if case .cancelled = st, self.connection === c { self.drop("連線中斷") }
        }
        c.start(queue: .main)
    }

    func confirmPair() {
        guard !pendingCode.isEmpty, token != 0 else { return }
        localConfirmed = true
        sendRaw(Data("OK\(pendingCode)".utf8))
        finishPairIfReady()
    }

    func stop() {
        connection?.cancel()
        connection = nil
        paired = false
        pairCode = ""
        pendingCode = ""
        token = 0
        localConfirmed = false
        remoteConfirmed = false
        remote = nil
        lastSeq = 0
        status = "未連線"
    }

    /// iPhone: notice when control packets stop. Both sides: resend PAIR or OK until pairing finishes.
    func tick() {
        resendHandshake()
        guard !macSide, paired else { return }
        if Date().timeIntervalSince(lastPacket) >= 0.4 {
            if remote != nil { remote = nil }
            if status != "連線中斷，已回到螢幕搖桿" { status = "連線中斷，已回到螢幕搖桿" }
        } else if status != "已配對" {
            status = "已配對"
        }
    }

    private func resendHandshake() {
        guard connection != nil, token != 0 else { return }
        guard Date().timeIntervalSince(lastHandshake) >= 0.4 else { return }
        lastHandshake = Date()
        if macSide && !paired { sendPair() }
        // Keep repeating OK after pairing so a lost confirmation still arrives.
        if localConfirmed, !pendingCode.isEmpty { sendRaw(Data("OK\(pendingCode)".utf8)) }
    }

    func send(_ packet: HotasPacket) {
        guard paired, macSide, token != 0, let connection else { return }
        var p = packet
        seq &+= 1
        p.seq = seq
        p.token = token
        connection.send(content: p.encode(), completion: .contentProcessed { _ in })
    }

    private func accept(_ c: NWConnection) {
        if paired && linkAlive {
            c.cancel()
            return
        }
        connection?.cancel()
        connection = c
        paired = false
        localConfirmed = false
        remoteConfirmed = false
        pendingCode = ""
        pairCode = ""
        token = 0
        lastSeq = 0
        remote = nil
        c.stateUpdateHandler = { [weak self] st in
            guard let self else { return }
            if case .ready = st { self.receive(c) }
            if case .failed = st { self.drop("連線中斷") }
        }
        c.start(queue: .main)
    }

    private func sendPair() {
        let hex = String(format: "%016llx", token)
        sendRaw(Data("PAIR\(pendingCode)\(hex)".utf8))
    }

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
            if text.hasPrefix("PAIR"), text.count == 24 {
                let code = String(text.dropFirst(4).prefix(4))
                let hex = String(text.suffix(16))
                guard let value = UInt64(hex, radix: 16), value != 0 else { return }
                DispatchQueue.main.async {
                    let same = self.pendingCode == code && self.token == value
                    self.pendingCode = code
                    self.pairCode = code
                    self.token = value
                    if !same {
                        self.localConfirmed = false
                        self.remoteConfirmed = false
                        self.paired = false
                        self.lastSeq = 0
                        self.remote = nil
                        self.status = "請確認代碼 \(code)"
                    } else if self.localConfirmed {
                        self.finishPairIfReady()
                    }
                }
                return
            }
            if text.hasPrefix("OK"), text.count == 6, String(text.suffix(4)) == pendingCode, !pendingCode.isEmpty {
                DispatchQueue.main.async {
                    if self.paired { return }
                    self.remoteConfirmed = true
                    self.finishPairIfReady()
                }
                return
            }
        }
        guard paired, token != 0, let pkt = HotasPacket.decode(data), pkt.token == token else { return }
        guard Self.newer(pkt.seq, than: lastSeq) else { return }
        DispatchQueue.main.async {
            guard self.paired, pkt.token == self.token, Self.newer(pkt.seq, than: self.lastSeq) else { return }
            self.lastSeq = pkt.seq
            self.remote = pkt
            self.lastPacket = Date()
            self.status = "已配對"
        }
    }

    /// True when `seq` is ahead of `last`, including UInt32 wrap.
    static func newer(_ seq: UInt32, than last: UInt32) -> Bool {
        last == 0 || Int32(bitPattern: seq &- last) > 0
    }

    private func finishPairIfReady() {
        if localConfirmed && remoteConfirmed {
            paired = true
            status = "已配對"
        } else if localConfirmed {
            status = "已確認，等待對方確認"
        } else if remoteConfirmed {
            status = "對方已確認，請確認代碼 \(pendingCode)"
        }
    }

    private func drop(_ text: String) {
        DispatchQueue.main.async {
            self.paired = false
            self.remote = nil
            self.localConfirmed = false
            self.remoteConfirmed = false
            self.status = text
        }
    }
}
