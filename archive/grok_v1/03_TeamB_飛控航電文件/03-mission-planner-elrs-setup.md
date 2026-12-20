# 03 — Mission Planner ＋ ExpressLRS 設定（Windows）

**飛控：** SpeedyBee F405 Wing／WING APP  
**韌體目標名：** `SpeedyBeeF405WING`（ArduPilot **Plane**，非 Copter）  
**RC：** ELRS → CRSF → **UART1（SERIAL1）**  
**版本原則：** 一律「下載當前穩定版」；**禁止**在本文件抄寫具體版號當出廠定值。  
**2026-09-25 修訂（Double E 來源核對）：** USB 介面、ELRS 排針絲印、Plane failsafe／RTL 參數表已依官方來源更正；來源總表見 `/workspace/fpv-handoff/xcheck/Double-E.md`。

---

## 1. Windows 環境準備

### 1.1 下載來源（官方）

| 軟體 | 官方來源（搜尋關鍵字／路徑） | 備註 |
|------|------------------------------|------|
| Mission Planner | ArduPilot 官網 → Downloads → Mission Planner | 安裝「當前穩定版」 |
| ExpressLRS Configurator | ExpressLRS 官方文件／GitHub Releases | 安裝「當前穩定版」；用於刷 TX／RX |
| ArduPlane 韌體 | https://firmware.ardupilot.org/ → **Plane** → **stable**（或當期穩定目錄）→ 資料夾 **`SpeedyBeeF405WING`** | 首次刷入建議用帶 bootloader 的 hex：檔名含 `with_bl`（例如 `arduplane_with_bl.hex`）；後續可用 `.apj` 經 MP 更新 |
| STM32 DFU 工具（選） | ST 官方 STM32CubeProgrammer，或 INAV／Betaflight Configurator 的 DFU 刷寫頁 | SpeedyBee 文件亦示範以 Configurator「Load Firmware [local]」刷入 |
| USB 驅動 | STM32 原生 USB：DFU 驅動（STM32CubeProgrammer 會安裝）＋ ArduPilot 虛擬 COM | 本板 USB 直連 STM32F405 OTG_FS，無 CP210x／CH340 橋接（見 1.2 來源） |

### 1.2 USB 驅動（已依來源核對）

**結論：SpeedyBee F405 Wing／WING APP 的 USB-C 為 STM32F405 原生 USB（OTG_FS），不是 CP210x／CH340 橋接晶片。**

- ArduPilot hwdef `libraries/AP_HAL_ChibiOS/hwdef/SpeedyBeeF405WING/hwdef.dat` L28 `SERIAL_ORDER OTG1 ...`、L114–116 `PA11 OTG_FS_DM OTG1`／`PA12 OTG_FS_DP OTG1`（USB D−/D+ 直接接 MCU 腳位）。本機副本：`/workspace/fpv-handoff/xcheck/sources/SpeedyBeeF405WING_hwdef.dat`。
- SpeedyBee F405 WING APP 手冊（2025-11-19 版，p.1）：「Press and hold the BOOT button while powering on to enter DFU mode for firmware flashing」；USB TYPE-C 位於隨附 USB extender（手冊 Package：8pin SH1.0 USB extender cable）。DFU 為 STM32 內建 ROM bootloader 走原生 USB。
- 手冊**未寫出**任何 USB 橋接晶片型號（CP210x／CH340 皆未提及）。

| 狀態 | Windows 裝置管理員應見 | 驅動 |
|------|------------------------|------|
| 按住 BOOT 上電（DFU） | Universal Serial Bus devices →「STM32 BOOTLOADER」 | STM32CubeProgrammer 安裝的 DFU 驅動（ArduPilot Wiki：Loading Firmware to Boards without an ArduPilot Compatible Bootloader） |
| 已刷 ArduPilot 正常開機 | 連接埠 (COM) 中的 ArduPilot／STM32 虛擬 COM（USB CDC） | Windows 內建 CDC；記下 COM 號 |

