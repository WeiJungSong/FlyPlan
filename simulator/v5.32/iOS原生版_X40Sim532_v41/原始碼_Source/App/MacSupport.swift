// Mac Catalyst helpers: keyboard capture, help overlay, virtual pad. Compiled into the shared App folder; iOS builds keep the empty stubs.
import SwiftUI
import UIKit
import GameController

enum MacPlatform {
    static var on: Bool {
        #if targetEnvironment(macCatalyst)
        true
        #else
        false
        #endif
    }
}

struct KeyHelpOverlay: View {
    @Binding var open: Bool
    var body: some View {
        if open {
            VStack(alignment: .leading, spacing: 8) {
                // panel is hit-tested as a whole so Mac Catalyst mouse clicks reach the close button
                HStack { Text("鍵盤與搖桿").font(.n(16, .bold)); Spacer(); Button { open = false } label: { Image(systemName: "xmark").frame(width: 36, height: 28).contentShape(Rectangle()) }.buttonStyle(.plain) }
                Text("飛行").font(.n(13, .semibold)).foregroundStyle(Color.ac)
                row("W / S", "俯仰：W 拉桿機頭抬起，S 推桿機頭低下")
                row("A / D", "滾轉：A 左滾，D 右滾")
                row("Q / E", "方向：Q 左偏航，E 右偏航")
                row("Shift 或 R", "加油門")
                row("Ctrl 或 F", "收油門")
                row("空白鍵", "解鎖／上鎖")
                row("1 / 2 / 3", "FBWA 自穩／自動起飛／手動 MANUAL")
                row("4 / 5", "返航 RTL／自動降落")
                row("C", "切換視角"); row("Tab", "空域顯示"); row("M", "地圖"); row("Z 按住", "放大"); row("B 按住", "煞車")
                row("Esc 或 P", "暫停"); row("H", "顯示或收起這張說明")
                Text("重播").font(.n(13, .semibold)).foregroundStyle(Color.ac)
                row("空白鍵", "播放／暫停"); row("← / →", "倒轉／快轉"); row("[ / ]", "減慢／加快")
                Text("機庫與組裝").font(.n(13, .semibold)).foregroundStyle(Color.ac)
                row("滑鼠拖曳", "旋轉；滾輪縮放；選單用滑鼠點")
                row("方向鍵", "轉視角"); row("+ / −", "縮放"); row("Enter", "開始飛行（機庫）")
                row(". / ,", "組裝教學下一步／上一步")
                Text("搖桿預設 Mode 2：左桿油門＋方向，右桿升降＋副翼。可在「操控」改 Mode 1、死區、曲線、反向與按鍵。").font(.n(11, .regular)).foregroundStyle(.white.opacity(0.7)).fixedSize(horizontal: false, vertical: true)
            }.padding(16).frame(width: 420).background(Color.panel.opacity(0.96), in: RoundedRectangle(cornerRadius: 16)).foregroundStyle(.white).contentShape(RoundedRectangle(cornerRadius: 16)).allowsHitTesting(true)
        }
    }
    private func row(_ k: String, _ t: String) -> some View { HStack(alignment: .top, spacing: 10) { Text(k).font(.n(12, .semibold)).foregroundStyle(Color.ac).frame(width: 92, alignment: .leading); Text(t).font(.n(12, .regular)); Spacer(minLength: 0) } }
}

struct VirtualPadPanel: View {
    @ObservedObject var game: Game
    var body: some View {
        if game.set.virtualPad || ProcessInfo.processInfo.environment["X40_VIRTUAL_PAD"] == "1" {
            VStack(alignment: .leading, spacing: 6) {
                Text("虛擬搖桿（測試）").font(.n(12, .bold))
                Slide(t: "左 X 方向", v: bind(\.lx), r: -1...1, step: 0.05) { String(format: "%.2f", $0) }
                Slide(t: "左 Y 油門", v: bind(\.ly), r: -1...1, step: 0.05) { String(format: "%.2f", $0) }
                Slide(t: "右 X 副翼", v: bind(\.rx), r: -1...1, step: 0.05) { String(format: "%.2f", $0) }
                Slide(t: "右 Y 升降", v: bind(\.ry), r: -1...1, step: 0.05) { String(format: "%.2f", $0) }
                HStack { tog("A 解鎖", \.a); tog("B 手動", \.b); tog("X 視角", \.x); tog("選單暫停", \.menu) }
            }.padding(10).frame(width: 280).background(Color.panel, in: RoundedRectangle(cornerRadius: 12))
        }
    }
    private func bind(_ k: WritableKeyPath<PadSample, Float>) -> Binding<Float> {
        Binding(get: { game.input.virtualPad?[keyPath: k] ?? 0 }, set: { v in game.input.useVirtualPad = true; var p = game.input.virtualPad ?? PadSample(); p[keyPath: k] = v; game.input.virtualPad = p })
    }
    private func tog(_ t: String, _ k: WritableKeyPath<PadSample, Bool>) -> some View {
        Text(t).font(.n(11, .semibold)).padding(.horizontal, 8).padding(.vertical, 5).background(Color.white.opacity(0.12), in: Capsule()).gesture(DragGesture(minimumDistance: 0).onChanged { _ in setPad(k, true) }.onEnded { _ in setPad(k, false) })
    }
    private func setPad(_ k: WritableKeyPath<PadSample, Bool>, _ v: Bool) { game.input.useVirtualPad = true; var p = game.input.virtualPad ?? PadSample(); p[keyPath: k] = v; game.input.virtualPad = p }
}

