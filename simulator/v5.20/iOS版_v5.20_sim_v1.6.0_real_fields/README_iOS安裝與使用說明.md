# X-40 模擬器 iOS 版（v5.20 ＋ 實景試飛場 ＋ 擬真解體引擎，SIM v1.6.0）安裝與使用說明

製作日期：2026-12-21（台灣時間 UTC+8）  
架構：SwiftUI \+ WKWebView 原生外殼，100% 逐位元組內嵌最新版離線整合模擬器 `x40_v5.20_sim_v1.6.0_real_fields_offline.html`

## 一、版本更新內容（v5.20 / SIM v1.6.0）

本版本以 **X-40 v5.20 驗證基準** 為核心，整合 **實景試飛場（三重遙控飛機場／後村堰遙控飛機場／原預設跑道）** 與 **組裝擬真解體碰撞物理引擎**，完整封裝為 iPhone 原生 App，無須網路即可完全離線執行。

### 飛行物理與飛控升級（對應 v5.20 改進項目 GA–GH）

- **GA（`MIXING_GAIN = 1.0`）**：純俯仰／純滾轉升降副翼完整舵量（`-25° / +20°`），6 m/s 側風起飛 16 組種子 0 墜機（最大坡度 9.3°）。  
- **GB（`YAW2SRV_DAMP = 0.5`）**：實作 ArduPlane 4.7 高通濾波偏航阻尼器與轉彎協調項（`YAW2SRV_RLL = 1.0`），16 m/s 荷蘭滾脈衝尾段振盪從 `0.31°` 抑制至 `0.01°`。  
- **GC／GD（`RLL_RATE_FF = 0.15`、`PTCH2SRV_RMAX_UP/DN = 45°/s`）**：34 m/s 超速全帶桿在 FBWA 模式下過載受限於 `3.12 G`（MANUAL 無限制為 `10.83 G`），避免空中結構過載。  
- **GG（機鼻 C1 雙鉛塊配重 12.27 g）**：有起落架 AUW **1,505.37 g**（`CG y = +0.003 mm`、`SM = 8.22%`、`Ixx/Iyy/Izz = 0.05758 / 0.13151 / 0.18501 kg·m²`）；無起落架 AUW **1,439.37 g**（`SM = 8.09%`）；13.5 m/s 配平舵角 `-6.1°`。  
- **GH（舵角連桿機械優勢 `MA = 1.6` ＋ VLM v2 鉸鏈力矩回吹模型）**：內建 ES08MA II 伺服機一階遲滯與速率限制（`300°/s`、`τ = 0.035 s`）以及 VLM v2 鉸鏈回吹保護，HUD 即時顯示 `過載 n_z` 與 `鉸鏈 SF`。  
- **iOS 原生觸覺回饋升級**：在 `SimulatorWebView.swift` 新增 `UIImpactFeedbackGenerator(style: .heavy)`，墜機解體／起落架斷裂觸發重擊震動、起落架降伏觸發警告震動、失速／超速告警觸發輕擊提示。

## 二、包含檔案與 SHA-256 校驗碼

| 檔案 | 大小 (bytes) | SHA-256 |
| :---- | ----: | :---- |
| `x40_v5.20_sim_v1.6.0_real_fields_offline.html` | 3,608,694 | `044c884449288f334ea4cd7443d73ad89baf41ba345e8cf09d75031fe187bc79` |
| `X40_v5.20_iOS_Sim_v1.6.0_real_fields_XcodeProject.zip` | 2,471,816 | `9422db8b4886cbee61be018d89f1a199422b201424f8d4f4c2f967cd2800e400` |
| `SimulatorWebView.swift`（專案內） | 17,387 | `8083d5468902608bb0b5661415b9be4b4ffcbd48bc81f35105fea11cff844106` |
| `Info.plist`（專案內） | 1,775 | `73f2a4a323fd4341315e3d98e41aa7bbd16c751da9b62825f41e1ecb723cb34d` |
| `project.pbxproj`（專案內） | 9,786 | `ced6fbe371c8c4976b5999eae370a8227c32f5450732d8c96aa4d28e90c7cad9` |

專案包內嵌之 `x40_v5.20_sim_v1.6.0_real_fields_offline.html` 已逐位元組比對，SHA-256 與獨立 HTML 版完全一致。

## 三、安裝到 iPhone 步驟

1. 在 Mac 上下載並解壓縮 `X40_v5.20_iOS_Sim_v1.6.0_real_fields_XcodeProject.zip`。  
2. 雙擊開啟 `X40SimulatorIOS/X40SimulatorIOS.xcodeproj`。  
3. 點選左側專案 → Targets `X40SimulatorIOS` → **Signing & Capabilities** → 勾選 **Automatically manage signing** 並選擇你的 Apple ID Team。  
4. 用傳輸線連接 iPhone，於頂部工具列選擇你的 iPhone，按 **▶ Run（Cmd \+ R）** 即可簽章編譯並安裝。  
5. 首次安裝若手機提示未受信任的開發者，請至 iPhone「設定 → 一般 → VPN 與裝置管理」信任你的 Apple ID。

### 安裝與環境說明

- **App 名稱與版號**：顯示名稱為 **「X-40 v5.20」**、版號 `1.6.0`，Bundle ID 沿用 `com.mw.x40simulator`，安裝時會直接覆蓋先前版本。  
- **編譯環境說明**：本專案包於 Linux 沙盒環境建置並通過 `plistlib`、`.pbxproj` 參照完整性、SHA-256 逐位元組比對與 9 項無頭物理／飛控回歸測試；由於 Linux 環境不具備 macOS `xcodebuild`，未預先產出已簽章 `.ipa`，請於 Mac 使用 Xcode 開啟專案包直接簽章安裝。