> **CP210x／CH340 驅動與本飛控無關**；僅在你另外使用外接 USB-TTL（例如刷 ELRS RX 的 UART 方式）且裝置管理員顯示該晶片時才安裝。

### 1.3 刷機前檢查

- [ ] 卸除螺旋槳；外設可先全拔（SpeedyBee 刷機說明建議無外設進 DFU）  
- [ ] 僅 USB 連接電腦；確認線材可傳資料（非僅充電線）  
- [ ] 已下載 **Plane／SpeedyBeeF405WING** 當前穩定檔，且首次為 **`arduplane_with_bl.hex`**（或同等 with_bl）  
- [ ] 確認選的是 **Plane**，不是 Copter／Rover  

---

## 2. 刷入 ArduPlane（高階步驟）

> 細節以 ArduPilot Wiki「Loading Firmware to Boards without an ArduPilot Compatible Bootloader」與 SpeedyBee「How to Flash Firmware for SpeedyBee F405 Wing APP」為準。

1. **進 DFU：** 按住板上 **BOOT** 鍵不放 → 插入 USB → 再釋放（或依手冊：按住 BOOT 同時上電）。裝置管理員應見 DFU 裝置。  
2. **選檔：** 使用 INAV Configurator／STM32CubeProgrammer／dfu-util 等，**Load local firmware** → 選 `SpeedyBeeF405WING` 目錄下的 **`arduplane_with_bl.hex`**（當前穩定版）。  
3. **Flash** → 等待成功提示 → 斷電重啟。  
4. **驗證：** 正常上電後應出現 COM 埠；開啟 Mission Planner → 選該 COM、波特率（常見 115200）→ Connect。  
5. **後續更新：** 已有 ArduPilot bootloader 後，可用 Mission Planner **Install Firmware**／載入 `.apj` 更新至「當前穩定版」，無需每次 DFU（除非變磚再 DFU）。

**常見失敗：** 刷了**不含** bootloader 的 hex、刷成 Copter、Mac／權限問題（社群建議改 Windows＋with_bl）。失敗時勿重複亂刷；核對檔名與目標資料夾 `SpeedyBeeF405WING`。

---

## 3. ExpressLRS：刷機與綁定（高階）

1. 開啟 **ExpressLRS Configurator**（當前穩定版）。  
2. 依手中 **TX 模組／內建 ELRS** 與 **RX** 型號選目標，刷入**匹配的**當前穩定韌體（同一 major 協定世代；綁定用語／UID 依 ELRS 當期文件）。  
3. **綁定：**  
   - 依 ELRS 文件進入 RX bind 模式（按鍵或上電時序）；或  
   - 使用 Binding Phrase（雙方相同 phrase）— **phrase 屬敏感資料，勿寫入本倉庫／備份公開目錄**（見 `02` 資安 M1-5）。  
4. 手台／TX 與 RX 鎖定後，再接到飛控 UART1 做 CRSF 設定。  
5. RX 失聯行為：Plane 官方建議接收機失聯時「no pulses」，送預設油門值 NOT recommended（https://ardupilot.org/plane/docs/apms-failsafe-function.html#throttle-failsafe-setup ）。ArduPilot 的 CRSF 解碼器不使用協定 failsafe 旗標（`AP_RCProtocol_CRSF.cpp` L248），失聯判定依「有效 RC 幀中斷超過 `RC_FS_TIMEOUT`」（ArduPlane `radio.cpp` L348–358）。ELRS 官方 Lua 說明中 RX 端失聯選項只有 **SBUS failsafe**（No Pulses／Last Pos，僅 SBUS 輸出）與 PWM 接收機 Failsafe Pos，**CRSF 輸出沒有可設的 RX 端失聯模式**（https://www.expresslrs.org/quick-start/transmitters/lua-howto/ ）；這些選項在 ELRS Lua 腳本 Receiver Options，不在 Configurator。CRSF 失聯時 RX 是否停止輸出幀：**未能確認**，以 `02` M1-1 台架實測為準。

---