/// HOTAS monitor, axis assignment, calibration, and the Mac-to-iPhone link.
struct HotasPanel: View {
    @ObservedObject var stick = HidStick.shared
    @ObservedObject var link = HotasLink.shared
    var body: some View {
        Head(t: "飛行搖桿", s: MacPlatform.on ? "T.Flight Hotas NEO 有 2800 和 2801 兩種模式，GameController 讀不到，Mac 依報告描述直接讀。2027-01-01 在 2800 實測：往後拉機頭抬起，往右滾轉，順時針扭轉是右偏航，油門桿往前是滿油門。2801 沿用同一組反向，還沒有再測。" : "iPhone 不能直接讀這支 USB 搖桿。請在 Mac 上打開模擬器，配對後由 Mac 把操作傳過來。連線中斷時會回到螢幕搖桿。")
        if MacPlatform.on {
            Text(stick.hidStatus).font(.n(12)).foregroundStyle(stick.connected ? Color.ok : .white.opacity(0.7))
            if !stick.modeLabel.isEmpty { Text("偵測到 \(stick.modeLabel)").font(.n(12)).foregroundStyle(.white.opacity(0.75)) }
            ForEach(HidAxis.allCases, id: \.self) { ax in
                let v = stick.sample.raw[ax] ?? 0
                HStack { Text(ax.title).font(.n(12, .semibold)).frame(width: 28, alignment: .leading); ProgressView(value: Double(v)).tint(.ac); Text(String(format: "%.2f", v)).font(.n(11)).frame(width: 36, alignment: .trailing) }
                HStack {
                    Picker("", selection: assign(ax)) { ForEach(FlightChannel.allCases, id: \.self) { Text($0.title).tag($0) } }.pickerStyle(.menu)
                    Toggle("反向", isOn: invert(ax)).font(.n(12)).tint(.ac)
                }
            }
            Text("按鈕 " + stick.sample.buttons.enumerated().compactMap { $0.element ? "\($0.offset + 1)" : nil }.joined(separator: " ")).font(.n(11)).foregroundStyle(.white.opacity(0.75))
            Text(stick.sample.hat < 0 ? "苦力帽：中" : "苦力帽：\(stick.sample.hat)").font(.n(11)).foregroundStyle(.white.opacity(0.75))
            Text(String(format: "油門桿 %.0f%%", HidReport.channel(stick.sample, stick.profile, .throttle) * 100)).font(.n(12, .semibold)).foregroundStyle(Color.ac)
            Slide(t: "這支搖桿的死區", v: $stick.profile.deadzone, r: 0...0.25, step: 0.005) { String(format: "%.1f%%", $0 * 100) }
                .onChange(of: stick.profile.deadzone) { _, _ in stick.saveProfile() }
            if stick.calibrating {
                Text("校正中：把每一軸推到兩端，再把搖桿放回中間，然後按完成。沒推過的軸會保留原本的校正。").font(.n(12)).foregroundStyle(Color.warn)
                Button("完成校正") { stick.finishCalibration() }.font(.n(13, .semibold))
            } else {
                Button("開始校正") { stick.beginCalibration() }.font(.n(13, .semibold))
                Button("把目前位置當作中點") { stick.captureCenter() }.font(.n(13))
            }
            Button("尋找 iPhone") { link.startMacBrowse() }.font(.n(13, .semibold))
            ForEach(link.peers, id: \.self) { name in Button("連到 \(name)") { link.connect(to: name) }.font(.n(12)) }
        } else {
            Button("等待 Mac 傳來搖桿") { link.startPhone() }.font(.n(13, .semibold))
            if let p = link.remote {
                Text(String(format: "副翼 %.2f  升降 %.2f  方向 %.2f  油門 %.2f", p.roll, p.pitch, p.yaw, p.throttle)).font(.n(12))
            }
        }
        if !link.pairCode.isEmpty { Text("配對代碼 \(link.pairCode)").font(.n(16, .bold)).foregroundStyle(Color.ac) }
        if !link.pairCode.isEmpty && !link.paired { Button("確認配對") { link.confirmPair() }.font(.n(13, .semibold)) }
        if link.paired || !link.pairCode.isEmpty { Button("中斷連線") { link.stop() }.font(.n(13)) }
        Text(link.status).font(.n(12)).foregroundStyle(.white.opacity(0.75))
        Text("2027-01-01 實測：按鈕 1 是扳機，預設解鎖／上鎖。搖桿頭由左到右是 2、4、3。油門座由上到下、由左到右是 5、6、7、8、9。底座由左到右是 13、14。10、11、12、15 這次沒有出現。目前 2 視角、3 暫停、4 返航、5 切換模式。上鎖時 HUD 的「油門」是馬達輸出，會停在 0；請看「油門桿」。").font(.n(11)).foregroundStyle(.white.opacity(0.65)).fixedSize(horizontal: false, vertical: true)
    }
    private func assign(_ ax: HidAxis) -> Binding<FlightChannel> {
        Binding(get: { stick.profile.assign[ax] ?? FlightChannel.none }, set: { stick.assign(ax, $0) })
    }
    private func invert(_ ax: HidAxis) -> Binding<Bool> {
        Binding(get: { stick.profile.invert[ax] ?? false }, set: { stick.profile.invert[ax] = $0; stick.saveProfile() })
    }
}
