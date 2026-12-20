# Team B 飛控／航電文件索引（VR FPV 固定翼）

**對象：** CEO / MW 與組裝、試飛負責人  
**機種：** VR FPV 固定翼（Team B Flight Control）  
**文件狀態：** 初稿（依公開 SpeedyBee／ArduPilot／ExpressLRS 文件整理；下單後須對板絲印複核）  
**日期：** 2026-09-24（Asia/Taipei）

---

## 技術棧（領導層凍結）

| 項目 | 決策 |
|------|------|
| 飛控韌體 | **ArduPilot Plane**（禁止 Copter） |
| RC | **ELRS（CRSF）** |
| 圖傳 | **獨立連結** — 圖傳不得與控制共路徑 |
| 飛控硬體 | **SpeedyBee F405 Wing**（或同系列 F405 WING APP）；禁止以 Raspberry Pi 當飛控 |
| 機上 Pi（若有，僅 VR／FPV 運算） | **獨立 BEC**；**禁止**與舵機共用 5V 軌 |

---

## 文件清單

| 檔案 | 內容 |
|------|------|
| [`01-wiring-power-topology.md`](01-wiring-power-topology.md) | 電源拓撲（ASCII／Mermaid）、接線表（GPS M10、ELRS、ESC、舵機、電流感測）、強制規則、備援 FC |
| [`02-failsafe-rtl-checklist.md`](02-failsafe-rtl-checklist.md) | 起飛前／任務中檢查表；**ELRS 失聯 → RTL**；圖傳失聯不影響控制。**已含資安 M1**：關發射機→Failsafe；拔圖傳→ELRS 仍控 |
| [`03-mission-planner-elrs-setup.md`](03-mission-planner-elrs-setup.md) | Windows 環境、Mission Planner、ExpressLRS Configurator、刷 ArduPlane、綁定、CRSF UART |

---

## 給 CEO／MW 的摘要

1. **主飛控**選定 SpeedyBee F405 Wing／WING APP：官方與 ArduPilot Wiki 文件完整，內建 2–6S PDB、舵機 BEC（Vx）、外設 5V BEC、可調 VTX BEC、UART1 專用 ELRS 針腳、UART3 GPS、整合電壓／電流感測。韌體目標名：`SpeedyBeeF405WING`。
2. **備援採購**：若主料缺貨或需更強舵機供電，建議 **Matek F405-WTE**（ArduPilot 目標 `MatekF405-TE`，舵機 BEC 至 8A 級、文件同樣完整）。詳見 `01` 文末。
3. **安全紅線**：圖傳供電走電池→獨立 BEC／板載 VTX BEC，**不走舵機 Vx**；機上 Pi **獨立 BEC**，**不接 FC 5V／不與舵機共軌**；Pi **不得**當飛控。
4. **失聯策略**：ELRS／CRSF 失聯由 ArduPilot Plane 長失聯動作進 **RTL**（參數名見 `02`；數值須在 Mission Planner 核實）。圖傳斷線**不**觸發飛控行為。`02` 已鎖定並含資安 M1 台架驗收（關發射機→Failsafe；拔圖傳→ELRS 仍控）。
5. **不確定項**：凡標「未核實，下單後對板絲印確認」者，組裝前必須對照實物絲印與當期手冊，**禁止憑文件臆造焊點名稱施工**。

---

## 主要參考來源

- ArduPilot Plane：SpeedyBeeF405WING Wiki、Plane Failsafe Function  
- SpeedyBee F405 WING APP User Manual（公開 PDF）  
- ExpressLRS：ArduPilot Setup（CRSF）  
- ArduPilot：Matek F405-TE Family（備援）