## 4. ArduPilot：CRSF 串列設定（UART1）

硬體：ELRS RX 接 SpeedyBee 板上 **ELRS 排針，絲印 `T1 R1 4V5 GND`**（手冊 2025-11-19 版 p.1「ELRS receiver pin headers」；「TX1 RX1 shares the same signal as the ELRS/TBS receiver pin header」）。注意該排針供電是 **4V5**（FC BEC 經二極體，USB 插著時也有電），不是 5V 墊。手冊接線圖（Method 1／Part 6）中 `CH1 TX／CH2 RX／5V／GND` 標在接收機圖示旁，不是飛控排針絲印。交叉：FC T1 → RX 的 RX；FC R1 → RX 的 TX。**⚠ 手冊內部不一致**：同一份手冊的接線圖（pp.3–4）有 5 處把這組排針標成 `T4 R1`（本機 txt `sources/SpeedyBee_F405_WING_APP_Manual_EN_20251119.txt` L589、L1223、L1328、L1452、L1747），和 p.1 絲印 `T1 R1`（L238）、文字「TX1 RX1 shares the same signal as the ELRS/TBS receiver pin header」（L436）、ArduPilot hwdef（`PA9 USART1_TX`／`PA10 USART1_RX`，SERIAL1）不符。依 hwdef 與文字判定為 UART1；**到貨時拍實板絲印存檔確認（T1 或 T4）**，見 `02` §2.1 到貨檢查。

在 Mission Planner → **Config／Tuning** → **Full Parameter List**（或 Parameter Tree）：

| 參數 | 設定意圖 | 備註 |
|------|----------|------|
| `SERIAL1_PROTOCOL` | **23**（RCIN） | UART1 預設即 Serial RC；確認未被改掉 |
| `SERIAL1_BAUD` | 通常可自動；必要時 **115** | ExpressLRS 文件：失敗時設 115 |
| `RSSI_TYPE` | **3**（ReceiverProtocol） | 以 CRSF 提供 RSSI／LQ |
| `RC_OPTIONS` | 開啟 **bit 13**（ELRS 420k baud） | 建議再開 **bit 9**（抑制 ELRS CRSF rate 警告） |
| `RC_PROTOCOLS` | 一般可維持自動；若需可強制含 CRSF | 僅在自動偵測失敗時收緊 — **於 MP 核實** |
| `FLTMODE_CH` | **12**（ELRS Hybrid：CH12＝16 段） | 通道規劃見 **§9**（含 aux 46 安全通道、RTL、解鎖）；ArduPilot 預設是 8，須改 |
| `RC_OPTIONS` bit 1／bit 2 | bit 1＝**1**（Ignore MAVLink Overrides，CEO 裁定）；bit 2＝**0** | bit 1 **擋不住** override 封包刷新 RC 有效時間，見 §9.3 與 `02` M1-6 |
| `RC_OVERRIDE_TIME` | **0**（停用 override 值；**禁止 -1**） | 4.7.1 參數表：「0 will disable RC overrides, -1 will never timeout」；同樣擋不住刷新 |

設定後：**斷 USB／電池電源重啟** 再確認 Radio Calibration 有搖桿動作。

> ArduPilot 需 **4.1+** 才完整支援 CRSF（ELRS 官方 ArduPilot Setup）。實際飛控內建版本字串在 MP 連線後讀取 — **勿在本文件寫死版號**。

---

## 5. Plane Failsafe／RTL 參數名（已依官方 Plane 文件核對；數值在 MP 核實）

> **Plane 使用 `THR_FAILSAFE`／`THR_FS_VALUE`；`FS_THR_ENABLE`／`FS_THR_VALUE` 是 ArduCopter 參數，Plane 參數表不存在。**  
> 來源：https://ardupilot.org/plane/docs/parameters.html 、https://ardupilot.org/plane/docs/apms-failsafe-function.html 、ArduPlane `Parameters.cpp`（**Plane-4.7.1 tag commit `dbe792162d06cab66c3475fd5556bf7a120f119e`**，下稱 `@dbe7921`；本機副本 `/workspace/fpv-handoff/xcheck/sources/dbe7921/`）。韌體基準：SpeedyBeeF405WING Plane stable **4.7.1**（firmware.ardupilot.org `Plane/stable/SpeedyBeeF405WING/git-version.txt`）；下表名稱已在 Plane stable V4.7.1 參數表確認（`FS_SHORT_TIMEOUT` 除外，4.7 起不存在）。

