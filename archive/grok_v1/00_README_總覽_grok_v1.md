# 飛行計劃 grok_v1｜開源 VR FPV 3D 列印遙控飛機 專案打包

- **版本標記**：grok_v1（Grok Bot 團隊在 2026-09 做的版本，用來和 Google Drive「飛行計劃」資料夾裡的其他版本區分）
- **打包日期**：2026-12-18（台灣時間）
- **打包者**：CEO Sapphire（執行子代理）
- **上傳狀態**：已由 MW 於 2026-12-18 確認，將 2026-09 開源 VR FPV 3D 列印遙控飛機專案打包為 `grok_v1` 放進 Google Drive「飛行計劃」資料夾。

## 確認紀錄

已由 MW 於 2026-12-18 確認，將 2026-09 開源 VR FPV 3D 列印遙控飛機專案打包為 `grok_v1` 放進 Google Drive「飛行計劃」資料夾。

背景（確認前的疑慮，保留供參考）：Google Drive「飛行計劃」資料夾（ID 1fm2bQZo-jaZm-8tVepG3lQCrX3AjMA0a）裡原本的 v1～v4.4 是 **X-40 Nightmare RC 戰機** 的版本資料夾；本 `grok_v1` 收錄的是 Grok Bot 這邊 2026-09 的 **開源 VR FPV 3D 列印遙控飛機** 專案，兩者機體設計不同，所以另外用 `grok_v1` 標記區分。

## 專案核心決策與現況（開源 VR FPV）

| 項目 | 內容 | 狀態 |
|---|---|---|
| 定位 | 固定翼巡航 FPV，不是穿越機競賽機 | 即時（交接書原文） |
| 架構 | 飛控只管姿態、圖傳只管畫面、遙控獨立一條鏈；不能用一台樹莓派同時負責飛行、圖傳和控制 | 即時 |
| 技術棧 | ArduPilot Plane ＋ ExpressLRS ＋ OpenHD ＋ HDMI 頭顯 | 即時 |
| 圖傳 | 類比圖傳可能在台灣違法，已撤回；改用 OpenHD 數位圖傳 | 即時 |
| 地面站 | Pi 4B；原本的相機不支援已更換；頭顯待重新評估 | 即時 |
| 機體 | 尚未由 MW 決定。CEO 建議 HAWk 1300（開源授權最乾淨），需要放寬原本 ≤1200 mm 的翼展上限 | 未核實（待 MW 決定） |
| 法規 | 預估起飛重量超過 250 g，須向民航局註冊無人機；戴 VR 幾乎等於沒有目視，Failsafe／RTL 是必要條件 | 即時 |
| 採購 | E-M0 購物車草稿：方案 A 類比約 NT$13,000–36,000，方案 B OpenHD 約 NT$28,000–55,000+。尚未下單 | 估算 |
| Notion 狀態 | 專案追蹤：「進行中」；下一步是等 MW 決定機體和 M0 採購範圍 | 即時（Notion 2026-09-28 最後編輯） |

## 原 Notion 連結

- 專案追蹤 › 開源 VR FPV 3D 列印遙控飛機：https://app.notion.com/p/3e5044b25b13813bb5e5f019a1d80eec （頁面內容空白，只有屬性）

## 資料夾結構

| 資料夾 | 內容 |
|---|---|
| 01_Notion專案頁 | Notion 專案頁屬性、各 bot 追蹤頁的 FPV 相關紀錄（匯出成 Markdown） |
| 02_交接與各隊文件 | 執行交接書、C 隊資安、D 隊人機介面、E 隊購物車、F 隊法遵、台灣採購核對；_歷史備份 放舊版 .bak |
| 03_TeamB_飛控航電文件 | B 隊接線電源、Failsafe／RTL、Mission Planner＋ELRS、B／C 環境與 OpenHD 草稿 |
| 04_交叉驗證_xcheck | 9/25 各 bot 交叉驗證報告、HAWk BOM、Lime Spy 3MF 模型與圖片、分析腳本、引用的公開原始資料 |
| 05_進度報告簡報 | 9/25、9/27、9/27 白話圖解版報告（PPTX＋PDF） |
| 06_對話附件_早期版本 | 9/25 報告的對話附件版 PPTX |

