# 01 — 接線與電源拓撲（Wiring / Power Topology）

**飛控主選：** SpeedyBee F405 Wing／F405 WING APP（ArduPilot 目標：`SpeedyBeeF405WING`）  
**韌體：** ArduPilot **Plane**  
**RC：** ELRS（CRSF）→ UART1  
**GPS：** u-blox M10 等級  
**標記慣例：** 無法從公開文件 100% 對齊絲印順序者 → **「未核實，下單後對板絲印確認」**  
**2026-09-25 修訂（Double E 來源核對）：** ELRS 排針絲印／供電、USB 介面、Plane 預設輸出映射、Matek 備援狀態已依官方來源更正；來源見 `/workspace/fpv-handoff/xcheck/Double-E.md`（SpeedyBee 手冊 2025-11-19 版、ArduPilot Wiki／hwdef、mateksys.com）。

---

## 1. 強制規則（組裝紅線）

| # | 規則 | 說明 |
|---|------|------|
| R1 | **禁止 Raspberry Pi 當飛控** | 僅 FC 跑 ArduPilot Plane；Pi（若有）只做 VR／FPV 運算 |
| R2 | **機上 Pi＋OpenHD 網卡必須外接 BEC** | 自電池經外接 BEC 供 Pi（GPIO 5V pin 4／GND pin 6）與網卡（焊線，不吃 Pi USB 電）；暫定一顆 ≥3A BEC 同時供網卡與 Pi，是否拆兩顆待網卡耗電查到再定（OpenHD Wiring 頁 https://openhdfpv.org/hardware/wiring 要求 ≥3A；First Time Setup 頁 https://openhdfpv.org/hardware/first-time-setup 建議網卡與 Pi 各一顆）。**不得**接 FC 的 5V／4V5／LED 5V 軌（5V 墊餘量僅 1.3A，手冊 p.PDB）；Pi 要求 5.1V、4B 建議 3.0A、Zero 2 W 建議 2A（raspberrypi.com Power supply） |
| R3 | **Pi 5V 與舵機軌隔離** | 舵機只吃 **Vx（Servo BEC）**；Pi **不得**與 Vx／舵機紅線共軌（設計判斷：Vx 預設 4.9V±0.1 低於 Pi 要求 5.1V，且可跳線 6／7.2V） |
| R4 | **圖傳獨立於控制路徑** | 本專案圖傳＝OpenHD（Pi＋CSI 鏡頭＋USB Wi-Fi 網卡），電源見 R2；板載 VTX BEC（9V 墊，1.8A）**不用於 OpenHD**（低於 ≥3A）；**禁止**從舵機 Vx 取電；圖傳信號／電源故障不得切斷 FC／ELRS／GPS |
| R5 | **ESC BEC 紅線禁止進 Vx** | SpeedyBee 手冊明文：若 ESC 有 BEC 輸出，**勿**把紅線接到 Vx，以免燒毀 ESC 或 Servo BEC |
| R6 | **控制與圖傳分離驗證** | 地面可關 VTX 電源，確認 RC／HUD／模式切換仍正常（見 `02`） |

---

## 2. 電源拓撲

### 2.1 ASCII

```
                         ┌─────────────────────────────────────────┐
   LiPo 2S–6S            │         SpeedyBee F405 Wing PDB         │
   (主電池) ─────────────┤  VBAT / 電流感測（整合）                  │
         │               │                                         │
         │               │  ┌─ FC BEC  5.2V ~2.4A ──► 5V / 4V5    │
         │               │  │                         (FC、GPS、   │
         │               │  │                          ELRS RX、    │
         │               │  │                          無線板等)    │
         │               │  ├─ Servo BEC 4.9/6/7.2V ~4.5A ─► Vx   │
         │               │  │                         (僅舵機)      │
         │               │  └─ VTX BEC  5/9/12V ~1.8A ──► 9V 墊   │
         │               │                            (本專案不用)  │
         │               └─────────────────────────────────────────┘
         │
         ├──► ESC（動力主路徑：電池直通 ESC 電源）
         │       ESC Signal → FC S3（Plane 預設 SERVO3=throttle；改用他口須改 SERVOn_FUNCTION）
         │       ESC BEC 紅線：剪斷／懸空（勿接 Vx）【R5】
         │
         ├──► 外接 BEC（5V，≥3A；Pi＋OpenHD 網卡，是否拆兩顆待網卡耗電）【R2】
         │       Pi GND 與電池／FC 共地；5V 線不進 FC／Vx
         │
         └──► （OpenHD 圖傳由上方外接 BEC 供電；OpenHD Wiring 頁建議網卡與 Pi 附近加 low-ESR 電容）
```

### 2.2 Mermaid