| 參數名 | 專案意圖 | 官方值域／預設（引用） |
|--------|----------|------------------------|
| `THR_FAILSAFE` | 啟用 RC／油門失聯偵測 → 設 1 | 0 Disabled／1 Enabled／2 EnabledNoFailsafe；原始碼預設 1 |
| `THR_FS_VALUE` | 油門 failsafe 閾值，須低於正常最低油門 PWM | 925–2200；預設 950 — **數值於 MP 核實** |
| `RC_FS_TIMEOUT` | 收不到有效 RC 幀多久判定 RC failsafe | 0.1–10 s；預設 1 s — **於 MP 核實** |
| `FS_SHORT_ACTN` | 短失聯動作 | 0 CIRCLE/no change、1 CIRCLE、2 FBWA 零油門、3 Disable、4 FBWB；預設 0 — **於 MP 核實** |
| `FS_SHORT_TIMEOUT` | 僅 Plane V4.6 以前存在（預設 1.5 s）；V4.7 stable／latest 已移除 | 依刷入版本 MP 參數表 |
| `FS_LONG_TIMEOUT` | 長失聯門檻 | 1–300 s；預設 5 s。**計時起點是最後一幀有效 RC（關 TX 當下），不是短失聯觸發時**（`ArduPlane/system.cpp@dbe7921` L381–383：`tnow - last_valid_rc_ms > fs_timeout_long`；檢查頻率 3 Hz，`Plane.cpp` L101）— **於 MP 核實** |
| `FS_LONG_ACTN` | 長失聯 → **RTL = 1** | 0 Continue、1 ReturnToLaunch、2 Glide、3 Parachute、4 Auto、5 AUTOLAND（V4.7+）；預設 0（AUTO 中會繼續任務，故須設 1）。⚠ Failsafe 頁寫「The default setting for Long Failsafe action to take is RTL」，與參數表預設 0 不一致 → **必須明設 1** |
| `FS_GCS_ENABL` | GCS heartbeat 失聯；**MAVLink 走 OpenHD 時必須 0**，否則圖傳斷＝觸發 failsafe | 0 Disabled（預設）、1 Heartbeat、2 Heartbeat+REMRSSI、3 Heartbeat+AUTO |
| `RTL_ALTITUDE` | RTL 高度（m，相對 Home） | -1＝維持當前高度；原始碼預設 100 — **於 MP 核實**（舊名 `ALT_HOLD_RTL`〔單位公分〕在 V4.4.4 參數表存在，**4.5 起不存在**，改為 `RTL_ALTITUDE`） |
| `RTL_RADIUS` | RTL 盤旋半徑 | 0＝用 WP_LOITER_RAD；負值逆時針 |
| `RTL_AUTOLAND` | 回 Home 後是否自動降落 | 0 Disable（預設）；1/2 需 DO_LAND_START |
| `BATT_FS_LOW_ACT`／`BATT_FS_CRT_ACT` | 低電／極低電動作（選用，例：LOW=1 RTL） | 0 Warn、1 RTL、2 Land、3 Terminate、4 QLand、5 Parachute、6 Loiter to QLand、7 AUTOLAND or RTL |
| `BATT_LOW_VOLT`／`BATT_CRT_VOLT`／`BATT_LOW_MAH`／`BATT_CRT_MAH` | 觸發門檻（0＝停用；Plane 預設 0） | **數值於 MP 核實**；LOW 須高於 CRT |
| `BATT_LOW_TIMER`／`BATT_FS_VOLTSRC` | 低壓持續時間（預設 10 s）／電壓來源（0 Raw、1 Sag Compensated） | 進階，選用 |
| `RC_OPTIONS` bit 2 | **0**（不忽略接收機 failsafe 位元） | 4.7.1：「Ignore Receiver Failsafe bit but allow other RC failsafes if setup」。CRSF 在 4.7.1 本來就不送 FS 旗標（`AP_RCProtocol_CRSF.cpp@dbe7921` L248），但日後若改 SBUS 等帶 FS bit 的協定，bit 2＝1 會讓飛控無視失聯 → 維持 0 當防呆 |
| `SERIAL6_PROTOCOL` | **-1**（None，預設處置：關閉內建無線板 MAVLink 入口） | 4.7.1 參數表 -1＝None；板子 `defaults.parm@dbe7921` 出廠設為 **2**（MAVLink2），所以必須明改。替代：無線板切「wireless off」。其他未用 MAVLink 埠見 `02` §2.4 |
| `RC11_OPTION` | **46**（RC Override Enable；EdgeTX 固定 −100%＝LOW） | CEO 核准；見 §9 |
| `ARMING_RUDDER` | **0**（停用方向舵解鎖；Plane 預設 1） | 2026-09-25 CEO 裁定，只留 CH5（`RC5_OPTION=153`）解鎖；`AP_Arming.cpp@dbe7921` L83–84；飛前讀回確認 |

