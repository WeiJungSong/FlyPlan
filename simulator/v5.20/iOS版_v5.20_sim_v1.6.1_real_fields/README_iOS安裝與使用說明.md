# X-40 模擬器 iOS 版（v5.20 ＋ 實景試飛場 ＋ 擬真解體引擎，SIM v1.6.1）安裝與使用說明

製作日期：2026-12-21（台灣時間 UTC+8）  
架構：SwiftUI \+ WKWebView 原生外殼，100% 逐位元組內嵌最新版離線整合模擬器 `x40_v5.20_sim_v1.6.1_real_fields_offline.html`

## 一、版本更新內容（v5.20 / SIM v1.6.1）

### v1.6.1 新增：墜機後 360° 自由環繞殘骸檢視鏡頭

- **自動切換**：墜機觸發時自動由當下鏡頭位置平滑銜接至自由環繞鏡頭（若原本為 FPV O4 或翼尖近距視角，會自動拉遠至約 `3.0 m` 方便看清全機殘骸）。  
- **手勢與鍵鼠操作**：  
  - **iPhone／手機**：墜機後自動隱藏雙虛擬搖桿，全螢幕皆可單指拖曳 360° 旋轉、雙指捏合縮放（`0.55–16.0 m`）、雙指平移檢視散落零件；右下角自動顯示鏡頭工具列（`旋轉 / 橫移 / + / − / 歸位`）。  
  - **電腦**：左鍵拖曳旋轉、右鍵或 `Shift + 左鍵` 橫移、滾輪縮放。  
- **防穿地與乾淨重置**：仰角限制於 `[0.08, 1.48] rad`、鏡頭最低高度 `≥ 0.18 m` 避免穿入地面；按 `R` 重置跑道、點 `L` 空中起飛或切換回組裝模式時，自動關閉殘骸檢視並恢復虛擬搖桿。

### 飛行物理與飛控核心（對應 v5.20 改進項目 GA–GH）

- **GA（`MIXING_GAIN = 1.0`）**：純俯仰／純滾轉升降副翼完整舵量（`-25° / +20°`），6 m/s 側風起飛 16 組種子 0 墜機（最大坡度 9.3°）。  
- **GB（`YAW2SRV_DAMP = 0.5`）**：ArduPlane 4.7 高通濾波偏航阻尼器與轉彎協調項（`YAW2SRV_RLL = 1.0`），16 m/s 荷蘭滾脈衝尾段振盪從 `0.31°` 抑制至 `0.01°`。  
- **GC／GD（`RLL_RATE_FF = 0.15`、`PTCH2SRV_RMAX_UP/DN = 45°/s`）**：34 m/s 超速全帶桿在 FBWA 模式下過載受限於 `3.12 G`（MANUAL 無限制為 `10.83 G`）。  
- **GG（機鼻 C1 雙鉛塊配重 12.27 g）**：有起落架 AUW **1,505.37 g**（`CG y = +0.003 mm`、`SM = 8.22%`）；無起落架 AUW **1,439.37 g**（`SM = 8.09%`）；13.5 m/s 配平舵角 `-6.1°`。  
- **GH（連桿 `MA = 1.6` ＋ VLM v2 鉸鏈力矩回吹模型）**：內建 ES08MA II 伺服機一階遲滯與速率限制（`300°/s`、`τ = 0.035 s`）以及 VLM v2 鉸鏈回吹保護，HUD 即時顯示 `過載 n_z` 與 `鉸鏈 SF`。  
- **iOS 原生觸覺回饋**：墜機解體／起落架斷裂觸發重擊震動、起落架降伏觸發警告震動、失速／超速告警觸發輕擊提示。

## 二、包含檔案與 SHA-256 校驗碼

| 檔案 | 大小 (bytes) | SHA-256 |
| :---- | ----: | :---- |
| `x40_v5.20_sim_v1.6.1_real_fields_offline.html` | 3,613,711 | `8120eb3a216cfa59e4fb98d07e9f73a14e291a56d70743ae7dcea641e8427d1c` |
| `X40_v5.20_iOS_Sim_v1.6.1_real_fields_XcodeProject.zip` | 2,472,198 | `050cbb01ba7463faa5189cdb80e9cbc1b5ccd0cb7476502495c1e755a977d16a` |
| `SimulatorWebView.swift`（專案內） | 17,387 | `7e93bb0a1afd6ce9156a5bc665af8134b7a62a7f3af4497705c3101323c0866e` |
| `Info.plist`（專案內） | 1,775 | `73f2a4a323fd4341315e3d98e41aa7bbd16c751da9b62825f41e1ecb723cb34d` |
| `project.pbxproj`（專案內） | 9,786 | `66c97c3775184a04c39b2b275c587caf9ba676b4686c614dca42df7cb075000c` |

專案包內嵌之 `x40_v5.20_sim_v1.6.1_real_fields_offline.html` 已逐位元組比對，SHA-256 與獨立 HTML 版完全一致。

## 三、安裝到 iPhone 步驟

1. 在 Mac 上下載並解壓縮 `X40_v5.20_iOS_Sim_v1.6.1_real_fields_XcodeProject.zip`。  
2. 雙擊開啟 `X40SimulatorIOS/X40SimulatorIOS.xcodeproj`。  
3. 點選左側專案 → Targets `X40SimulatorIOS` → **Signing & Capabilities** → 勾選 **Automatically manage signing** 並選擇你的 Apple ID Team。  
4. 用傳輸線連接 iPhone，於頂部工具列選擇你的 iPhone，按 **▶ Run（Cmd \+ R）** 即可簽章編譯並安裝。  
5. 首次安裝若手機提示未受信任的開發者，請至 iPhone「設定 → 一般 → VPN 與裝置管理」信任你的 Apple ID。

### 安裝與環境說明

- **App 名稱與版號**：顯示名稱為 **「X-40 v5.20」**、版號 `1.6.1`，Bundle ID 沿用 `com.mw.x40simulator`，安裝時會直接覆蓋先前版本。  
- **編譯環境說明**：本專案包於 Linux 沙盒環境建置並通過 `plistlib`、`.pbxproj` 參照完整性、SHA-256 逐位元組比對與 10 項無頭物理／飛控／墜機檢視鏡頭回歸測試；請於 Mac 使用 Xcode 開啟專案包直接簽章安裝。