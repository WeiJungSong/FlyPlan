# X-40 v5.14 模擬器 iOS 版（對齊 SIM v1.3.0）安裝與使用說明

## 一、這是什麼

這是把 Google Drive「飛行計劃/3D模擬器/v5.14」裡的 **x40_v5.14_sim_v1.3.0_offline.html** 原封不動包進 iPhone App 的版本（方案 A：SwiftUI + WKWebView，也就是用 iOS 原生外殼顯示原本的網頁模擬器）。

- 模擬器本體（飛行動力學、CFD、6 自由度運動、STL 機體、HUD/PFD 儀表）**完全沒有修改**。
- 內嵌 HTML 的 SHA-256：f056f3244e7ac14da98a8a1fb872a4802cf9fe5f912ac12245621552236332de
  （與「X-40 v5.14 模擬器 SIM v1.3.0 修正與驗證報告 2026-12-20」記載的 SHA-256 相同）
- 原生外殼只在網頁「外面」加功能，不改網頁檔案內容；不需網路，完全離線執行。

## 二、包含的檔案

| 檔案 | 說明 |
|---|---|
| X40_v5.14_iOS_Sim_v1.3.0_XcodeProject.zip | 完整 Xcode 專案，解壓後雙擊 X40SimulatorIOS.xcodeproj 即可開啟 |
| README_iOS安裝與使用說明.md | 本說明 |

專案內容：

| 路徑 | 用途 |
|---|---|
| X40SimulatorIOS.xcodeproj | Xcode 專案檔（含共用 Scheme「X40SimulatorIOS」） |
| X40SimulatorIOS/X40SimulatorApp.swift | App 進入點（SwiftUI） |
| X40SimulatorIOS/ContentView.swift | 全螢幕畫面、載入失敗時的「重新載入模擬器」按鈕 |
| X40SimulatorIOS/SimulatorWebView.swift | WKWebView 容器、觸控/安全區/音效/震動/手把橋接 |
| X40SimulatorIOS/Resources/x40_v5.14_sim_v1.3.0_offline.html | **原封不動的 v1.3.0 模擬器** |
| X40SimulatorIOS/Info.plist | 方向、隱藏狀態列、全螢幕設定 |
| X40SimulatorIOS/Assets.xcassets | App 圖示與強調色 |

## 三、與 v1.3.0 一致性檢查表

| 項目 | 結果 |
|---|---|
| 內嵌 HTML 與 Drive 上的 v1.3.0 逐位元組相同 | 是（SHA-256 相同，已在 Mac 編譯出的 App 內再次核對） |
| 物理、CFD、6-DoF、地面、風場、模式邏輯 | 未修改 |
| 36 件 STL 網格資料 | 未修改（在 HTML 內） |
| HUD / PFD / 警示 | 未修改 |
| 虛擬雙搖桿（Mode 2）、多點觸控、組裝模式單指旋轉/雙指縮放橫移 | 保留原行為 |
| 鍵盤 W/S、A/D、Q/E、↑/↓、R、L、V、M、F、G | 保留原行為 |
| 原有「重置」「起飛」按鈕與 R 鍵重置 | 保留原行為 |
| 外部網路資源 | 原檔本身零外部依賴，App 也沒有加入任何第三方套件 |

## 四、iOS 原生加強（不改模擬器本身）

| 項目 | 做法 |
|---|---|
| 全螢幕沉浸 | 隱藏狀態列、自動隱藏 Home 指示條、邊緣滑動需滑兩次才觸發系統手勢（避免誤觸） |
| 防止畫面被拖動/縮放 | 關閉網頁回彈與整頁捲動、關閉整頁捏合縮放、關閉長按選單與點擊反白；模擬器自己的雙指縮放鏡頭不受影響 |
| 方向 | 支援橫向左、橫向右與直向（v1.3.0 本身有直向與橫向版面）；iPhone 建議橫向使用，畫面最完整 |
| 動態島 / 圓角安全區 | 讓網頁延伸到全螢幕，並只在頂部列、左右面板、鏡頭工具列、虛擬搖桿加上安全區內距，避免被動態島或圓角遮住 |
| 音效 | 允許不需額外手勢即可播放、內嵌播放；音訊設為「播放」模式，靜音撥桿打開時仍可出聲；第一次觸控後若音效處於暫停會自動恢復 |
| 震動回饋 | 按下按鈕輕震、抓住虛擬搖桿中震、手把按鍵輕震 |
| 藍牙手把（MFi / Xbox / PlayStation） | 透過 iOS GameController 轉成模擬器原本就支援的鍵盤按鍵：左搖桿上下＝油門↑↓、左右＝方向舵 Q/E；右搖桿上下＝俯仰 W/S、左右＝滾轉 A/D；十字鍵同右搖桿；A＝重置(R)、B＝視角(V)、X＝模式(M)、Y＝空中起飛(L)、左肩鍵＝起落架(G)、右肩鍵＝馬達失效(F)。這是數位（全按/不按）對應，與鍵盤相同，不改物理。**尚未用實機手把測試** |
| 載入保護 | 網頁程序若被系統終止會自動重新載入（最多 2 次），仍失敗才顯示「重新載入模擬器」按鈕；只允許載入內建檔案 |
| 系統需求 | iOS 16.0 以上；Bundle ID com.mw.x40simulator；自動簽署，沒有寫死 Team ID |