台架驗收步驟見 **`02-failsafe-rtl-checklist.md`**（含資安 M1：關發射機→Failsafe；拔圖傳→ELRS 仍控）。

---

## 6. GPS M10（連線後快速確認）

| 參數 | 意圖 |
|------|------|
| `SERIAL3_PROTOCOL` | GPS（5） |
| `SERIAL3_BAUD` | 依模組（常見 115）— **核實** |

HUD／狀態應見衛星數增加；羅盤若走 I2C，於 MP 做羅盤校準（遠離動磁）。

---

## 7. 建議操作順序（可打勾）

- [ ] 安裝 Mission Planner、ELRS Configurator（皆當前穩定版）  
- [ ] 安裝 STM32 DFU 驅動（STM32CubeProgrammer）；本板為原生 USB，不需 CP210x／CH340  
- [ ] DFU 刷入 `SpeedyBeeF405WING` 的 Plane **`with_bl`** 穩定檔  
- [ ] MP 連線成功，確認是 **ArduPlane**  
- [ ] ELRS TX／RX 刷機並綁定（phrase 不入庫）  
- [ ] RX 接 ELRS 排針（T1 R1 4V5 GND＝UART1）；設 `SERIAL1_PROTOCOL=23`、`RSSI_TYPE=3`、`RC_OPTIONS` bit 13（＋bit 9）  
- [ ] 依 **§9 通道表**設定 EdgeTX 混控與 `RCMAP_*`／`RCx_OPTION`／`FLTMODE_CH=12`  
- [ ] Radio Calibration；飛行模式通道與 `FLTMODE_CH` 一致；CH11 讀值約 1000（aux 46＝LOW）  
- [ ] `SERIAL6_PROTOCOL=-1`、`SERIAL2_PROTOCOL=-1`（見 `02` §2.4）  
- [ ] `ARMING_RUDDER=0`（CEO 裁定，只留 CH5 解鎖）；讀回確認，並試打右舵＋油門歸零**不會**解鎖  
- [ ] 設定 Plane failsafe：`THR_FAILSAFE=1`、`FS_LONG_ACTN=1`（RTL）、`FS_GCS_ENABL=0`（若 MAVLink 走 OpenHD）；其餘數值 MP 核實  
- [ ] 執行 `02` **資安 M1-1～M1-6** 台架驗收（M1-6 V3、V4 必過，V7 選做，CEO 裁定）並留紀錄  
- [ ] （選）電池／GPS／舵機輸出映射與試飛前檢查  

---

## 8. 參考連結（路徑會變，以官網當期為準）

