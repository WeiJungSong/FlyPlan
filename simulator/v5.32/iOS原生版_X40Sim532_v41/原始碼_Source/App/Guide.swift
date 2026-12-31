// Plain-language help: names of the modes, why the autopilot changed the mode, what to do next, and the glossary.
import SwiftUI

enum Guide {
    static func modeName(_ m: String) -> String { ["RTL": "返航 RTL", "Autoland": "自動降落 AUTOLAND", "Takeoff": "自動起飛 TAKEOFF", "FBWA": "自穩 FBWA", "FBWB": "定高 FBWB", "Manual": "手動 MANUAL", "MANUAL": "手動 MANUAL", "Cruise": "巡航 CRUISE", "CRUISE": "巡航 CRUISE"][m] ?? m }
    static func spoken(_ m: String) -> String { ["RTL": "返航，在起飛點上空盤旋", "Autoland": "自動降落", "Takeoff": "自動起飛", "FBWA": "自穩模式", "FBWB": "定高模式", "Manual": "手動模式", "MANUAL": "手動模式", "Cruise": "巡航", "CRUISE": "巡航"][m] ?? m }
    /// reasons that are not a switch of the pilot (ArduPlane ModeReason)
    static func cause(_ r: Int) -> String { [3: "遙控失聯", 4: "電量過低", 6: "定位異常", 10: "碰到電子圍籬"][r] ?? "" }
    /// messages of the autopilot in plain Chinese; nil = not worth showing
    static func message(_ s: String) -> String? { if s.hasPrefix("Beginning") || s.contains("ence breached") || s.contains("ence in ") || s.contains("fences in") { return nil }; let T: [(String, String)] = [("hrottle", "不能解鎖：油門要先拉到底"), ("Must already be flying", "要在空中才能用自動降落"), ("initial direction not set", "還沒記到起飛方向，不能自動降落"), ("GPS", "GPS 還沒準備好"), ("EKF", "定位計算還沒準備好"), ("AHRS", "姿態計算還沒準備好"), ("Compass", "羅盤異常"), ("mag field", "磁場讀值不對，離開金屬或等羅盤穩定"), ("Airspeed", "空速計異常"), ("Battery", "電池電量或電壓過低"), ("Radio", "遙控訊號異常"), ("RC ", "遙控訊號異常"), ("Fence", "目前位置在電子圍籬外")]; let arm = s.hasPrefix("Arm") || s.hasPrefix("PreArm"); for (k, v) in T where s.contains(k) { return arm && !v.hasPrefix("不能解鎖") ? "不能解鎖：" + v : v }; return s }
    struct Card { var title = "", text = ""; var land = false, take = false }
    static func card(_ h: HudData) -> Card? {
        let why = cause(h.reason); let pre = why.isEmpty ? "" : why + "。"
        switch h.mode {
        case "RTL": return Card(title: "返航 RTL", text: pre + "在起飛點上空 31 m 盤旋，不會自己降落", land: true, take: true)
        case "Autoland": return Card(title: "自動降落", text: h.onGround ? "已落地，停穩 5 秒後自動上鎖" : h.landStage == 4 ? "進場中，搖桿放開" : pre + "繞到進場點並降到 24 m，搖桿放開", take: !h.onGround)
        case "Takeoff": return Card(title: "自動起飛", text: h.onGround ? "馬達會自己加速，搖桿放開" : "到 30 m 盤旋等你，油門先推到一半", take: !h.onGround)
        case "FBWB": return Card(title: "定高 FBWB", text: pre + "保持高度與水平，3 秒後還沒恢復就自動降落")
        default: if !h.armed && h.onGround { return Card(title: "馬達上鎖", text: "按「解鎖」後推油門，14 m/s 輕拉升降桿離地。也可以按「起飛」交給飛控") }; if h.armed && h.onGround && h.v < 6 { return Card(title: "已解鎖", text: "推油門起飛，或按「起飛」交給飛控") }; return nil } }
    static let terms: [(String, [(String, String)])] = [
        ("飛行模式", [
            ("FBWA 自穩", "搖桿控制坡度與俯仰角度，放開就回到水平。飛控擋住過大的角度，但油門要自己管，太慢一樣會失速。平常都用這個。"),
            ("MANUAL 手動", "搖桿直接動舵面，飛控完全不幫忙。只在飛控或感測器出問題時用。"),
            ("TAKEOFF 自動起飛", "飛控自己加油門、抬頭、爬到 30 m，然後在前方盤旋，等你切回 FBWA 接手。"),
            ("CRUISE 巡航", "放開搖桿就維持航向、高度與空速，適合直線飛行。"),
            ("RTL 返航", "Return To Launch。飛回起飛點，在 31 m 高度繞半徑 60 m 的圈。它只會盤旋，不會降落。"),
            ("AUTOLAND 自動降落", "先繞到起飛點後方 160 m、降到 24 m，再沿起飛時的方向下降、拉平、落地，停穩 5 秒後上鎖。前方要有 130 m、後方 100 m、左右各 40 m 淨空。"),
            ("FBWB 定高", "失聯的前 3 秒用這個模式，保持高度與水平。"),
            ("ARM 解鎖／DISARM 上鎖", "解鎖後馬達才會轉。上鎖後推油門沒有作用。")]),
        ("保護機制", [
            ("電子圍籬 Fence", "飛控裡的安全範圍：離起飛點 180 m、高度 41 m。和實機一樣只警告、不切模式：離起飛點 150 m（飛得快時會提早）喊「圍籬，折返」，高度 36 m 喊「太高，下降」。3 秒內折返就不會超出 300 m 目視圈。「操控」頁可以改成自動返航。FBWA 起飛後一直全油門直飛，大約 11 秒就會碰到。它不等於合法空域，合法範圍看畫面上方那一條。"),
            ("SE 煞車", "落地後按住，兩顆馬達反轉把飛機拉停。離地超過 30 公分，或油門沒有收到底時不會作用，由高度感測器和遙控器程式一起把關。"),
            ("失聯保護 Failsafe", "收不到遙控訊號 3 秒，飛控自動降落。"),
            ("低電量保護", "靜止電壓降到 13.8 V 以下 10 秒，飛控自動降落。「操控」頁可以關掉。")]),
        ("遙控器開關", [
            ("SA", "解鎖與上鎖。"), ("SB", "FBWA、TAKEOFF、CRUISE 三段。"), ("SC", "關、RTL、AUTOLAND 三段。"), ("SD", "往下是 MANUAL，撥回就回到 SB 的模式。"), ("S1", "旋鈕。轉到最右改用 GPS 高度。")]),
        ("儀表", [
            ("空速 IAS", "飛機相對空氣的速度，決定會不會失速。單位 m/s，乘 3.6 是 km/h。"), ("地速 GS", "相對地面的速度。順風時大於空速，逆風時小於空速。"), ("升降率", "每秒上升或下降幾公尺。"),
            ("迎角 α", "機翼與氣流的夾角。這架在 14° 左右開始失速。"), ("G 值", "機翼承受的負載。平飛是 1 G，60° 坡度轉彎是 2 G，失速速度會變成 1.4 倍。"),
            ("失速", "機翼氣流分離、升力突然不足。推桿讓機頭下去，同時加油門。"), ("超速", "超過 28 m/s 時舵面連桿的安全餘裕不夠，可能顫振。收油門，慢慢拉平。"),
            ("航跡符號", "跟隨視角 HUD 上的小圓圈，指出飛機實際往哪裡飛。"), ("限高", "這個位置依法可以飛的最高高度，離地計算。")]),
        ("通訊與感測器", [
            ("OSD", "疊在 FPV 影像上的飛行資料，由飛控產生。"), ("LQ", "遙控訊號品質，100% 最好，低於 50% 就該往回飛。"), ("ELRS", "這架用的遙控連線系統。"), ("GPS SAT", "收到的衛星數，少於 6 顆不要用返航與自動降落。"),
            ("EKF", "飛控把各種感測器合成姿態與位置的計算。回到起點後要重新校正幾秒。"), ("空速管 Pitot", "機頭那根細管，量空速。堵住時讀數會卡住不變。"), ("TECS", "飛控用油門與俯仰同時管理速度與高度的方法。"), ("AutoTune", "在 FBWA 中讓飛控自己調整反應快慢。")]),
        ("機體", [
            ("升降副翼 Elevon", "機翼後緣的舵面，同時負責俯仰與滾轉。每側兩片，各有一顆舵機。"), ("LW-PLA", "會發泡的輕量列印材料，輕但脆，撞擊時容易整片裂開。氣溫 45 °C 時只剩大約 75% 的強度，不要曬太陽或留在車裡。"), ("薄殼", "機身和機翼是空心的：外皮 0.38 或 0.45 mm，裡面有列印的肋，沒有填充。力量主要由外皮承受。"), ("機殼受力", "外皮現在用掉幾成強度。67% 以內是平常飛行，88% 以上不應該出現，100% 開始有裂痕。暫停選單的「機況」可以看是哪一塊。"), ("碳管", "穿過機翼的主樑與後樑，把左右機翼串起來。薄殼機體的彎矩大多由外皮承受，碳管用不到強度的兩成。"), ("鋼線永久彎曲", "主輪鋼線 4.0 mm，單輪 118 N 以下會彈回來；更重就會彎掉，162 N 大約彎 1.8 mm，200 N 折倒。它比機殼先壞，是故意的，彎了換一支。"), ("鼻輪彈性轉向", "轉向連桿中間有一個 U 形彎。鼻輪被側推時它先彎，伺服機的齒輪就不會壞。"), ("重心 CG", "太後面會不穩，太前面會拉不起來。")]),
        ("空域", [
            ("禁航區", "紅色區域，沒有核准不能飛。"), ("VLOS 視距內", "飛機要一直在自己看得到的範圍。"), ("推估", "公告沒有座標、由中心線距離推算的範圍。實飛前以民航局 Drone Map 為準。")])]
}
struct GlossaryView: View { @EnvironmentObject var game: Game; @State private var q = ""; @FocusState private var focused: Bool
    var body: some View { VStack(alignment: .leading, spacing: 10) { HStack(spacing: 7) { Image(systemName: "magnifyingglass").font(.system(size: 12)); TextField("找名詞，例如 RTL", text: $q).font(.n(13)).textFieldStyle(.plain).autocorrectionDisabled().focused($focused).onChange(of: focused) { _, v in game.typing = v }.onDisappear { game.typing = false } }.padding(.horizontal, 10).padding(.vertical, 7).background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
        ForEach(Guide.terms, id: \.0) { g in let l = g.1.filter { q.isEmpty || $0.0.localizedCaseInsensitiveContains(q) || $0.1.localizedCaseInsensitiveContains(q) }; if !l.isEmpty { Text(g.0).font(.n(14, .semibold)).foregroundStyle(Color.ac).padding(.top, 4); ForEach(l, id: \.0) { t in VStack(alignment: .leading, spacing: 2) { Text(t.0).font(.n(13, .semibold)); Text(t.1).font(.n(12, .regular)).foregroundStyle(.white.opacity(0.75)).fixedSize(horizontal: false, vertical: true) } } } } } } }
