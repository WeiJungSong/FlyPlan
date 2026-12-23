# X-40 v5.20 原生 iOS 3D 飛行模擬器（SIM v2.0.1 / X40NativeSim）

本專案為專為 iPhone / iPad 打造的 **100% 原生 iOS App**（`SwiftUI` \+ `SceneKit / Metal PBR` \+ `ANSI C99 1000 Hz 物理核心`），完全脫離 `WKWebView` 與瀏覽器引擎，在硬體 GPU 上以原生 Metal PBR 渲染現代 3D 遊戲級貼圖與真實台灣飛場，同時通過 **18/18 全姿態與邊界條件壓力測試** 與 **60/60 指標對比原版 v1.6.4 數值收斂（`|Δ| ≤ 4.70e-7`）**。

## 封裝檔案資訊

- **Xcode 專案壓縮檔**：`X40_v5.20_Native_iOS_Sim_v2.0.1_XcodeProject.zip`（6.17 MB / 6,471,487 bytes）  
- **SHA-256**：`d5744d61f2f1b98cf5e237d62340e9ab8f9468872eed7198b4312cc243bab522`  
- **系統需求**：Xcode 15+、iOS / iPadOS 16.0+（arm64 \+ Metal）

## v2.0.1 嚴格驗證與修正項目（共 9 項）

1. **墜機檢視重設視角不退出檢視模式（`X40PhysicsCore.c/.h`, `SimViewModel.swift`）**：新增 `x40_recenter_crash_orbit()` 供雙擊畫面與「重設檢視視角」按鈕使用，維持 `crashOrbit.active = true` 並將環繞視角平滑回中於殘骸，修正原本誤呼叫 `x40_reset_crash_orbit()` 導致直接跳回追蹤鏡頭的問題。  
2. **4S 電池 0% SOC 低壓斷電保護 LVC（`X40PhysicsCore.c`）**：在 `soc < 1%` 時平滑線性降至 `0%` 切斷馬達佔空比，修正原本電池耗盡至 `0%` 後電壓跌至 `8.24 V` 仍持續推力飛行的失真現象，轉為真實無動力滑翔（`vbus = 9.94 V`、`thrustN = -0.32 N` 螺旋槳風車阻力）。  
3. **無起落架機腹降落 Hunt-Crossley 接觸阻尼修正（`X40PhysicsCore.c`）**：修正無起落架（`gearInstalled = 0`）輕柔機腹觸地（`-0.5 m/s`）時，因線性 Kelvin-Voigt 阻尼在 `pen = 0.1 mm` 瞬間產生階躍衝力導致機鼻誤判解體的問題，改採漸進式 Hunt-Crossley 阻尼與淺仰角機鼻滑行容忍，確保柏油與草地皆可平順機腹降落，同時保留高速俯衝撞擊解體擬真度。  
4. **雙外傾方向舵視覺偏轉正負號修正（`X40MeshLoader.swift`）**：修正 `rudderPivotL/R` 旋轉角度多餘負號，使其與氣動力及原版 `v1.6.4` 完全同向（右舵 \= 尾緣向右偏轉）。  
5. **追蹤鏡頭（Chase）與翼尖鏡頭（Wingtip）大姿態防翻轉（`SceneKitView.swift`）**：Chase 鏡頭改採水平航向穩定偏移向量，執行 360° 筋斗、倒飛（180°）與 ±88.5° 垂直爬升/俯衝時不再倒轉或觸發萬向鎖奇異點；Wingtip 鏡頭補齊機體 `up` 向量；重設跑道、空中起飛與墜機情境時鏡頭立即吸附，消除長距離甩動。  
6. **多點觸控手勢隔離與同時縮放平移（`SceneKitView.swift`）**：分離單指環繞（`lastOrbitPt`）與雙指平移（`lastTruckPt`）追蹤座標，並實作 `UIGestureRecognizerDelegate` 允許雙指平移與捏合縮放同步流暢操作。  
7. **實體手把與觸控虛擬搖桿共存（`SimViewModel.swift`）**：`pollGamepad()` 改為偵測軸位移門檻後才接管對應通道，修正連接 `GCController` 時強行覆寫觸控搖桿並在跑道靜止時誤推 50% 油門的問題。  
8. **虛擬油門搖桿視覺同步（`VirtualSticksView.swift`）**：透過 `throttleSyncToken` 即時同步左搖桿油門旋鈕位置，切換「跑道重設」「空中起飛」「墜機情境」或實體手把推油門時畫面旋鈕不再停留在舊位置。  
9. **墜機測試情境 S1–S4 標籤 1:1 對齊（`ControlPanelsView.swift`）**：將設定面板四個按鈕名稱與 `X40PhysicsCore.c` 實際初始條件完全對應（S1 側傾 38° 翼尖擦地、S2 俯衝 \-35° 機鼻撞擊、S3 高攻角 \+16.5° 尾槳打地、S4 重落地 \-4.2 m/s 折斷起落架）。

## Mac \+ Xcode 安裝至 iPhone / iPad 步驟

1. 解壓縮 `X40_v5.20_Native_iOS_Sim_v2.0.1_XcodeProject.zip`，雙擊開啟 `X40NativeSim/X40NativeSim.xcodeproj`。  
2. 在 Xcode 左側點選 `X40NativeSim` 專案 \-\> **Signing & Capabilities** \-\> 將 **Team** 選為您的 Apple ID（免費個人帳號即可），必要時微調 **Bundle Identifier**（例如 `com.yourname.x40nativesim`）。  
3. 以傳輸線連接 iPhone / iPad，於上方裝置選單選取您的實機，按下 **Run (`Cmd + R`)** 即可編譯並安裝。  
4. 首次安裝後若系統提示「不受信任的開發者」，請至 iPhone **設定 \-\> 一般 \-\> VPN 與裝置管理** 信任您的開發者憑證即可執行。

## 驗證總表（18/18 全姿態壓力測試 \+ 60/60 數值收斂）

- **全姿態與邊界條件壓力測試（`stress_verify_c`, `gcc -O2 -Wall -Wextra -Werror`）**：**18/18 PASS（0 FAIL, 0 WARN）**  
  - 涵蓋：全速域 `11–26 m/s` 有/無起落架配平（`max|‖q‖-1| = 1.11e-16`）、`MANUAL` 360° 筋斗（`pitch = [-90°, +90°]`）、`FBWA` ±88.5° 垂直爬升/俯衝改平、180° 倒飛與 `FBWA / CRUISE` 自動翻正、左右 360° 滾轉對稱性（`1.585 s vs 1.585 s`）、深度失速與尾滑（`AoA = 140.9°` 自然改出至 `24.0 m/s`）、`42 m/s` 高速俯衝拉起（`FBWA 3.58 G`）、左右單發失效、電池 0% SOC LVC 斷電滑翔、無起落架柏油/草地機腹降落（0 墜毀）、`8–10 m/s` 強側風、快速模式切換、S1–S4 與 `40 m/s` 撞擊解體/重置、`x40_recenter_crash_orbit`、左搖桿死區掃描、以及 120 秒（120,000 步）長時間閉迴路巡航穩定度。  
- **C99 原生核心 vs 原版 v1.6.4（JS）數值收斂（`compare_js_vs_c.js`）**：**60/60 PASSED（0 DIFF，最大誤差 `≤ 4.70e-7`）**。