- ArduPilot Plane — SpeedyBeeF405WING：`ardupilot.org/plane/docs/common-speedybeef405wing.html`  
- 韌體目錄：`firmware.ardupilot.org` → Plane → stable → `SpeedyBeeF405WING`  
- ExpressLRS — ArduPilot Setup：`expresslrs.org` → Quick Start → ArduPilot Setup  
- Plane Failsafe：`ardupilot.org/plane/docs/apms-failsafe-function.html`  
- SpeedyBee 刷機說明：SpeedyBee Zendesk「How to Flash Firmware for SpeedyBee F405 Wing APP」  
- SpeedyBee F405 WING APP 官方手冊（下載頁 https://www.speedybee.com/f405-wing-app-download/ → Online Preview → https://spcdn.speedybee.cn/cdn/199051892796428288.pdf ，2025-11-19 版；本機副本 `/workspace/fpv-handoff/xcheck/sources/`）  
- Plane 參數全表：`ardupilot.org/plane/docs/parameters.html`  

---

## 9. ELRS 通道表（Hybrid 開關模式）與 aux 46 安全通道（2026-09-25，CEO 核准 aux 46）

### 9.1 選定模式與依據
- **ELRS 開關模式：Hybrid**。它支援 50/150/250/500 Hz、D250/D500、F500/F1000 封包率；Full Res 模式只支援 100 Hz Full／333 Hz Full。**不選 Full Res 的主因**：Full Res 8ch 不傳 CH9–13（官方表為「-」），CH11 的 aux 46 送不出去；12ch Mixed 可傳 CH9–12，16ch Rate/2 可傳全部但每通道半速，且兩者都只能用 100／333 Hz Full（https://www.expresslrs.org/software/switch-config/ ，副本 `xcheck/sources/elrs_switch-config.txt`）。
  - 來源：https://www.expresslrs.org/software/switch-config/ （本機 `/workspace/fpv-handoff/xcheck/sources/elrs_switch-config.txt`，頁面標 ExpressLRS v4.1.0）。
- **Hybrid 各通道格式**（同一頁的摘要表）：
  - CH1–4：搖桿 10-bit，988–2012 µs，每個封包都送。
  - CH5（AUX1）：1-bit 2 段，當作 Arm，每個封包都送；約 1000 µs＝未解鎖，約 2000 µs＝解鎖。
  - CH6–11（AUX2–7）：3-bit 6 段，round-robin（輪流送）；輸出 1000／1275／1425／1500／1575／1725／2000 µs。
  - CH12（AUX8）：4-bit 16 段，round-robin；輸出 1000、1066 … 2000 µs。3 段開關的中位會變成 1533 µs。
  - CH13：Hybrid 不傳（表中為「-」）。
  - CH14：「2-pos Arm*」（v4.0 新增的解鎖方式）。
  - CH15：LQ%。CH16：RSSI%。
- round-robin 的更新率：以 150 Hz 為例，每個 AUX 通道約每 7 個封包送一次，約 22 Hz（同頁「Round Robin」說明）。這對模式開關夠用；aux 46 是固定值，不受影響。
- 為什麼不選 Wide：Wide 的 CH6–12 是 64 段，同頁寫 ArduPilot 搭 6 段選擇器時「channel outputs don't line up very well」。Hybrid 的 CH12 16 段，正好容納 Plane 的 6 段飛行模式。

### 9.2 通道表（ch1–16）