```mermaid
flowchart TB
  BAT["LiPo 2S–6S"]
  PDB["SpeedyBee PDB"]
  ESC["ESC / 動力電機"]
  FCBEC["FC BEC 5.2V"]
  SBEC["Servo BEC → Vx"]
  VBEC["VTX BEC → 9V 墊"]
  FC["FC STM32F405"]
  GPS["GPS M10"]
  ELRS["ELRS RX"]
  SERV["舵機 A/E/R/..."]
  VTX["圖傳 VTX / Cam"]
  PIBEC["外接 BEC ≥3A（Pi＋網卡）"]
  PI["Airborne Pi＋OpenHD 網卡"]

  BAT --> PDB
  BAT --> ESC
  BAT --> PIBEC
  PDB --> FCBEC
  PDB --> SBEC
  PDB --> VBEC
  FCBEC --> FC
  FCBEC --> GPS
  FCBEC --> ELRS
  SBEC --> SERV
  VBEC --> VTX
  PIBEC --> PI
  ESC -->|"Signal only"| FC
  SERV --> FC
  GPS --> FC
  ELRS --> FC
```

---

## 3. 接線表（SpeedyBee F405 Wing／WING APP）

> 來源：SpeedyBee F405 WING APP Manual（官方下載頁 https://www.speedybee.com/f405-wing-app-download/ → https://spcdn.speedybee.cn/cdn/199051892796428288.pdf ，2025-11-19 版）、ArduPilot Plane Wiki `common-speedybeef405wing`、ArduPilot hwdef `SpeedyBeeF405WING/hwdef.dat`。  
> **GPS 連接器與焊盤腳序不完全相同**（手冊原文）；下表以官方「用途」為準，腳序標未核實處必須對板。

### 3.1 GPS（u-blox M10 class）

| 功能 | FC 側 | 線／協定 | 備註 |
|------|--------|----------|------|
| UART TX（FC→GPS） | **TX3** | 交叉：FC TX3 → GPS RX | ArduPilot：`SERIAL3` = GPS1 |
| UART RX（GPS→FC） | **RX3** | 交叉：FC RX3 → GPS TX | 波特率通常 115200；M8/M9/M10 多可自動辨識 |
| 電源 | **4V5**（GPS 連接器／焊盤） | 5V 級外設軌（經二極體自 FC BEC） | USB 供電時 4V5 也可能有電 — 勿過載 USB |
| GND | **GND** | 共地 | |
| I2C（羅盤，若模組有） | **SDA / SCL** | I2C1 | 建議 GPS＋羅盤遠離 ESC／動力線 |
| 連接器 | SH1.0 6P GPS | 隨板線材需依 GPS 模組重排腳（手冊：Rearrange the pre-crimped JST SH1.0 cables…） | 手冊背面圖列出訊號 SDA／SCL／4V5／GND／TX3／RX3；**物理腳 1 方向仍需對板絲印確認** |
| 焊盤 | GPS module solder pads | 手冊註：焊盤定義與連接器**不完全對應** | **未核實，下單後對板絲印確認** |

**Mission Planner（高階）：** `SERIAL3_PROTOCOL = GPS (5)`；`SERIAL3_BAUD` 依模組（常見 115）。確切預設值：**於 MP 核實**。

### 3.2 ELRS RX（CRSF）

| 功能 | FC 側 | ELRS RX 側 | 備註 |
|------|--------|------------|------|
| CRSF 資料 | **TX1 / RX1** | RX 的 TX／RX（全雙工） | 手冊：ELRS／TBS 排針與 TX1/RX1 同信號 |
| 飛控排針絲印（手冊 p.1「ELRS receiver pin headers」） | `T1` / `R1` / `4V5` / `GND` | 交叉接線：T1→RX 的 RX、R1→RX 的 TX | 手冊接線圖中 `CH1 TX／CH2 RX／5V／GND` 標在**接收機**圖示旁，非飛控絲印。⚠ 同一手冊接線圖（pp.3–4）有 5 處把此排針印成 `T4 R1`（本機 txt L589、L1223、L1328、L1452、L1747），與 p.1 `T1 R1`（L238）、L436 文字及 hwdef `PA9/PA10 USART1` 不符 → 判定 UART1，**到貨拍實板絲印確認**（`02` §2.0） |
| 電源 | **4V5**（ELRS 排針） | RX 的 5V/VCC 腳 | 手冊：FC BEC 5.2V 經二極體輸出至 4V5；ArduPilot Wiki：4V5 在只插 USB 時也有電。GPS／接收機一般 &lt;0.1A（手冊） |
| GND | **GND** | GND | |
| 協定 | UART1 → `SERIAL1` | CRSF | **必須用真 UART**；勿用 SBUS 墊跑 CRSF |
| 參數（高階） | `SERIAL1_PROTOCOL = 23`（RCIN） | | 詳見 `03`；`RC_OPTIONS` bit 13（ELRS 420k）等 |

