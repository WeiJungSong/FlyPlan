# X-40 v5.18 rev3 模擬器 iOS 版（對齊 SIM v1.4.1）安裝與使用說明

製作日期：2026-12-21（台灣時間）　架構：完全沿用 v5.14 iOS 版（iOS版_sim_v1.3.0，XcodeProject_r2）

## 一、這是什麼

這是把 Google Drive「飛行計劃/3D模擬器/v5.18」裡的 **x40_v5.18rev3_sim_v1.4.1_offline.html** 原封不動包進 iPhone App 的版本（方案 A：SwiftUI + WKWebView，也就是用 iOS 原生外殼顯示原本的網頁模擬器）。

- 來源檔：x40_v5.18rev3_sim_v1.4.1_offline.html
  https://drive.google.com/file/d/1eZCIlA9KAj6m5eFTzRah2F9uFRXaE09I/view?usp=drivesdk
- 檔案大小：489,790 bytes
- HTML 內標示版本：標題「X-40 v5.18 rev3 全 3D 擬真組裝與 CFD 飛行模擬器 (SIM v1.4.1)」
- 模擬器本體（飛行動力學、CFD、6 自由度運動、STL 機體、HUD/PFD 儀表）**完全沒有修改**。
- 內嵌 HTML 的 SHA-256：`3b2b8b8f87da52977d1d616edc7af824af92f1807090e0419b5d9cdfe4b3b979`
- 原生外殼只在網頁「外面」加功能，不改網頁檔案內容；不需網路，完全離線執行。

## 二、包含的檔案

| 位置 | 檔案 | 說明 |
|---|---|---|
| 本資料夾 | X40_v5.18rev3_iOS_Sim_v1.4.1_XcodeProject.zip | 完整 Xcode 專案，解壓後雙擊 X40SimulatorIOS.xcodeproj 即可開啟 |
| 本資料夾 | README_iOS安裝與使用說明.md | 本說明 |
| 原始碼_Source/ | X40SimulatorApp.swift、ContentView.swift、SimulatorWebView.swift、Info.plist、project.pbxproj、X40SimulatorIOS.xcscheme | 原生外殼原始碼與專案設定 |
| 執行檔_Build/ | X40SimulatorIOS_v5.18rev3_sim_v1.4.1_iOSSimulator.app.zip | iOS 模擬器（Mac 上的 iPhone 模擬器）用的 App |
| 執行檔_Build/ | X40SimulatorIOS_v5.18rev3_sim_v1.4.1_iOSDevice_unsigned.ipa | iPhone 實機用的未簽章 App（需用 Xcode 或重新簽章工具簽章後才能安裝） |
| 執行檔_Build/ | X40SimulatorIOS_v5.18rev3_sim_v1.4.1_iOSDevice_unsigned.app.zip | 同上，.app 形式 |

Xcode 專案內容：

| 路徑 | 用途 |
|---|---|
| X40SimulatorIOS.xcodeproj | Xcode 專案檔（含共用 Scheme「X40SimulatorIOS」） |
| X40SimulatorIOS/X40SimulatorApp.swift | App 進入點（SwiftUI） |
| X40SimulatorIOS/ContentView.swift | 全螢幕畫面、載入失敗時的「重新載入模擬器」按鈕 |
| X40SimulatorIOS/SimulatorWebView.swift | WKWebView 容器、觸控/安全區/音效/震動/手把橋接 |
| X40SimulatorIOS/Resources/x40_v5.18rev3_sim_v1.4.1_offline.html | **原封不動的 v5.18 rev3 SIM v1.4.1 模擬器** |
| X40SimulatorIOS/Info.plist | 方向、隱藏狀態列、全螢幕設定；顯示名稱「X-40 v5.18r3」 |
| X40SimulatorIOS/Assets.xcassets | App 圖示與強調色 |

## 三、與 v5.14 iOS 版相比改了什麼

| 項目 | v5.14 iOS 版（r2） | 本版 |
|---|---|---|
| 內嵌模擬器 | x40_v5.14_sim_v1.3.0_offline.html | x40_v5.18rev3_sim_v1.4.1_offline.html |
| App 顯示名稱 | X-40 模擬器 | X-40 v5.18r3 |
| 版本號（MARKETING_VERSION） | 1.3.0 | 1.4.1（對應 SIM v1.4.1） |
| Bundle ID | com.mw.x40simulator | com.mw.x40simulator（相同） |
| 原生外殼程式碼 | — | 只改載入的檔名常數與註解，其餘完全相同 |