| CH | 功能 | ArduPilot 參數（4.7.1） | EdgeTX 來源（建議） | ELRS Hybrid 格式／更新 | 備註 |
|---|---|---|---|---|---|
| 1 | 副翼 Roll | `RCMAP_ROLL=1`（預設） | Ail 搖桿 | 10-bit 988–2012，每封包 | EdgeTX 通道順序設 **AETR** |
| 2 | 升降 Pitch | `RCMAP_PITCH=2`（預設） | Ele 搖桿 | 同上 | 無 |
| 3 | 油門 | `RCMAP_THROTTLE=3`（預設） | Thr 搖桿 | 同上 | 最低油門 PWM 須 > `THR_FS_VALUE`（950）。Hybrid 搖桿為 Normal Range 988–2012 µs（同頁表）；Full Res 模式的 CRSF Ext Limits 可表示 885–2115 µs，但 EdgeTX 在 ±100% 內仍輸出 988–2012 µs（`crsf_protocol.h`@`a60b68a` L20、L24）；只有開 EdgeTX 擴充行程（超過 ±100%）時才可能低於 950 誤觸 throttle failsafe，所以若日後改 Full Res，油門不可開擴充行程（2026-09-25 依軟體工程師更正） |
| 4 | 方向 Yaw | `RCMAP_YAW=4`（預設） | Rud 搖桿 | 同上 | 飛翼無方向舵時保留 |
| 5 | **解鎖（ELRS Arm＋FC Arm）** | `RC5_OPTION=153`（ArmDisarm〔4.2 and higher〕） | 2 段開關（−100＝未解鎖，+100＝解鎖） | 1-bit 2 段，每封包 | ELRS 官方要求 Arm 放 CH5（「PUT YOUR ARM ON THIS CHANNEL / AUX 1」）。飛控解鎖與 ELRS 解鎖放同一開關。**Plane 解鎖方式（`@dbe7921` 核對）**：153 HIGH→`arm(AUXSWITCH)`、LOW→`disarm`、MIDDLE 不動作（`RC_Channel.cpp` L1049–1063）；開機時開關已在 HIGH **不會**直接解鎖（L1024–1043 `init_position_on_first_radio_read` 對 ARMDISARM 回傳 true）。154 在 Plane 是「ArmDisarm with Quadplane AirMode」（L224），本機非 QuadPlane，不用。另有方向舵解鎖：`ARMING_RUDDER` 在 Plane 預設 **1＝ArmingOnly**（右舵＋油門歸零解鎖；`AP_Arming.cpp` L83–84、L141–146；副本 `sources/dbe7921/AP_Arming.cpp`）。兩者可並存、不衝突。**2026-09-25 CEO 裁定：`ARMING_RUDDER=0`，只留 CH5 一條解鎖路徑** |
| 6 | **RTL 開關** | `RC6_OPTION=4`（RTL） | 2 段開關 | 3-bit 6 段 RR（1000／2000） | HIGH（>1800）進 RTL；RR 延遲見 9.1 |
| 7 | 備用 | `RC7_OPTION=0` | 無 | 6 段 RR | 無 |
| 8 | 備用 | `RC8_OPTION=0` | 無 | 6 段 RR | 無 |
| 9 | 備用 | `RC9_OPTION=0` | 無 | 6 段 RR | 無 |
| 10 | 備用 | `RC10_OPTION=0` | 無 | 6 段 RR | 無 |
| 11 | **aux 46 安全通道** | `RC11_OPTION=46`（RC Override Enable） | 混控來源＝**MAX，權重 −100（固定 −100%）**，不綁任何開關 | 6 段 RR → 輸出 1000 µs | 1000 < 1200 → **LOW＝GCS override 停用**（見 9.3） |
| 12 | **飛行模式** | `FLTMODE_CH=12`；`FLTMODE1–6` | 6 段選擇器，或 3 段開關＋邏輯開關 | 4-bit 16 段 RR | 3 段開關會輸出 1000／1533／2000 → FLTMODE1／4／6。6 段時，EdgeTX 輸出要落在 Plane 區間：910–1230、1231–1360、1361–1490、1491–1620、1621–1749、1750–2049（4.7.1 參數表 FLTMODE1–6）。建議 FLTMODE 放 MANUAL／FBWA／CRUISE 或 FBWB／AUTO／**RTL**（兩條 RTL 路徑）／CIRCLE，由 MW 決定 |
| 13 | 不使用 | `RC13_OPTION=0` | 無 | **Hybrid 不傳** | RX 在這個通道輸出什麼：未能確認 → 不要指派功能 |
| 14 | 不使用 | `RC14_OPTION=0` | 無 | 「2-pos Arm*」（v4.0） | v4 解鎖方式的細節在該頁之外，**未能確認** → 不要指派 |
| 15 | 不使用（LQ%） | `RC15_OPTION=0` | 無 | LQ% 988–2012 | 不能當開關 |
| 16 | 不使用（RSSI%） | `RC16_OPTION=0` | 無 | RSSI% 988–2012 | `RSSI_TYPE=3` 走協定，不讀這個通道 |