## 資安檢查

已掃描所有文字檔、PDF 文字和 PPTX 文字：沒有 MW 的密碼、API key、身分證字號、卡號、帳號、住址、電話或護照號碼。掃到的電話、地址和 email 都是台灣模型社或代理商公開的聯絡資料；密碼字樣只有 Matek 手冊裡的出廠預設值。圖片沒有做 OCR。

## 完整檔案清單

| # | 分類 | 檔案 | 來源 | 內容／作者 | 文件日期 | 大小 | 狀態 |
|---|---|---|---|---|---|---|---|
| 1 | 01_Notion專案頁 | 01_Notion專案頁/Notion_GrokBot追蹤_各bot最近結果_FPV相關_grok_v1.md | Notion Grok Bot 追蹤 | 本次匯出 | 2026-10-11 | 1 KB | 未重新核實（原檔照錄） |
| 2 | 01_Notion專案頁 | 01_Notion專案頁/Notion_專案追蹤_開源VR-FPV_grok_v1.md | Notion 專案追蹤頁 | 本次匯出（頁面內容空白，只有屬性） | 2026-09-28 | 1 KB | 未重新核實（原檔照錄） |
| 3 | 02_交接與各隊文件 | 02_交接與各隊文件/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md | /workspace/fpv-handoff/ | C 隊資安專家／軟體工程師 | 2026-09-25 | 25 KB | 未重新核實（原檔照錄） |
| 4 | 02_交接與各隊文件 | 02_交接與各隊文件/D隊-人機介面選型-2026-09-25.md | /workspace/fpv-handoff/ | D 隊設計師（頭顯／人機介面選型） | 2026-09-25 | 18 KB | 未重新核實（原檔照錄） |
| 5 | 02_交接與各隊文件 | 02_交接與各隊文件/E-M0-購物車草稿-2026-09-24.md | /workspace/fpv-handoff/ | E 隊 CEO（M0 購物車草稿，未下單） | 2026-09-24 | 19 KB | 未重新核實（原檔照錄） |
| 6 | 02_交接與各隊文件 | 02_交接與各隊文件/F隊-法遵清單-2026-09-25.md | /workspace/fpv-handoff/ | F 隊法規部門 | 2026-09-25 | 24 KB | 未重新核實（原檔照錄） |
| 7 | 02_交接與各隊文件 | 02_交接與各隊文件/_歷史備份/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md.bak-2026-09-25 | /workspace/fpv-handoff/ | 歷史備份（舊版） | 2026-09-25 | 11 KB | 未重新核實（原檔照錄） |
| 8 | 02_交接與各隊文件 | 02_交接與各隊文件/_歷史備份/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md.bak-2026-09-25b | /workspace/fpv-handoff/ | 歷史備份（舊版） | 2026-09-25 | 17 KB | 未重新核實（原檔照錄） |
| 9 | 02_交接與各隊文件 | 02_交接與各隊文件/_歷史備份/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md.bak-2026-09-25c | /workspace/fpv-handoff/ | 歷史備份（舊版） | 2026-09-25 | 20 KB | 未重新核實（原檔照錄） |
| 10 | 02_交接與各隊文件 | 02_交接與各隊文件/_歷史備份/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md.bak-2026-09-25d | /workspace/fpv-handoff/ | 歷史備份（舊版） | 2026-09-25 | 22 KB | 未重新核實（原檔照錄） |
| 11 | 02_交接與各隊文件 | 02_交接與各隊文件/_歷史備份/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md.bak-2026-09-25e | /workspace/fpv-handoff/ | 歷史備份（舊版） | 2026-09-25 | 23 KB | 未重新核實（原檔照錄） |
| 12 | 02_交接與各隊文件 | 02_交接與各隊文件/_歷史備份/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md.bak-2026-09-25f | /workspace/fpv-handoff/ | 歷史備份（舊版） | 2026-09-25 | 24 KB | 未重新核實（原檔照錄） |
| 13 | 02_交接與各隊文件 | 02_交接與各隊文件/_歷史備份/E-M0-購物車草稿-2026-09-24.md.bak-2026-09-25 | /workspace/fpv-handoff/ | 歷史備份（舊版） | 2026-09-25 | 17 KB | 未重新核實（原檔照錄） |
| 14 | 02_交接與各隊文件 | 02_交接與各隊文件/_歷史備份/執行交接書-開源VR-FPV飛機-2026-09-24.md.bak-2026-09-25 | /workspace/fpv-handoff/ | 歷史備份（舊版） | 2026-09-25 | 7 KB | 未重新核實（原檔照錄） |
| 15 | 02_交接與各隊文件 | 02_交接與各隊文件/fpv-tw-procurement-2026-09-24.md | /workspace/fpv-handoff/（/workspace/ 根目錄有相同檔案） | CEO 台灣通路採購核對 | 2026-09-24 | 19 KB | 未重新核實（原檔照錄） |
| 16 | 02_交接與各隊文件 | 02_交接與各隊文件/執行交接書-開源VR-FPV飛機-2026-09-24.md | /workspace/fpv-handoff/ | CEO 彙整交接書（含 MW 9/24 核准六項決策） | 2026-09-25（變更紀錄） | 8 KB | 未重新核實（原檔照錄） |
| 17 | 03_TeamB_飛控航電文件 | 03_TeamB_飛控航電文件/00-README.md | /workspace/vr-fpv-avionics/ | B 隊 Double E／軟體工程師 文件索引 | 2026-09-24 | 3 KB | 未重新核實（原檔照錄） |
| 18 | 03_TeamB_飛控航電文件 | 03_TeamB_飛控航電文件/01-wiring-power-topology.md | /workspace/vr-fpv-avionics/ | B 隊 接線與電源拓撲 | 2026-09-25 | 14 KB | 未重新核實（原檔照錄） |
| 19 | 03_TeamB_飛控航電文件 | 03_TeamB_飛控航電文件/02-failsafe-rtl-checklist.md | /workspace/vr-fpv-avionics/ | B 隊 Failsafe／RTL 檢查清單 | 2026-09-25 | 27 KB | 未重新核實（原檔照錄） |
| 20 | 03_TeamB_飛控航電文件 | 03_TeamB_飛控航電文件/03-mission-planner-elrs-setup.md | /workspace/vr-fpv-avionics/ | B 隊 Mission Planner＋ELRS 設定 | 2026-09-25 | 23 KB | 未重新核實（原檔照錄） |
| 21 | 03_TeamB_飛控航電文件 | 03_TeamB_飛控航電文件/B-C-env-and-openhd-draft.md | /workspace/vr-fpv/ | B／C 隊 環境與 OpenHD 映像安裝草稿 | 2026-09-25 | 47 KB | 未重新核實（原檔照錄） |
| 22 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/Double-E.md | /workspace/fpv-handoff/xcheck/ | 9/25 交叉驗證：Double-E | 2026-09-25 | 54 KB | 未重新核實（原檔照錄） |
| 23 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/ProductTeam.md | /workspace/fpv-handoff/xcheck/ | 9/25 交叉驗證：ProductTeam | 2026-09-25 | 13 KB | 未重新核實（原檔照錄） |
| 24 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/candidates/hawk_bom.pdf | /workspace/fpv-handoff/xcheck/candidates/ | HAWk 候選機體 BOM | 2026-09-25 | 7.0 MB | 未重新核實（原檔照錄） |
| 25 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/candidates/hawk_bom.txt | /workspace/fpv-handoff/xcheck/candidates/ | HAWk 候選機體 BOM | 2026-09-25 | 14 KB | 未重新核實（原檔照錄） |
| 26 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/battery-holder-l.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 16 KB | 未重新核實（原檔照錄） |
| 27 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/battery-holder-r.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 16 KB | 未重新核實（原檔照錄） |
| 28 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/img_0008.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 9.3 MB | 未重新核實（原檔照錄） |
| 29 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/img_0039_v2.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 6.5 MB | 未重新核實（原檔照錄） |
| 30 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/img_0071.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 8.6 MB | 未重新核實（原檔照錄） |
| 31 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/img_0117.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 9.6 MB | 未重新核實（原檔照錄） |
| 32 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/img_0121.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 8.3 MB | 未重新核實（原檔照錄） |
| 33 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/small_img_0008.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 59 KB | 未重新核實（原檔照錄） |
| 34 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/small_img_0039_v2.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 55 KB | 未重新核實（原檔照錄） |
| 35 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/small_img_0071.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 64 KB | 未重新核實（原檔照錄） |
| 36 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/small_img_0117.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 87 KB | 未重新核實（原檔照錄） |
| 37 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/small_img_0121.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 45 KB | 未重新核實（原檔照錄） |
| 38 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/small_snimka-obrazovky-2023-03-02-190411.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 51 KB | 未重新核實（原檔照錄） |
| 39 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/small_snimka-obrazovky-2023-03-02-190732.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 51 KB | 未重新核實（原檔照錄） |
| 40 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/small_snimka-obrazovky-2023-03-02-190830.jpg | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 56 KB | 未重新核實（原檔照錄） |
| 41 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/snimka-obrazovky-2023-03-02-190411.png | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 759 KB | 未重新核實（原檔照錄） |
| 42 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/snimka-obrazovky-2023-03-02-190732.png | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 567 KB | 未重新核實（原檔照錄） |
| 43 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/img/snimka-obrazovky-2023-03-02-190830.png | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 347 KB | 未重新核實（原檔照錄） |
| 44 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/l1-mid-rib.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 21 KB | 未重新核實（原檔照錄） |
| 45 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/l2-mid-rib.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 64 KB | 未重新核實（原檔照錄） |
| 46 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/middle-spar-thing.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 5 KB | 未重新核實（原檔照錄） |
| 47 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/model.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 989 KB | 未重新核實（原檔照錄） |
| 48 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/motor-reinforcement.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 41 KB | 未重新核實（原檔照錄） |
| 49 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/motor-rib-1.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 7 KB | 未重新核實（原檔照錄） |
| 50 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/motor-rib-2.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 6 KB | 未重新核實（原檔照錄） |
| 51 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/mount.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 53 KB | 未重新核實（原檔照錄） |
| 52 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/r1-mid-rib.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 21 KB | 未重新核實（原檔照錄） |
| 53 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/r2-mid-rib.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 64 KB | 未重新核實（原檔照錄） |
| 54 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-1-l.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 38 KB | 未重新核實（原檔照錄） |
| 55 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-1-r.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 38 KB | 未重新核實（原檔照錄） |
| 56 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-2-l.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 32 KB | 未重新核實（原檔照錄） |
| 57 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-2-r.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 32 KB | 未重新核實（原檔照錄） |
| 58 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-3-l.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 33 KB | 未重新核實（原檔照錄） |
| 59 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-3-r.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 33 KB | 未重新核實（原檔照錄） |
| 60 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-4-l.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 31 KB | 未重新核實（原檔照錄） |
| 61 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-4-r.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 31 KB | 未重新核實（原檔照錄） |
| 62 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-5-l.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 30 KB | 未重新核實（原檔照錄） |
| 63 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-5-r.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 30 KB | 未重新核實（原檔照錄） |
| 64 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-6-l.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 41 KB | 未重新核實（原檔照錄） |
| 65 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/rib-6-r.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 42 KB | 未重新核實（原檔照錄） |
| 66 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/servo-mount-l.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 3 KB | 未重新核實（原檔照錄） |
| 67 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/servo-mount-r.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 3 KB | 未重新核實（原檔照錄） |
| 68 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/wingtip-l.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 19 KB | 未重新核實（原檔照錄） |
| 69 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/wingtip-r.3mf | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 18 KB | 未重新核實（原檔照錄） |
| 70 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/battery-holder-l/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 72 KB | 未重新核實（原檔照錄） |
| 71 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/battery-holder-l/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 72 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/battery-holder-l/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 73 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/battery-holder-r/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 72 KB | 未重新核實（原檔照錄） |
| 74 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/battery-holder-r/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 75 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/battery-holder-r/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 76 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/l1-mid-rib/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 98 KB | 未重新核實（原檔照錄） |
| 77 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/l1-mid-rib/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 78 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/l1-mid-rib/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 79 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/l2-mid-rib/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 314 KB | 未重新核實（原檔照錄） |
| 80 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/l2-mid-rib/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 81 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/l2-mid-rib/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 82 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/middle-spar-thing/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 22 KB | 未重新核實（原檔照錄） |
| 83 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/middle-spar-thing/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 84 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/middle-spar-thing/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 85 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/model/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 5.2 MB | 未重新核實（原檔照錄） |
| 86 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/model/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 87 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/model/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 88 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/motor-reinforcement/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 232 KB | 未重新核實（原檔照錄） |
| 89 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/motor-reinforcement/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 90 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/motor-reinforcement/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 91 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/motor-rib-1/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 30 KB | 未重新核實（原檔照錄） |
| 92 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/motor-rib-1/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 93 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/motor-rib-1/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 94 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/motor-rib-2/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 30 KB | 未重新核實（原檔照錄） |
| 95 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/motor-rib-2/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 96 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/motor-rib-2/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 97 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/mount/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 278 KB | 未重新核實（原檔照錄） |
| 98 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/mount/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 99 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/mount/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 100 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/r1-mid-rib/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 98 KB | 未重新核實（原檔照錄） |
| 101 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/r1-mid-rib/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 102 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/r1-mid-rib/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 103 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/r2-mid-rib/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 316 KB | 未重新核實（原檔照錄） |
| 104 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/r2-mid-rib/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 105 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/r2-mid-rib/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 106 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-1-l/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 178 KB | 未重新核實（原檔照錄） |
| 107 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-1-l/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 108 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-1-l/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 109 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-1-r/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 179 KB | 未重新核實（原檔照錄） |
| 110 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-1-r/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 111 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-1-r/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 112 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-2-l/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 150 KB | 未重新核實（原檔照錄） |
| 113 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-2-l/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 114 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-2-l/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 115 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-2-r/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 151 KB | 未重新核實（原檔照錄） |
| 116 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-2-r/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 117 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-2-r/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 118 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-3-l/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 152 KB | 未重新核實（原檔照錄） |
| 119 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-3-l/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 120 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-3-l/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 121 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-3-r/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 153 KB | 未重新核實（原檔照錄） |
| 122 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-3-r/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 123 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-3-r/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 124 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-4-l/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 145 KB | 未重新核實（原檔照錄） |
| 125 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-4-l/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 126 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-4-l/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 127 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-4-r/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 146 KB | 未重新核實（原檔照錄） |
| 128 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-4-r/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 129 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-4-r/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 130 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-5-l/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 141 KB | 未重新核實（原檔照錄） |
| 131 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-5-l/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 132 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-5-l/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 133 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-5-r/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 142 KB | 未重新核實（原檔照錄） |
| 134 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-5-r/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 135 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-5-r/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 136 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-6-l/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 197 KB | 未重新核實（原檔照錄） |
| 137 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-6-l/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 138 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-6-l/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 139 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-6-r/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 198 KB | 未重新核實（原檔照錄） |
| 140 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-6-r/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 141 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/rib-6-r/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 142 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/servo-mount-l/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 10 KB | 未重新核實（原檔照錄） |
| 143 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/servo-mount-l/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 144 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/servo-mount-l/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 145 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/servo-mount-r/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 10 KB | 未重新核實（原檔照錄） |
| 146 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/servo-mount-r/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 147 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/servo-mount-r/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 148 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/wingtip-l/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 98 KB | 未重新核實（原檔照錄） |
| 149 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/wingtip-l/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 150 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/wingtip-l/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 151 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/wingtip-r/3D/3dmodel.model | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 99 KB | 未重新核實（原檔照錄） |
| 152 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/wingtip-r/[Content_Types].xml | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 153 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/limespy_stl/x/wingtip-r/_rels/.rels | /workspace/fpv-handoff/xcheck/limespy_stl/ | Lime Spy 開源機體 3MF 模型與參考圖 | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 154 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/bay.png | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 96 KB | 未重新核實（原檔照錄） |
| 155 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/bay.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 156 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/bay2.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 157 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/est.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 158 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/holes.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 2 KB | 未重新核實（原檔照錄） |
| 159 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/ls_parts.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 160 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/mass.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 161 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/nose.png | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 27 KB | 未重新核實（原檔照錄） |
| 162 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/plan_z0.png | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 41 KB | 未重新核實（原檔照錄） |
| 163 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/probe.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 164 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/sec.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 165 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/sec_x.png | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 65 KB | 未重新核實（原檔照錄） |
| 166 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/spar.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 167 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/scripts/weight_table.py | /workspace/fpv-handoff/xcheck/scripts/ | 機構分析腳本與輸出圖 | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 168 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/AP_BattMonitor_Params.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 10 KB | 未重新核實（原檔照錄） |
| 169 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/AP_RCProtocol_Backend.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 5 KB | 未重新核實（原檔照錄） |
| 170 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/AP_RCProtocol_CRSF.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 25 KB | 未重新核實（原檔照錄） |
| 171 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/ArduPlane_Parameters.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 77 KB | 未重新核實（原檔照錄） |
| 172 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/ArduPlane_Parameters.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 18 KB | 未重新核實（原檔照錄） |
| 173 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/ArduPlane_config.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 6 KB | 未重新核實（原檔照錄） |
| 174 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/ArduPlane_defines.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 6 KB | 未重新核實（原檔照錄） |
| 175 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/ArduPlane_radio.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 14 KB | 未重新核實（原檔照錄） |
| 176 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/MatekF405-TE_hwdef.dat | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 4 KB | 未重新核實（原檔照錄） |
| 177 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/Matek_F405-WTE_Manual.pdf | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 9.9 MB | 未重新核實（原檔照錄） |
| 178 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/Matek_F405-WTE_Manual.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 9 KB | 未重新核實（原檔照錄） |
| 179 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/RC_Channels_VarInfo.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 5 KB | 未重新核實（原檔照錄） |
| 180 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/SpeedyBeeF405WING_hwdef.dat | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 4 KB | 未重新核實（原檔照錄） |
| 181 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/SpeedyBee_F405_WING_APP_Manual_EN_20251119.pdf | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 5.3 MB | 未重新核實（原檔照錄） |
| 182 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/SpeedyBee_F405_WING_APP_Manual_EN_20251119.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 19 KB | 未重新核實（原檔照錄） |
| 183 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/ardupilot_common-matekf405-te.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 11 KB | 未重新核實（原檔照錄） |
| 184 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/ardupilot_common-speedybeef405wing.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 12 KB | 未重新核實（原檔照錄） |
| 185 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/AP_Arming.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 73 KB | 未重新核實（原檔照錄） |
| 186 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/AP_BattMonitor_Params.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 10 KB | 未重新核實（原檔照錄） |
| 187 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/AP_RCProtocol_Backend.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 5 KB | 未重新核實（原檔照錄） |
| 188 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/AP_RCProtocol_CRSF.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 25 KB | 未重新核實（原檔照錄） |
| 189 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/AP_SerialManager.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 37 KB | 未重新核實（原檔照錄） |
| 190 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/ArduPlane_Parameters.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 83 KB | 未重新核實（原檔照錄） |
| 191 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/ArduPlane_Parameters.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 18 KB | 未重新核實（原檔照錄） |
| 192 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/ArduPlane_Plane.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 34 KB | 未重新核實（原檔照錄） |
| 193 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/ArduPlane_config.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 6 KB | 未重新核實（原檔照錄） |
| 194 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/ArduPlane_defines.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 6 KB | 未重新核實（原檔照錄） |
| 195 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/ArduPlane_events.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 13 KB | 未重新核實（原檔照錄） |
| 196 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/ArduPlane_radio.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 14 KB | 未重新核實（原檔照錄） |
| 197 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/ArduPlane_system.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 15 KB | 未重新核實（原檔照錄） |
| 198 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/ChibiOS_RCInput.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 4 KB | 未重新核實（原檔照錄） |
| 199 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/GCS_Common.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 238 KB | 未重新核實（原檔照錄） |
| 200 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/GCS_MAVLink_Parameters.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 14 KB | 未重新核實（原檔照錄） |
| 201 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/GCS_Signing.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 8 KB | 未重新核實（原檔照錄） |
| 202 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/MatekF405-TE_hwdef.dat | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 4 KB | 未重新核實（原檔照錄） |
| 203 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/RC_Channel.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 62 KB | 未重新核實（原檔照錄） |
| 204 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/RC_Channel.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 35 KB | 未重新核實（原檔照錄） |
| 205 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/RC_Channels.cpp | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 11 KB | 未重新核實（原檔照錄） |
| 206 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/RC_Channels_VarInfo.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 5 KB | 未重新核實（原檔照錄） |
| 207 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/SpeedyBeeF405WING_defaults.parm | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 0 KB | 未重新核實（原檔照錄） |
| 208 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/dbe7921/SpeedyBeeF405WING_hwdef.dat | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 4 KB | 未重新核實（原檔照錄） |
| 209 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/elrs_ardupilot-setup.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 1 KB | 未重新核實（原檔照錄） |
| 210 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/elrs_crsf_protocol_a60b68a.h | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 18 KB | 未重新核實（原檔照錄） |
| 211 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/elrs_switch-config.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 14 KB | 未重新核實（原檔照錄） |
| 212 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/flightory_superstingray.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 7 KB | 未重新核實（原檔照錄） |
| 213 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/mateksys_f405-wte_page.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 12 KB | 未重新核實（原檔照錄） |
| 214 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/openhd_2.0_sbcs.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 2 KB | 未重新核實（原檔照錄） |
| 215 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/openhd_camera-settings.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 2 KB | 未重新核實（原檔照錄） |
| 216 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/openhd_cameras.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 4 KB | 未重新核實（原檔照錄） |
| 217 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/openhd_downloads.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 2 KB | 未重新核實（原檔照錄） |
| 218 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/openhd_first-time-setup.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 9 KB | 未重新核實（原檔照錄） |
| 219 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/openhd_joystick-rc.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 3 KB | 未重新核實（原檔照錄） |
| 220 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/openhd_raspberry.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 2 KB | 未重新核實（原檔照錄） |
| 221 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/openhd_wifi-adapters.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 5 KB | 未重新核實（原檔照錄） |
| 222 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/openhd_wiring.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 4 KB | 未重新核實（原檔照錄） |
| 223 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/plane_apms-failsafe-function.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 23 KB | 未重新核實（原檔照錄） |
| 224 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/sources/rpi_power-supply_excerpt.txt | /workspace/fpv-handoff/xcheck/sources/ | 交叉驗證引用的公開原始資料（ArduPilot／OpenHD／ELRS／飛控手冊） | 2026-09-25 | 4 KB | 未重新核實（原檔照錄） |
| 225 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/機構工程師.md | /workspace/fpv-handoff/xcheck/ | 9/25 交叉驗證：機構工程師 | 2026-09-25 | 41 KB | 未重新核實（原檔照錄） |
| 226 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/機構工程師.v1.bak.md | /workspace/fpv-handoff/xcheck/ | 9/25 交叉驗證：機構工程師.v1.bak | 2026-09-25 | 27 KB | 未重新核實（原檔照錄） |
| 227 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/法規部門.md | /workspace/fpv-handoff/xcheck/ | 9/25 交叉驗證：法規部門 | 2026-09-25 | 57 KB | 未重新核實（原檔照錄） |
| 228 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/設計師.md | /workspace/fpv-handoff/xcheck/ | 9/25 交叉驗證：設計師 | 2026-09-25 | 10 KB | 未重新核實（原檔照錄） |
| 229 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/資安專家-02同步稿.md | /workspace/fpv-handoff/xcheck/ | 9/25 交叉驗證：資安專家-02同步稿 | 2026-09-25 | 8 KB | 未重新核實（原檔照錄） |
| 230 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/資安專家.md | /workspace/fpv-handoff/xcheck/ | 9/25 交叉驗證：資安專家 | 2026-09-25 | 95 KB | 未重新核實（原檔照錄） |
| 231 | 04_交叉驗證_xcheck | 04_交叉驗證_xcheck/軟體工程師.md | /workspace/fpv-handoff/xcheck/ | 9/25 交叉驗證：軟體工程師 | 2026-09-25 | 78 KB | 未重新核實（原檔照錄） |
| 232 | 05_進度報告簡報 | 05_進度報告簡報/開源VR-FPV遙控飛機-報告-2026-09-25.pdf | /workspace/reports/ | 進度報告 9/25 PDF | 2026-09-25 | 546 KB | 未重新核實（原檔照錄） |
| 233 | 05_進度報告簡報 | 05_進度報告簡報/開源VR-FPV遙控飛機-報告-2026-09-25.pptx | /workspace/reports/ | 進度報告 9/25（19 頁） | 2026-09-25 | 74 KB | 未重新核實（原檔照錄） |
| 234 | 05_進度報告簡報 | 05_進度報告簡報/開源VR-FPV遙控飛機-報告-2026-09-27-v2.pdf | /workspace/reports/ | 進度報告 9/27 白話圖解版 PDF | 2026-09-27 | 1.4 MB | 未重新核實（原檔照錄） |
| 235 | 05_進度報告簡報 | 05_進度報告簡報/開源VR-FPV遙控飛機-報告-2026-09-27-v2.pptx | /workspace/reports/ | 進度報告 9/27 白話圖解版（Marketing，33 頁） | 2026-09-27 | 121 KB | 未重新核實（原檔照錄） |
| 236 | 05_進度報告簡報 | 05_進度報告簡報/開源VR-FPV遙控飛機-報告-2026-09-27.pdf | /workspace/reports/ | 進度報告 9/27 完整版 PDF | 2026-09-27 | 772 KB | 未重新核實（原檔照錄） |
| 237 | 05_進度報告簡報 | 05_進度報告簡報/開源VR-FPV遙控飛機-報告-2026-09-27.pptx | /workspace/reports/ | 進度報告 9/27 完整版（29 頁） | 2026-09-27 | 103 KB | 未重新核實（原檔照錄） |
| 238 | 06_對話附件_早期版本 | 06_對話附件_早期版本/開源VR-FPV遙控飛機-報告-2026-09-25_對話附件版.pptx | CEO 對話附件 | 9/25 報告的對話附件版，內容與 reports 版相同但檔案雜湊不同 | 2026-09-25 | 73 KB | 未重新核實（原檔照錄） |