注意：Bundle ID 與 v5.14 iOS 版相同，安裝本版會**取代**先前裝在 iPhone 上的 v5.14 iOS 版。若想兩版並存，請在 Xcode 把 Bundle ID 改成例如 com.mw.x40simulator.v518rev3。

## 四、驗證結果

| 項目 | 結果 | 標記 |
|---|---|---|
| 內嵌 HTML 與 Drive 來源檔逐位元組相同 | 是（SHA-256 相同；專案內、Simulator 版 App 內、實機版 .app 與 .ipa 內皆再次核對） | 即時 |
| Xcode | 27.3（Build 27C47），MW 的 MacBook Pro | 即時 |
| iOS 模擬器版編譯（generic iOS Simulator，Release） | BUILD SUCCEEDED，0 錯誤，0 警告 | 即時 |
| iPhone 實機版編譯（generic iOS，Release，CODE_SIGNING_ALLOWED=NO） | BUILD SUCCEEDED，0 錯誤（僅工具提示：無 AppIntents 相依，略過中繼資料擷取） | 即時 |
| Scheme 檢查 | X40SimulatorIOS 被 xcodebuild 辨識；X40SimulatorIOS.xcscheme XML 解析通過；LaunchAction 與 ProfileAction 都有 BuildableProductRunnable（runnableDebuggingMode="0"）指向 X40SimulatorIOS.app | 即時 |
| 網頁層測試（雲端電腦 Chrome，注入相同原生橋接腳本，橫向 852×393、直向 393×852） | 0 個 JS 錯誤、0 個外部網路請求；切到「CFD 擬真飛行」按 TAKEOFF 正常起飛（IAS 約 21 m/s）；安全區 viewport-fit=cover 已套用 | 即時（網頁層） |
| iPhone 模擬器實際執行 | 未執行 | 未核實 |
| 實機 iPhone 安裝與執行 | 尚未測試 | 未核實 |
| 藍牙手把 | 沿用舊版對應，尚未用實機手把測試 | 未核實 |

## 五、iOS 原生加強（沿用舊版，不改模擬器本身）

| 項目 | 做法 |
|---|---|
| 全螢幕沉浸 | 隱藏狀態列、自動隱藏 Home 指示條、邊緣滑動需滑兩次才觸發系統手勢 |
| 防止畫面被拖動/縮放 | 關閉網頁回彈與整頁捲動、整頁捏合縮放、長按選單與點擊反白 |
| 方向 | 支援橫向左、橫向右與直向；iPhone 建議橫向使用 |
| 動態島 / 圓角安全區 | 網頁延伸全螢幕，並在頂部列、左右面板、鏡頭工具列、虛擬搖桿加上安全區內距 |
| 音效 | 靜音撥桿打開時仍可出聲；第一次觸控後若音效暫停會自動恢復 |
| 震動回饋 | 按下按鈕輕震、抓住虛擬搖桿中震 |
| 藍牙手把 | 轉成模擬器原有鍵盤按鍵（左搖桿油門/方向舵、右搖桿俯仰/滾轉、A 重置、B 視角、X 模式、Y 空中起飛、左肩鍵起落架、右肩鍵馬達失效） |
| 載入保護 | 網頁程序被系統終止會自動重新載入（最多 2 次），仍失敗才顯示「重新載入模擬器」；只允許載入內建檔案 |
| 系統需求 | iOS 16.0 以上；自動簽署，沒有寫死 Team ID |

## 六、用 Xcode 安裝到 iPhone（USB）

1. 在 Mac 上下載並解壓 X40_v5.18rev3_iOS_Sim_v1.4.1_XcodeProject.zip。
2. 若 Xcode 跳出「安裝額外元件」，請同意並輸入 Mac 密碼（只需一次）。
3. 雙擊 X40SimulatorIOS.xcodeproj 開啟。
4. 左側選 X40SimulatorIOS → 上方 TARGETS 選 X40SimulatorIOS → 「Signing & Capabilities」：
   - 確認勾選 Automatically manage signing。
   - Team 選你的 Apple ID（沒有的話按 Add Account 登入免費 Apple ID 即可）。
   - 若出現 Bundle ID 已被使用，或想保留舊版，把 com.mw.x40simulator 改成其他名稱。