> **禁止**把 ELRS 接到僅 SBUS 反相輸入而期望完整 CRSF／遙測（ArduPilot Wiki：CRSF/ELRS 需要真 UART）。

### 3.3 ESC（油門／可選電調遙測）

| 功能 | FC 側 | ESC 側 | 備註 |
|------|--------|--------|------|
| 油門信號 | **S3（PWM3）**＝Plane 預設 `SERVO3_FUNCTION=70` throttle | Signal | ArduPilot Wiki guide-four-channel-plane：預設 S1 aileron／S2 elevator／S3 throttle／S4 rudder；若改用 S1 須在 MP 改 `SERVOn_FUNCTION` |
| 備用／第二電機 | 依機型（例如 S1/S2 同 Group1 可跑 DShot） | — | DShot／PWM 同組須一致（見下 PWM 分組） |
| ESC 電源 | — | 電池主正負直通 ESC | 大電流不經 FC |
| ESC BEC | — | **紅線剪斷／不接 Vx** | 【R5】 |
| ESC 遙測（選） | 任一空閒 UART 的 **RX** 腳（例如 TELEM2/4 連接器的 `R4`＝UART4／SERIAL4） | ESC telemetry 線 | ArduPilot：`SERIALx_PROTOCOL=16`（ESC Telemetry）接 UART RX；SpeedyBee 手冊**未指定** ESC 遙測專用焊盤 → 專用腳位「未能確認」；非本專案必備 |

**PWM 分組（ArduPilot／手冊）：**  
Group1: PWM1–2；Group2: 3–4；Group3: 5–7；Group4: 8–10；Group5: 11–12（PWM12 預設 Serial LED）。混用 DShot／普通 PWM 時同組必須一致。

### 3.4 舵機輸出（Plane 典型固定翼）

| 舵面／功能 | 建議 PWM 口 | 電源 | 備註 |
|------------|-------------|------|------|
| 副翼 Aileron | S1（Plane 預設 SERVO1=4） | **Vx only** | 實際 `SERVOx_FUNCTION` 在 MP 設定 |
| 升降 Elevator | S2（預設 SERVO2=19） | **Vx only** | |
| 油門（ESC） | S3（預設 SERVO3=70） | ESC 自電池 | 見上；ESC 紅線不接 Vx |
| 方向 Rudder | S4（預設 SERVO4=21） | **Vx only** | |
| 襟翼／其他 | S5+ | **Vx only** | |
| 舵機電壓選擇 | PDB 跳線 | 4.9V／6V／7.2V | 手冊規格表：Servo BEC 4.9V 預設，4.5A 連續／5.5A 峰值 |

> SpeedyBee 絲印為 **S1…S11** 對應 **PWM1…PWM11**（LED = PWM12）。  
> **哪個 S 口綁 A/E/R：屬飛機配置，非板廠固定 — 於 Mission Planner Servo Output 核實，勿當成硬體絲印事實。**

### 3.5 電壓／電流感測（板載）

| 項目 | ArduPilot 參數名（Wiki／手冊） | 說明 |
|------|-------------------------------|------|
| 監視器類型 | `BATT_MONITOR = 4` | 啟用後重啟 |
| 電壓腳 | `BATT_VOLT_PIN = 10` | |
| 電流腳 | `BATT_CURR_PIN = 11` | |
| 電壓倍率 | `BATT_VOLT_MULT ≈ 11.05` | 手冊亦寫 ~11.0；**於 MP 校準核實** |
| 電流倍率 | `BATT_AMP_PERVLT ≈ 50` | hwdef（`@dbe7921`）L79 `HAL_BATT_CURR_SCALE 50` 已設為預設；Wiki 仍寫需自行修改（兩者不一致）→ **於 MP 核實** |
| 硬體能力 | 連續約 90A／峰值約 215A（手冊） | 依實際電調／線材降額 |

### 3.6 圖傳（獨立路徑）