## 五、編譯驗證結果（MW 的 MacBook Pro）

| 項目 | 結果 |
|---|---|
| Xcode | 27.3（Build 27C47） |
| iOS 模擬器版編譯（generic iOS Simulator） | BUILD SUCCEEDED，0 錯誤，0 個程式碼警告 |
| iPhone 實機版編譯（generic iOS，未簽署） | BUILD SUCCEEDED，0 錯誤 |
| iPhone 模擬器實際執行與截圖 | **未完成**：這台 Mac 的 Xcode 尚未完成「首次啟動元件安裝」，模擬器服務版本過舊（CoreSimulator 1174.9.2，Xcode 需要 1215.3.0），無法啟動 iPhone 模擬器 |
| 網頁層測試（雲端電腦 Chrome，橫向 852×393） | 加入原生橋接後：WebGL 與 HUD 正常、0 個 JS 錯誤；切到飛行、開音效、模擬手把油門鍵（油門 66%）、空中起飛（正常飛行）皆正常 |

## 六、用 Xcode 安裝到 iPhone 16 Pro（USB）

1. 在 Mac 上解壓 X40_v5.14_iOS_Sim_v1.3.0_XcodeProject.zip（或直接開啟 ~/Documents/X40_v5.14_iOS_Sim/X40SimulatorIOS/X40SimulatorIOS.xcodeproj）。
2. 若 Xcode 跳出「安裝額外元件」，請同意並輸入 Mac 密碼（只需一次）。
3. 雙擊 X40SimulatorIOS.xcodeproj 開啟。
4. 左側選 X40SimulatorIOS → 上方 TARGETS 選 X40SimulatorIOS → 「Signing & Capabilities」：
   - 確認勾選 Automatically manage signing。
   - Team 選你的 Apple ID（沒有的話按 Add Account 登入免費 Apple ID 即可）。
   - 若出現 Bundle ID 已被使用，把 com.mw.x40simulator 改成例如 com.mw.x40simulator2。
5. 用傳輸線把 iPhone 16 Pro 接到 Mac，iPhone 上若問「要信任這部電腦嗎？」按「信任」。
6. Xcode 視窗上方的裝置選單，把目標從模擬器改成你的「iPhone」。
7. 按 ▶（Run）編譯並安裝。
8. 第一次開啟若顯示「不受信任的開發者」：iPhone「設定 → 一般 → VPN 與裝置管理」→ 點你的 Apple ID →「信任」。
9. 若提示需要「開發者模式」：iPhone「設定 → 隱私權與安全性 → 開發者模式」打開 → 重新開機 → 再確認。
10. 回到 Xcode 再按一次 ▶。之後可拔掉傳輸線，從 iPhone 主畫面開啟「X-40 模擬器」。

提醒：免費 Apple ID 簽署的 App 有效期 7 天，過期後用 Xcode 再按一次 ▶ 重新安裝即可。

## 七、疑難排解

| 狀況 | 處理 |
|---|---|
| Xcode 說 CoreSimulator out of date / 看不到模擬器 | 開啟 Xcode，依提示完成首次啟動元件安裝（需 Mac 密碼），或在終端機執行 sudo xcodebuild -runFirstLaunch |
| 無法安裝到 iPhone：Developer Mode disabled | 依第六節第 9 步開啟開發者模式 |
| 開啟 App 顯示不受信任的開發者 | 依第六節第 8 步信任憑證 |
| Signing 錯誤 No signing certificate | Signing & Capabilities 的 Team 選你的 Apple ID |
| 沒有聲音 | 點畫面上方「音效: 靜音」切成「開啟」，再觸控一次畫面 |
| 畫面卡住或空白 | 關閉 App 再開；若出現「重新載入模擬器」按鈕就按它 |
| 模擬器內重置 | 用原本的「重置」按鈕或鍵盤 R（接手把時按 A） |