5. 用傳輸線把 iPhone 接到 Mac，iPhone 上若問「要信任這部電腦嗎？」按「信任」。
6. Xcode 視窗上方的裝置選單，把目標改成你的「iPhone」。
7. 按 ▶（Run）編譯並安裝。
8. 第一次開啟若顯示「不受信任的開發者」：iPhone「設定 → 一般 → VPN 與裝置管理」→ 點你的 Apple ID →「信任」。
9. 若提示需要「開發者模式」：iPhone「設定 → 隱私權與安全性 → 開發者模式」打開 → 重新開機 → 再確認。
10. 回到 Xcode 再按一次 ▶。之後可拔掉傳輸線，從 iPhone 主畫面開啟「X-40 v5.18r3」。

提醒：免費 Apple ID 簽署的 App 有效期 7 天，過期後用 Xcode 再按一次 ▶ 重新安裝即可。

執行檔_Build 裡的 .ipa 與實機 .app 是**未簽章**的，不能直接安裝到 iPhone；最簡單的方式是用上面的 Xcode 專案編譯安裝。

## 七、在 Mac 的 iPhone 模擬器執行

1. 解壓 X40SimulatorIOS_v5.18rev3_sim_v1.4.1_iOSSimulator.app.zip 得到 X40SimulatorIOS.app。
2. 開啟 Xcode → Open Developer Tool → Simulator，選一台 iPhone。
3. 把 X40SimulatorIOS.app 拖進模擬器視窗即可安裝，或在終端機執行：
   `xcrun simctl install booted X40SimulatorIOS.app && xcrun simctl launch booted com.mw.x40simulator`
4. 也可以直接用 Xcode 開啟專案，目標選 iPhone 模擬器後按 ▶。

## 八、SHA-256 核對方法

在 Mac 終端機執行 `shasum -a 256 檔名`，在 Windows 執行 `certutil -hashfile 檔名 SHA256`。

| 檔案 | SHA-256 |
|---|---|
| x40_v5.18rev3_sim_v1.4.1_offline.html（來源＝內嵌） | 3b2b8b8f87da52977d1d616edc7af824af92f1807090e0419b5d9cdfe4b3b979 |
| X40_v5.18rev3_iOS_Sim_v1.4.1_XcodeProject.zip | 19d205aacbb645df3d685719bddc7ed69c0862b694ec614990b9823e3a00baae |
| X40SimulatorIOS_v5.18rev3_sim_v1.4.1_iOSSimulator.app.zip | ceb219db483ee05dbe3268842b3e3d5c04a156fb7c7811da52da3de94c86ee24 |
| X40SimulatorIOS_v5.18rev3_sim_v1.4.1_iOSDevice_unsigned.ipa | ffe6bbb084e0c42751fead5592b31e050e053b9b390f1f4a6b6c74e305ef6666 |
| X40SimulatorIOS_v5.18rev3_sim_v1.4.1_iOSDevice_unsigned.app.zip | df3ad53e0138a05fc0a25149939411cd21cffb1c2c4f359c5b69591efa6342ef |

## 九、疑難排解

| 狀況 | 處理 |
|---|---|
| Xcode 說 CoreSimulator out of date / 看不到模擬器 | 開啟 Xcode，依提示完成首次啟動元件安裝（需 Mac 密碼），或在終端機執行 sudo xcodebuild -runFirstLaunch |
| 無法安裝到 iPhone：Developer Mode disabled | 依第六節第 9 步開啟開發者模式 |
| 開啟 App 顯示不受信任的開發者 | 依第六節第 8 步信任憑證 |
| Signing 錯誤 No signing certificate | Signing & Capabilities 的 Team 選你的 Apple ID |
| 沒有聲音 | 點畫面上方「音效: 靜音」切成「開啟」，再觸控一次畫面 |
| 畫面卡住或空白 | 關閉 App 再開；若出現「重新載入模擬器」按鈕就按它 |
| 模擬器內重置 | 用原本的「重置」按鈕或鍵盤 R（接手把時按 A） |