| 項目 | 建議接法 | 禁止 |
|------|----------|------|
| 類比 VTX 電源（**本專案不用**，OpenHD 取代） | PDB 9V 墊／VTX BEC（跳線 5／9／12V） | **Vx 舵機軌** |
| OpenHD 機上端 | Pi＋網卡由外接 BEC 供電（R2） | Vx、FC 5V 墊、VTX BEC |
| 相機 | OpenHD CSI 鏡頭接 Pi（Zero 系列用 22-pin type B 排線，OpenHD First Time Setup）；類比相機本專案不用 | 從舵機分電 |
| SmartAudio／Tramp（選） | UART5 TX（Video 連接器內，Wiki） | 控制邏輯依 VTX；**圖傳斷線不得影響 RC** |
| 數位圖傳 | Digital VTX 連接器（SH1.0 6P），手冊列訊號 SBUS／GND／RX5／TX5／GND／9V（VTX 端 HDL／GND／TX／RX／GND／POWER） | 手冊：用外接 SBUS 接收機時斷開 HDL 與 SBUS 線；物理腳 1 方向仍需對板確認。**本專案圖傳為 OpenHD，不經此連接器** |

---

## 4. 機上 Pi（選配）接線原則

```
LiPo ──► 外接 BEC（≥3A；是否拆兩顆待網卡耗電）──► Pi 5V（GPIO pin 4／GND pin 6）＋ OpenHD 網卡（焊線）
              │
              └── GND 與 FC／電池共地（單點共地，避免地環路亂接）

Pi ←Ｘ→ FC 的 5V / 4V5 / Vx / LED 5V
Pi ←Ｘ→ 舵機紅線
Pi ──（可選）UART／USB ──► FC 僅作伴飛電腦（MAVLink），非飛控
```

---

## 5. 備援飛控建議（一段）

若 SpeedyBee F405 Wing／WING APP **缺貨**、或組裝時發現某版次絲印／BEC 與手冊不符，備援候選 **Matek F405-WTE**（ArduPilot 目標 **`MatekF405-TE`**）。**注意：mateksys.com 產品頁標題已標示「(EOL)」停產**（https://www.mateksys.com/?portfolio=f405-wte ），採購前須確認庫存，否則改選其他仍在產的 ArduPilot 固定翼板（本文件不臆測替代型號）。已核對規格（Matek Quick Start Guide PDF https://www.mateksys.com/downloads/Manual/F405-WTE_Manual.pdf ＋產品頁＋ArduPilot Wiki `common-matekf405-te`）：外設 BEC 5V 2A（峰值 3A，**USB 不供 5V**）、4V5 4.4–4.8V 800mA（USB 會供電）、Vx 舵機 BEC 5V 預設／6V／7.2V 跳線 8A 連續 10A 峰值、9V/12V VTX BEC 2A（9Vsw 可由 Relay GPIO81 開關）；UART：SERIAL1=USART1(TX1/RX1)、SERIAL2=USART3、SERIAL3=UART5(GPS1, TX5/RX5)、SERIAL4=UART4、SERIAL5=USART6、SERIAL6=USART2（TX2/RX2，`BRD_ALT_CONFIG=1` 後才是完整 UART，可跑 CRSF）。板載 ESP8285＋SX1281 可當 ELRS RX（需將 TX2→ERx、RX2→ETx 橋接，`SERIAL6_PROTOCOL=23`）；**產品頁警示：出廠預載 ELRS 出廠預設綁定**（出廠預設值，需更換）：到貨一律重刷唯一 binding phrase，文件只記「已重刷」（資安 E 系列）。USB 走外接 Type-C／蜂鳴器轉接板，D+/D− 經 JST-SH-6P 直連 MCU（hwdef `MatekF405-TE` L81–84 `OTG1`／`PA11 OTG_FS_DM`／`PA12 OTG_FS_DP`）＝原生 USB＋DFU 鍵，無橋接晶片。**勿套用 SpeedyBee 腳位。** 同系列 SpeedyBee **F405 WING APP** 與標準 Wing 在 ArduPilot 上同屬 `SpeedyBeeF405WING` 目標，可作同廠替代料號，仍須對該盒內手冊絲印確認。

### 5.1 USB 介面（主選板）

SpeedyBee F405 Wing／WING APP 的 USB-C（位於隨附 USB extender）為 **STM32F405 原生 USB（OTG_FS）**：ArduPilot hwdef `SpeedyBeeF405WING/hwdef.dat` L28 `SERIAL_ORDER OTG1…`、L114–116 `PA11 OTG_FS_DM`／`PA12 OTG_FS_DP`；手冊 p.1：按住 BOOT 上電進 DFU。手冊未提任何 CP210x／CH340 橋接晶片。

## 6. 組裝後必做（與 `02` 銜接）

- [ ] 目視：Pi／圖傳／舵機三路電源隔離符合 R2–R4  
- [ ] ESC 紅線未進 Vx  
- [ ] GPS TX/RX 交叉（T3/R3）、ELRS 在 ELRS 排針 T1/R1/4V5/GND（UART1）、SBUS 墊空置（本專案用 CRSF）  
- [ ] 所有標「未核實」焊點已對絲印拍照存檔  

