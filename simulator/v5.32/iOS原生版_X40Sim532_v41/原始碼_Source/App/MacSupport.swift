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
