# X-40 模擬器 iOS 版（v5.18 rev3 ＋ 實景試飛場整合，SIM v1.4.3）安裝與使用說明

製作日期：2026-12-21（台灣時間 UTC+8）  
架構：SwiftUI + WKWebView 原生外殼，100% 逐位元組內嵌最新版離線整合模擬器 `x40_v5.18rev3_sim_v1.4.3_real_fields_offline.html`

## 一、這是什麼

本版本為 **v5.18 rev3 最新機體／飛行物理模型** 與 **實景試飛場（三重遙控飛機場／後村堰遙控飛機場／原預設跑道）** 的最新整合版（版號 **v1.4.3**），完整封裝為 iPhone 原生 App，不需網路即可完全離線執行。

### 核心整合內容
- **完整保留 v5.18 rev3 更新**：
  - 全機 AUW **1,493 g**（4S1P Molicel P50B 電池包 308 g＋7.63 g 橫向配重）、靜穩定裕度 **SM 7.5%**
  - 雙發正反槳 **左 APC 7×5E（逆時針）／右 APC 7×5EP（順時針）** 反向旋轉抵消反扭力
  - ArduPlane rev3 基準參數（`TKOFF_THR_MAX = 0.62`、`THR_MAX = 83%`、MANUAL 上限 91%、升降舵配平 `-5.4°`）
  - 新增高速警示（`FAST ≥ 24 m/s`、`OVERSPEED ≥ 26 m/s`）
- **完整整合實景試飛場功能**：
  - 預設載入 **三重遙控飛機場**（草地跑道已校正位於公告飛行範圍內，地面待命與起飛不誤報）
  - 即時切換 **三重遙控飛機場／後村堰遙控飛機場／原預設跑道**
  - 可開關 **法定範圍／60 m 限高**（紅色公告邊界牆與 60 公尺限高平面），飛出公告範圍或超過限高時自動觸發警示、重置後自動解除
  - 內嵌 Esri World Imagery 衛星底圖、OSM 地標與地形起伏（純離線、0 外部連線）
- **手機版面重疊修正（v1.4.3）**：
  - 修正手機橫向（852×393）與直向（393×852）下場地切換列、精簡遙測條、`HDG / HOME` 羅盤帶與 HUD 速度／高度帶互蓋問題

## 二、包含檔案與 SHA-256 校驗碼

| 位置 | 檔案 | 大小 (bytes) | SHA-256 |
|---|---|---:|---|
| 上層 `v5.18/` | `x40_v5.18rev3_sim_v1.4.3_real_fields_offline.html` | 3,578,640 | `38fdcd4a970c02b7fd0089a90fd5fdd6dfc95542d74ed9523ab34fb0cbdc1fb5` |
| 本資料夾 | `X40_v5.18rev3_iOS_Sim_v1.4.3_real_fields_XcodeProject.zip` | 2,463,183 | `c8ca51408e6418cd43b4c40116e393b83d3db0ebed5def3903be2813178c8915` |
| 本資料夾 | `README_iOS安裝與使用說明.md` | — | （本說明文件） |
| `原始碼_Source/` | `X40SimulatorApp.swift` | 258 | `376cf3b9218eb84fb0633237f24b234c579dcfe5b24bae617a70af1b666715e0` |
| `原始碼_Source/` | `ContentView.swift` | 3,739 | `78bf8f199341830ce277bf451c3ff57b01dd1d5c08f3cb62b5db0300f1571389` |
| `原始碼_Source/` | `SimulatorWebView.swift` | 17,219 | `022e52c30475295f1aa4cccb542ec7fddc36079168516b605c3346f48ec9863a` |
| `原始碼_Source/` | `Info.plist` | 1,777 | `8b98b642d4021bb068427962a91ac64a864a6d4c1b1ae0c6f5d4d7043be827c5` |
| `原始碼_Source/` | `project.pbxproj` | 9,810 | `960b89a0b90b697f2a856211cc99888a2ad7790e015ef5c2663d742ccc970e83` |
| `原始碼_Source/` | `X40SimulatorIOS.xcscheme` | 2,376 | `35cebe16e5059eec112c4507281e5e2cf636298f34bb9278cd7aa9f52bb1db22` |
| `執行檔_Build/` | `X40SimulatorIOS_v5.18rev3_sim_v1.4.3_real_fields_iOSSimulator.app.zip` | 2,572,479 | `6c35af9692aed53bb3aaa4695c12d1aa02ad4a8c859e7a773cafed7a10f6f3d1` |
| `執行檔_Build/` | `X40SimulatorIOS_v5.18rev3_sim_v1.4.3_real_fields_iOSDevice_unsigned.ipa` | 2,514,739 | `b3ac9be673f724e326255e11457d377ea8cbeae064a95a36fd5d37ea2d9e1da7` |
| `執行檔_Build/` | `X40SimulatorIOS_v5.18rev3_sim_v1.4.3_real_fields_iOSDevice_unsigned.app.zip` | 2,514,467 | `31d4b54020d69b4bee463c99157023bb78257cd4bfbd9d9adb24a6eeb4a97e00` |

> 上述專案包與三份執行檔內嵌之 `x40_v5.18rev3_sim_v1.4.3_real_fields_offline.html` 皆已逐位元組驗證，SHA-256 均為 `38fdcd4a970c02b7fd0089a90fd5fdd6dfc95542d74ed9523ab34fb0cbdc1fb5`。

## 三、安裝到 iPhone 步驟

1. 下載並解壓縮 `X40_v5.18rev3_iOS_Sim_v1.4.3_real_fields_XcodeProject.zip`。
2. 雙擊開啟 `X40SimulatorIOS/X40SimulatorIOS.xcodeproj`（已內含完整共用 Scheme `X40SimulatorIOS`）。
3. 點選左側專案 → Targets `X40SimulatorIOS` → **Signing & Capabilities** → 勾選 **Automatically manage signing** 並選擇你的 Apple ID Team。
4. 用傳輸線連接 iPhone，於頂部工具列選擇你的 iPhone，按 **▶ Run（Cmd + R）** 即可簽章安裝。
5. 首次安裝若手機提示未受信任的開發者，請至 iPhone「設定 → 一般 → VPN 與裝置管理」信任你的 Apple ID。

### 安裝注意事項
- **會覆蓋舊版 App**：本版 App 顯示名稱為 **「X-40 v5.18r3」**、版本號 `1.4.3`，Bundle ID 沿用 `com.mw.x40simulator`，安裝時會直接覆蓋 iPhone 上先前的 X-40 模擬器版本。
- **未簽章執行檔說明**：`執行檔_Build/` 內的 `.ipa` 與 `.app.zip` 為未簽章版本（`CODE_SIGNING_ALLOWED=NO`），無法直接側載至一般未越獄 iPhone，建議透過 Xcode 開啟專案包簽章安裝。
- **未核實項目**：本版本已完成 MacBook Pro（Xcode 27.3）Release 編譯與無頭 Chrome（含 WKWebView 原生橋接腳本）橫／直向驗證；**iPhone 實機操作流暢度與藍牙手把按鍵對應尚未實機測過（未核實）**。