- **衝突檢查**：CH5（解鎖）、CH6（RTL）、CH11（aux 46）、CH12（飛行模式）彼此不同，也都避開 CH13–16。舊文件「ELRS Hybrid 8 段常在 CH12」（本檔舊 L86、`02` 舊 L66）來自 ELRS 官方 ArduPilot Setup 頁（https://www.expresslrs.org/quick-start/ardupilot-setup/ ：「ELRS 8 position channel is on channel 12 (in hybrid switch mode) … FLTMODE_CH=12」；副本 `sources/elrs_ardupilot-setup.txt` L17–18）；但 Switch Configs 頁的表與 PWM 對照是 **16 段**。**ELRS 官方兩頁不一致**，以附 PWM 表的 Switch Configs 頁為準；`FLTMODE_CH=12` 兩頁一致。
- aux 46 為什麼放 CH11：CH6–11 的解析度和更新率完全相同，技術上任選一個都行。選最後一個 6 段通道，是為了把 CH6–10 留給飛手開關，降低誤把開關綁到安全通道的機會。**這是設計選擇，不是官方指定。**

### 9.3 aux 46 的語意（Plane 4.7.1，`@dbe7921` 原始碼逐行核對）
（版本對應：`dbe7921`＝commit `dbe792162d06cab66c3475fd5556bf7a120f119e`「Plane: version to 4.7.1」，即 https://firmware.ardupilot.org/Plane/stable/SpeedyBeeF405WING/git-version.txt 所列版本；2026-09-25 GitHub tag `ArduPlane-stable` 亦指向此 commit。以 `ArduPlane-4.7.1` 為名的 tag 以 API 查詢為 404，名稱未能確認。）

- 參數表：`RCx_OPTION` 46＝「RC Override Enable」（https://ardupilot.org/plane/docs/parameters-Plane-stable-V4.7.1.html ）。
- **LOW＝停用 GCS override**：
  - `RC_Channel.cpp` L1365–1380 `do_aux_function_rc_override_enable`：HIGH → `set_gcs_overrides_enabled(true)`；LOW → `false`；MIDDLE 不動作。
  - `RC_Channel.cpp` L520–536 `set_override()`：第一行（L522）`if (!rc().gcs_overrides_enabled()) return;`，在寫入 `last_override_time`（L533）和 `new_override_received()`（L535）**之前**就返回。所以 LOW 時，override 封包不會設 `has_new_overrides`，也就不會刷新 RC 有效時間。
  - `RC_Channel.cpp` L529：aux 46 通道本身不接受 GCS override。
- **開關位置判定**：`RC_Channel.cpp` L2031–2049 `read_3pos_switch`：<1200 µs＝LOW，>1800 µs＝HIGH（門檻見 `RC_Channel.h` L475–477）。CH11 輸出 1000 µs → LOW。
- **開機預設**：`RC_Channel.cpp` L2020–2027 `init_aux()`：讀不到有效開關位置時預設 LOW。所以 ELRS 還沒連上時，override 也是停用的。
- **ELRS 失聯後**：ChibiOS `RCInput::read()`（`AP_HAL_ChibiOS/RCInput.cpp` L90–101）回傳最後一幀的值（只有收到新幀才更新，L145–152），所以 CH11 維持 1000 µs＝LOW。
- **限制**：aux 46 只擋「經 `set_override()` 的路徑」（`RC_CHANNELS_OVERRIDE` 和 `MANUAL_CONTROL` 都走這條，`GCS_Common.cpp` L4210／L4220／L7434）。以台架 `02` M1-6 的 V3 驗證為準。
