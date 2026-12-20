# 交叉查核｜Double E（B 飛控航電）— Plane Failsafe／RTL 參數、飛控腳位與 USB

- **日期**：2026-09-25（Asia/Taipei）；網頁存取日期同日
- **規則**：每條結論附官方 URL 或「檔案路徑:行號」；查不到寫「未能確認」；不猜。
- **ArduPilot 原始碼基準（2026-09-25 16:0x 改釘）**：**Plane-4.7.1 tag** commit `dbe792162d06cab66c3475fd5556bf7a120f119e`（`git ls-remote` 確認 `refs/tags/Plane-4.7.1` 與 `ArduPlane-stable` 都指向它；下稱 `@dbe7921`；連結格式 `https://github.com/ArduPilot/ardupilot/blob/dbe792162d06cab66c3475fd5556bf7a120f119e/<path>#Lx`；本機副本 `sources/dbe7921/`）。舊版引用的 master `9f648cc` 已全部改釘：`Parameters.cpp` 行號在 L236 之後比 master 少 1（L1175 以後少 2），已逐一更新；`radio.cpp`、`config.h`、`defines.h`、`Parameters.h` L30–60／L276–279、`RC_Channels_VarInfo.h` L100–115、`AP_BattMonitor_Params.cpp`、`AP_RCProtocol_CRSF.cpp`、`AP_RCProtocol_Backend.h`、兩塊板的 hwdef（被引用的行）在兩個 commit 之間相同（`cmp`／`diff` 核對）。⚠ 資安專家.md §4-5 說「`Parameters.cpp:411` 在兩者之間相同」**不正確**：master 是 L412，4.7.1 是 L411。
- **韌體基準**：SpeedyBeeF405WING 的 Plane stable = **4.7.1**（https://firmware.ardupilot.org/Plane/stable/SpeedyBeeF405WING/git-version.txt ：`APMVERSION: ArduPlane V4.7.1`，commit dbe7921，2026-08-31 08:34 UTC+8）。參數以 **Plane stable V4.7.1 參數表** https://ardupilot.org/plane/docs/parameters-Plane-stable-V4.7.1.html 與 latest（V4.8.0 dev）https://ardupilot.org/plane/docs/parameters.html 交叉確認，兩者下列名稱一致。
- **本機來源副本**（供行號引用）：`/workspace/fpv-handoff/xcheck/sources/`（ArduPlane 原始碼、hwdef、SpeedyBee／Matek 官方 PDF 與文字檔、wiki 文字檔）。
- **注意**：`/workspace/vr-fpv/B-C-env-and-openhd-draft.md` 與 `C隊-資安注意清單…md` 在本次查核期間（15:45–15:46 UTC+8）被其他成員修改；§3 行號以**修改後**版本為準，並另列原始錯誤。

---

## 1) 結論摘要

1. **`FS_THR_ENABLE`／`FS_THR_VALUE` 是 ArduCopter 參數，Plane 不存在**（Copter 參數表有：https://ardupilot.org/copter/docs/parameters.html#fs-thr-enable-throttle-failsafe-enable ；Plane V4.5.0／V4.6.0／V4.7.0／V4.7.1／latest 參數表皆查無）。Plane 對應是 **`THR_FAILSAFE`（=1）＋`THR_FS_VALUE`（預設 950）**。
2. Plane RC 失聯鏈：`THR_FAILSAFE=1` → 無有效 RC 幀 > `RC_FS_TIMEOUT`（預設 1 s）或油門 < `THR_FS_VALUE` → 短失聯 `FS_SHORT_ACTN`（預設 0＝CIRCLE）→ 持續 `FS_LONG_TIMEOUT`（預設 5 s）→ 長失聯 `FS_LONG_ACTN`。**專案必須設 `FS_LONG_ACTN=1`（RTL）**；預設 0 在 AUTO/GUIDED 中會「繼續任務」。
3. `FS_SHORT_TIMEOUT` **4.7 起已移除**（4.6 有，預設 1.5 s）。`ALT_HOLD_RTL` **4.5 起不存在**（V4.4.4 參數表有，單位公分），RTL 高度是 **`RTL_ALTITUDE`**（m，原始碼預設 100）。
4. **`FS_GCS_ENABL` 必須 0**：MAVLink 經 OpenHD，圖傳斷＝心跳斷，會觸發 GCS failsafe 改模式，違反 `fs_video_loss_affects_control=false`。
5. ArduPilot CRSF 解碼器**不送協定 failsafe 旗標**（`AP_RCProtocol_CRSF.cpp@dbe7921` L248 `add_input(..., false, ...)`）；ELRS/CRSF 失聯只靠「有效幀中斷 > `RC_FS_TIMEOUT`」偵測。ELRS 官方 Lua 選項中 **CRSF 輸出沒有 RX 端失聯模式**（只有 SBUS failsafe 與 PWM Failsafe Pos）。
6. **SpeedyBee F405 Wing／WING APP USB = STM32F405 原生 USB（OTG_FS）＋ROM DFU**，無 CP210x／CH340。ELRS 排針絲印 **`T1 R1 4V5 GND`（UART1）**，供電 **4V5** 非 5V（原 01/03 寫錯）。
7. **Matek F405-WTE 官方產品頁標示「(EOL)」**；原生 USB（外接 Type-C 轉接板）；板載 ESP8285 ELRS **出廠預設綁定**（出廠預設值，需更換；到貨一律重刷唯一 binding phrase，文件只記「已重刷」）。
8. 已修正 `01`／`02`／`03`；隊友草稿 L153/L162/L390 已由軟體工程師自行修正，本次核對**正確**；仍有 L164／L165／L20／L25／L81／L389（uart_crsf 可定案）、L212（BLM8812EU 轉錄錯）、L246（官方用語不精確）、L370–376（§8 引文已過期）需處理。

---

## 2) Plane Failsafe／RTL 正確參數表

來源縮寫：**PL**＝https://ardupilot.org/plane/docs/parameters.html （錨點見各列）；**P471**＝https://ardupilot.org/plane/docs/parameters-Plane-stable-V4.7.1.html ；**FS**＝https://ardupilot.org/plane/docs/apms-failsafe-function.html ；**P.cpp**＝`ArduPlane/Parameters.cpp@dbe7921`（本機 `xcheck/sources/ArduPlane_Parameters.cpp`）。

| name | 用途 | 值／動作（官方原文要點）與預設 | 來源 URL／行號 |
|---|---|---|---|
| `THR_FAILSAFE` | RC／油門 failsafe 總開關 | 0 Disabled；1 Enabled（throttle < THR_FS_VALUE、失去有效 pulses/data、或接收機 FS bit）；2 EnabledNoFailsafe（偵測但不執行動作）。預設 1（`ThrFailsafe::Enabled`） | PL#thr-failsafe-throttle-and-rc-failsafe-enable；FS「This RC failsafe must be enabled by setting THR_FAILSAFE = 1」；P.cpp L406–411；`Parameters.h` L39–43 |
| `THR_FS_VALUE` | 油門 PWM 門檻 | 範圍 925–2200；預設 950；「well below the normal minimum」 | PL#thr-fs-value-throttle-failsafe-value；FS「Default is 950」；P.cpp L414–420 |
| `RC_FS_TIMEOUT` | 無有效 RC 幀多久判 RC failsafe | 4.7.1：0.1–10 s（4.6.0：0.5–10 s）；預設 1 s | PL#rc-fs-timeout-rc-failsafe-timeout；P471；FS「default = 1 sec」；`libraries/RC_Channel/RC_Channels_VarInfo.h@dbe7921` L107–113；Plane ReleaseNotes 4.7「RC_FS_TIMEOUT parameter support」 |
| `FS_SHORT_ACTN` | 短失聯動作 | 0 CIRCLE/no change（已在 AUTO/GUIDED/LOITER 不變）；1 CIRCLE；2 FBWA 零油門；3 Disable；4 FBWB。預設 0；FS 頁：RC failsafe 超過 0.5 s 進短失聯 | PL#fs-short-actn-short-failsafe-action；FS「RC Failsafe Operation」；P.cpp L438–443；`defines.h` L36–42 |
| `FS_SHORT_TIMEOUT` | （舊）短失聯計時 | **V4.6.0 有**（預設 1.5 s）；**V4.7.0／4.7.1／latest 無**；原始碼 `k_param_fs_timeout_short_unused` | https://ardupilot.org/plane/docs/parameters-Plane-stable-V4.6.0.html ；`Parameters.h@dbe7921` L278；https://raw.githubusercontent.com/ArduPilot/ardupilot/master/ArduPlane/ReleaseNotes.txt L703「Short failsafe simplified by removing FS_SHORT_TIMEOUT」 |
| `FS_LONG_TIMEOUT` | 短→長失聯時間 | 1–300 s，增量 0.5；預設 5 s | PL#fs-long-timeout-long-failsafe-timeout；P.cpp L452–459 |
| `FS_LONG_ACTN` | 長失聯動作 | 0 Continue（手動/穩定模式→RTL；AUTO/GUIDED→繼續）；1 ReturnToLaunch；2 Glide；3 Deploy Parachute；4 Auto；5 AUTOLAND（V4.7+；V4.6.0 無）。預設 0。**專案＝1** | PL#fs-long-actn-long-failsafe-action；FS 表；P.cpp L445–450；`defines.h` L44–51 |
| `FS_GCS_ENABL` | GCS 心跳 failsafe | 0 Disabled（預設）；1 Heartbeat；2 Heartbeat+REMRSSI；3 Heartbeat+AUTO；觸發後 FS_LONG_TIMEOUT 秒執行 FS_LONG_ACTN。**專案＝0** | PL#fs-gcs-enabl-gcs-failsafe-enable；FS「GCS Failsafe」；P.cpp L461–466 |
| `FLTMODE_CH` | 飛行模式通道 | 0–12；ELRS Hybrid 8 段在 CH12 | PL#fltmode-ch-flightmode-channel；https://www.expresslrs.org/quick-start/ardupilot-setup/ |
| `RC_OPTIONS` | RC 行為位元 | bit 2＝Ignore Receiver Failsafe bit（**本專案須 0**）；bit 9 Suppress CRSF mode/rate message for ELRS；bit 13 Use 420kbaud for ELRS；bit 1 Ignore MAVLink Overrides | PL#rc-options-rc-options；FS「by setting RC_OPTIONS bit 2…」 |
| `RTL_ALTITUDE` | RTL 目標高度（相對 Home） | 單位 m；-1＝維持當前高度；預設 `ALT_HOLD_HOME`=100 | PL#rtl-altitude-rtl-altitude；P.cpp L659–664；`config.h@dbe7921` L193–194 |
| `ALT_HOLD_RTL` | — | **4.5 起不存在**（V4.5.0／4.6.0／4.7.0／4.7.1／latest 參數表皆無）；**V4.4.4 參數表有**（「RTL altitude … centimeters」），4.5 改為 `RTL_ALTITUDE`（依資安專家指正，已核對） | https://ardupilot.org/plane/docs/parameters-Plane-stable-V4.4.4.html （`ALT_HOLD_RTL` 出現 2 次、`RTL_ALTITUDE` 0 次）；V4.5.0 表相反 |
| `RTL_RADIUS` | RTL 盤旋半徑 | m；0＝用 WP_LOITER_RAD；負值逆時針；預設 0 | PL#rtl-radius-rtl-loiter-radius；P.cpp L265–272 |
| `RTL_AUTOLAND` | 抵達後自動降落 | 0 Disable（預設）；1 Fly HOME then land via DO_LAND_START；2 直接去降落序列；3 OnlyForGoAround；4 via DO_RETURN_PATH_START | PL#rtl-autoland-rtl-auto-land；P.cpp L719–724 |
| `RTL_CLIMB_MIN` | RTL 初始最少爬升 | 0–30 m；預設 0 | PL#rtl-climb-min-rtl-minimum-climb；P.cpp L1175–1182 |
| `BATT_FS_LOW_ACT` | 低電動作 | 0 Warn only；1 RTL；2 Land；3 Terminate；4 QLand；5 Parachute release；6 Loiter to QLand；7 AUTOLAND or RTL；預設 0 | PL#batt-fs-low-act-low-battery-failsafe-action；FS「Battery Failsafe Actions」；`AP_BattMonitor_Params.cpp@dbe7921` L147–153 |
| `BATT_FS_CRT_ACT` | 極低電動作 | 同上（5＝Parachute）；預設 0；FS 建議 LOW=1 RTL、CRT=2 Land | PL#batt-fs-crt-act-critical-battery-failsafe-action；FS「Two-Stage Battery Failsafe」；同檔 L159–165 |
| `BATT_LOW_VOLT` | 低電壓門檻 | V；0＝停用；**Plane 預設 0**（Copter 10.5）；持續 BATT_LOW_TIMER 觸發 | PL#batt-low-volt-low-battery-voltage；FS；同檔 L10–14、L117 |
| `BATT_CRT_VOLT` | 極低電壓門檻 | V；0 停用；預設 0；須低於 LOW 否則 pre-arm 錯誤 | PL#batt-crt-volt-critical-battery-voltage；FS Note；同檔 L133 |
| `BATT_LOW_MAH`／`BATT_CRT_MAH` | 剩餘容量門檻 | mAh；0 停用；預設 0；FS 建議 LOW≈容量 20% | PL#batt-low-mah-low-battery-capacity、#batt-crt-mah-battery-critical-capacity；FS；同檔 L125、L141 |
| `BATT_FS_VOLTSRC` | 判定用電壓 | 0 Raw Voltage（預設）；1 Sag Compensated | PL#batt-fs-voltsrc-failsafe-voltage-source；同檔 L109 |
| `BATT_LOW_TIMER` | 低壓持續時間 | 0–120 s；預設 10；0 停用低壓錯誤 | PL#batt-low-timer-low-voltage-timeout；同檔 L102 |

**CRSF／RC failsafe 依據什麼判定？**
- Plane 判定＝(a) 油門 PWM < `THR_FS_VALUE`，或 (b) `millis() - last_valid_rc_ms > RC_FS_TIMEOUT`（`ArduPlane/radio.cpp@dbe7921` L333–358），或 (c) 支援的協定之 FS bit（FS：「like Sbus, FPort」）。
- **CRSF 不帶 FS bit**：`AP_RCProtocol_CRSF.cpp@dbe7921` L248 呼叫 `add_input(MAX_CHANNELS, _channels, false, …)`，第三參數 `in_failsafe` 固定 false（簽名見 `AP_RCProtocol_Backend.h@dbe7921` L128）。→ ELRS/CRSF 失聯＝**幀停止**被 (b) 偵測；若 RX 在失聯時仍輸出「有效」預設值，飛控**無法**判定失聯。
- FS 官方：接收機送預設油門值「NOT recommended…Setting the receiver to send "no pulses" is much preferred」；舊接收機只能送低油門時才用 THR_FS_VALUE 方案（FS#throttle-failsafe-setup、#older-receivers）。`RC_OPTIONS` bit 2 會忽略 FS bit（FS#radio-signal-failure Note）。
- 長失聯在 RC 恢復後**不會自動退出**，需用 `FLTMODE_CH` 切模式（FS#rc-failsafe-operation Note）。

**Copter 名稱說明（錯誤成因）**：`FS_THR_ENABLE`＝Copter「Throttle Failsafe Enable」：0 Disabled、1 always RTL、2（4.0+ 移除）、3 always Land、4 SmartRTL or RTL、5 SmartRTL or Land、6 Auto DO_LAND_START/DO_RETURN_PATH_START or RTL、7 Brake or Land；`FS_THR_VALUE`＝Copter 「channel 3 below which throttle failsafe triggers」，910–1100 µs（https://ardupilot.org/copter/docs/parameters.html#fs-thr-enable-throttle-failsafe-enable 、#fs-thr-value-throttle-failsafe-value ）。Copter 把「是否啟用＋動作」合在 FS_THR_ENABLE；Plane 拆成 THR_FAILSAFE（啟用）＋FS_SHORT_ACTN/FS_LONG_ACTN（動作）。

---

## 3) 錯誤對照

### 3.1 Double E 自己的檔（修改前行號，備份比對）

| file:line（修改前） | 錯的 | 應改為（已改） | 來源 |
|---|---|---|---|
| vr-fpv-avionics/02-failsafe-rtl-checklist.md:55 | `FS_THR_ENABLE` | `THR_FAILSAFE`=1 | PL#thr-failsafe…；Copter 參數表 |
| 02:56 | `FS_THR_VALUE` | `THR_FS_VALUE`（預設 950） | PL#thr-fs-value… |
| 02:57 | `FS_SHORT_ACTN／FS_LONG_ACTN（依版本）` 無值 | 明寫 `FS_LONG_ACTN=1`，補 `RC_FS_TIMEOUT`、`FS_LONG_TIMEOUT`、`FS_GCS_ENABL=0`、RTL_*、BATT_*；註 FS_SHORT_TIMEOUT 4.7 移除 | PL；P471；ReleaseNotes L703 |
| 02:102 | `ardupilot_params_to_verify: FS_THR_ENABLE, FS_THR_VALUE, …` | 見修改後 02:118 | 同上 |
| 02:26 | 台架等效「固定安全舵面＋油門失效値」 | 刪除；改為官方 Bench Testing 流程（短→長失聯模式切換） | FS#bench-testing-rc-failsafe、#throttle-failsafe-setup |
| 02:28 | M1-2 無參數前提 | 加 `FS_GCS_ENABL=0` 前提 | PL#fs-gcs-enabl… |
| 02:29（M1-3） | 「地面站僅 USB 可寫參數」 | 簽章只作用於非 USB 埠；USB 不受限；未簽章 GCS 仍收遙測；4.7+ `MAVx_OPTIONS` bit0=0 | https://ardupilot.org/plane/docs/common-MAVLink2-signing.html （「USB connections are unaffected」）；P471 MAV1_OPTIONS（V4.6.0 參數表無 MAVx_OPTIONS） |
| 02:48 | 要求設 RX 端失聯模式 | CRSF 無 RX 端選項 → `N/A（CRSF，由飛控偵測）`；禁止輸出預設值 | https://www.expresslrs.org/quick-start/transmitters/lua-howto/ （SBUS failsafe／Receiver Options） |
| 02:49 | uart_crsf「未核實」 | UART1＝絲印 T1 R1 4V5 GND | SpeedyBee 手冊（見 §4） |
| 03:20、24、30–35 | 「橋接晶片因版次可能不同」、CP210x／CH340 列表 | 原生 USB OTG_FS＋DFU；CP210x/CH340 與本板無關 | §4 |
| 03:74 | ELRS 接 `TX1／RX1／5V／GND` | 排針 `T1 R1 4V5 GND`，4V5 供電 | §4 |
| 03:99–106 | 無值、`FS_GCS_ENABL` 選用、`RC_FS_TIMEOUT` 定義不精確 | 完整表（03 §5） | §2 |
| 01:44、128–129、141–145 | 油門 S1 | Plane 預設 S1 aileron／S2 elevator／**S3 throttle**／S4 rudder | https://ardupilot.org/plane/docs/guide-four-channel-plane.html （SERVO1..4_FUNCTION 4/19/70/21） |
| 01:116–117 | 排針 `CH1 TX／CH2 RX／5V／GND`，電源 5V | 飛控絲印 `T1 R1 4V5 GND`；CH1 TX/CH2 RX/5V/GND 是手冊接線圖中接收機旁標示 | §4 |
| 01:132 | ESC 遙測「UART4」未註來源 | 任一空閒 UART RX＋`SERIALx_PROTOCOL=16`；手冊無專用焊盤＝未能確認 | https://ardupilot.org/plane/docs/common-esc-telemetry.html |
| 01:159 | 「載入後可能需改為 50」 | hwdef 已預設 50；Wiki 說法與 hwdef 不一致 | `SpeedyBeeF405WING/hwdef.dat@dbe7921` L79 vs wiki `common-speedybeef405wing`（本機 sources/ardupilot_common-speedybeef405wing.txt L349） |
| 01:189 | Matek 未提 EOL、USB、ELRS 預設 phrase | 補上 | §4.2 |

### 3.2 隊友草稿 `/workspace/vr-fpv/B-C-env-and-openhd-draft.md`（**未修改**；現行版本 15:45 UTC+8 行號）

| file:line | 現況 | 判定／應改為 | 來源 |
|---|---|---|---|
| :162 | 已改為 `THR_FAILSAFE`(=1)、`THR_FS_VALUE`(950)、`RC_FS_TIMEOUT`、`FS_SHORT_ACTN`、`FS_LONG_TIMEOUT`、`FS_LONG_ACTN`(=1)、`FS_GCS_ENABL`(=0)、`FLTMODE_CH`；註 4.7 無 FS_SHORT_TIMEOUT | ✅ 正確。**可補**（非錯）：`RTL_ALTITUDE`、`RTL_AUTOLAND`、`RC_OPTIONS` bit 2=0，與 02:118 對齊 | §2 |
| :390 | 已改為 Plane 名 | ✅ 正確 | §2 |
| :153 | 記錄原 Copter 名錯誤 | ✅ | PL |
| :164 | `elrs_rx_failsafe_mode`「待 Double E」 | 應改為：`N/A（CRSF 無 RX 端失聯選項；由飛控 RC_FS_TIMEOUT 偵測；RX 不得輸出預設值）` | ELRS lua-howto；FS |
| :165、:20、:25、:81、:389 | `uart_crsf` 腳位未核實不寫死 | 可定案：**UART1／SERIAL1，SpeedyBee 板上 ELRS 排針絲印 T1 R1 4V5 GND**（仍拍照對板） | SpeedyBee 手冊 p.1（sources/SpeedyBee_…txt L234–238、L436）；ArduPilot wiki SERIAL1→USART1 (Serial RC input) |
| :212 | `BLM8812EU | 5.8+ | 800mW` | 官方表為 `5.8 | +800mW`（「+」屬功率欄）→ 改 `5.8 | +800mW` | https://openhdfpv.org/hardware/wifi-adapters/ （Recommended WiFi Dongles 表） |
| :246 | 「官方要求獨立高品質 BEC（WiFi 卡一組、Raspberry 一組）」 | 部分正確：官方 wiring 頁原文是「solder power from a BEC or other 5v power supply, to the wifi adapter(s)」「use a quality BEC with at least 3A」「do power the raspberry pi through the GPIO pins…」；**「各一組」官方未明寫**→ 改為引用原文 | https://openhdfpv.org/hardware/wiring |
| :370–376 | 標「原清單第 8 節五點照引」 | C 隊 §8 已於 15:46 改版（L119–141 加前置參數表與新步驟），此處引文**過期** → 重新照引或改成「見 C 隊 §8」 | 本機 C隊…md:119–141 |
| :318–319 | 加 `FS_GCS_ENABL=0`、`THR_FAILSAFE=1`、`FS_LONG_ACTN=1` | ✅ | §2 |

### 3.3 資安清單 §8 與資安 bench 檔

| file:line | 內容 | 判定 | 來源 |
|---|---|---|---|
| fpv-handoff/C隊-資安注意清單-…-2026-09-24.md:112–116（**原版**，備份 `.bak-2026-09-25`） | 第 1 點「關 TX → 預期 Failsafe／RTL」無參數；未提短失聯先 CIRCLE、AUTO 下預設不 RTL；第 2 點未提 FS_GCS_ENABL | 原版不足（已由資安專家改版修正） | FS；PL |
| 同檔 :37（E2，現行） | THR_FAILSAFE=1→FS_SHORT_ACTN→FS_LONG_ACTN=1；no pulses；RC_OPTIONS bit2=0；FS_GCS_ENABL=0 | ✅ 與官方一致 | FS；PL |
| 同檔 :127–133（現行前置參數表） | THR_FAILSAFE 1、THR_FS_VALUE 950、RC_FS_TIMEOUT 1 s、FS_SHORT_ACTN 0/1 不可 3、FS_LONG_TIMEOUT 5、FS_LONG_ACTN 1、FS_GCS_ENABL 0 | ✅ | PL；P471 |
| 同檔 :134 | RC_OPTIONS bit2=0；建議 bit1=1 | ✅ 名稱正確（bit1＝Ignore MAVLink Overrides）；bit1=1 與「搖桿 RC override 備援」互斥（政策選擇，非錯） | PL#rc-options |
| 同檔 :135 | `MAVx_OPTIONS`（4.7+）bit0＝0 | ✅（V4.7.0/4.7.1 參數表有 MAV1_OPTIONS bit0「Accept unsigned MAVLink2 messages」；V4.6.0 無） | P471 |
| 同檔 :137 | 約 `RC_FS_TIMEOUT`＋0.5 s 進短失聯、type=1/reason=3、長失聯需切模式 | ✅ 與 FS 頁一致；註：參數表 FS_SHORT_ACTN 寫「triggered instantly」與 FS 頁「more than 0.5 seconds」不一致 → 延遲以台架實測 | FS；PL#fs-short-actn |
| 同檔 :138 | OpenHD `ENABLE_JOY_RC`=false | **〔第三輪更新〕已確認**是 OpenHD 地面端參數，位於 QOpenHD 的 GROUND (TMP) 區；預設值與搖桿拔除後飛控行為**未能確認**（官方標 TODO: validate） | https://openhdfpv.org/software-setup/joystick-rc ；§8-1 #2 |
| 同檔 :139 | 簽章只作用非 USB 序列埠；SpeedyBee `SERIAL6` 內建無線模組 | ✅ | common-MAVLink2-signing（「any non-USB serial port」「USB connections are unaffected」）；wiki SERIAL6→UART6 (internal wireless module, MAVLink2 telem) |
| fpv-handoff/xcheck/資安專家.md:39 | RC_FS_TIMEOUT 4.7 範圍 0.1–10、4.6 為 0.5–10 | ✅ | P471；parameters-Plane-stable-V4.6.0.html |
| 資安專家.md:41 | 4.7 移除 FS_SHORT_TIMEOUT；進 RC failsafe >0.5 s 進短失聯 | ✅ | ReleaseNotes L703；FS |
| 資安專家.md:123 | 建議改 02:28 M1-3 敘述（USB 不受簽章限制；加測 SERIAL6） | ✅ 已採納（02:29） | common-MAVLink2-signing |
| 資安專家.md:126 | CRSF 無自訂位置選項；若改 SBUS 選 No Pulses | ✅ | ELRS lua-howto |
| reports/build/make_deck.py:373 | 簡報風險列「02 列 FS_THR_ENABLE；03 指 THR_FAILSAFE → 待確認」 | 已確認：Plane＝THR_FAILSAFE；該列可改為「已修正」 | §2 |
| vr-fpv-avionics/02（修改後）:27–29 | M1-1／M1-2／M1-3 | 已依上列來源更新，M1 驗收項目保留 | — |

---

## 4) 飛控腳位與 USB 核對表

### 4.1 SpeedyBee F405 Wing／WING APP（ArduPilot 目標 `SpeedyBeeF405WING`）

來源：**SB-M**＝SpeedyBee 官方 F405 WING APP 手冊（官方下載頁 https://www.speedybee.com/f405-wing-app-download/ → Online Preview → https://spcdn.speedybee.cn/cdn/199051892796428288.pdf ，PDF 標題「20251119-F405 WING APP-电子EN」，4 大頁；本機 `sources/SpeedyBee_F405_WING_APP_Manual_EN_20251119.txt`，行號 L1–771＝p.1、L772–1147＝p.2、L1148–1561＝p.3、L1562–1836＝p.4）。**SB-W**＝https://ardupilot.org/plane/docs/common-speedybeef405wing.html （本機 `sources/ardupilot_common-speedybeef405wing.txt`）。**SB-H**＝`libraries/AP_HAL_ChibiOS/hwdef/SpeedyBeeF405WING/hwdef.dat@dbe7921`（本機 `sources/SpeedyBeeF405WING_hwdef.dat`）。
（舊 ArduPilot wiki 連結 store-fhxxhuiq8q.mybigcommerce.com 的手冊 PDF 與 speedybee.com 舊產品頁目前 404。）

| 項目 | 手冊絲印／定義 | ArduPilot | 來源 | 01/03 原寫法 |
|---|---|---|---|---|
| ELRS/CRSF RX | 「ELRS receiver pin headers」`4V5 GND T1 R1`；「TX1 RX1 shares the same signal as the ELRS/TBS receiver pin header」；規格「ELRS/CRSF receiver Supported, connected to UART1」 | SERIAL1→USART1 (Serial RC input, DMA)；PA9/PA10；`SERIAL1_PROTOCOL=23` 預設；ELRS 設 RC_OPTIONS bit 13 | SB-M L234–238、L436–437、L808–810；SB-W L307、L323–327；SB-H L84–86 | ❌ 01:116 寫 CH1 TX/CH2 RX/5V/GND、01:117 與 03:74 寫 5V → 已改 |
| SBUS | SBUS 排針（反相→RX2） | SERIAL2→USART2（RX 接反相 SBUS；BRD_ALT_CONFIG=1 可當 UART）；CRSF/ELRS 不可用 SBUS 腳 | SB-M L240–242、L812–814；SB-W L308、L321 | ✅ |
| GPS | 背面「GPS module connector SH1.0 6P」列 SDA/SCL/4V5/GND/TX3/RX3；「GPS solder pad definition doesn't fully correspond to the GPS connector definition」 | SERIAL3→UART3 (GPS) | SB-M L290–311、L478–480；SB-W L309；SB-H L97–99 | ✅（01 已補訊號清單；物理腳 1 方向仍需對板） |
| 類比 VTX | Analog VTX connector `VTX TX5 GND 9V`；pads `9V G T5 VTX` | UART5 TX 在 Video 連接器供 Tramp/SmartAudio | SB-M L143、L312–316；SB-W L339 | ✅ |
| 數位 VTX | Digital VTX connector SH1.0 6P：`SBUS GND RX5 TX5 GND 9V`（VTX 端 HDL GND TX RX GND POWER）；外接 SBUS RX 時斷開 HDL 與 SBUS | SERIAL5→UART5 (DJI air unit connector) | SB-M L296–304、L1610–1631；SB-W L311 | 原「腳序未核實」→ 已補手冊定義 |
| UART4 | Telemetry 連接器 `TELEM2/4`（T4 R4，GH1.25 6P） | SERIAL4→UART4 (User) | SB-M L162–197；SB-W L310 | — |
| UART6 | 內部接無線板（UART6 jumper） | SERIAL6→UART6 MAVLink2 telem，SERIAL6_BAUD=115 | SB-M L434–441；SB-W L312 | —（資安：額外 MAVLink 入口） |
| ESC 遙測 | **手冊未指定** | 任一 UART RX＋SERIALx_PROTOCOL=16 | https://ardupilot.org/plane/docs/common-esc-telemetry.html | 專用腳位＝**未能確認** |
| 馬達/舵機輸出 | 排針 `S1…S9`＋`S10 S11`，每路 `VX` 與 `G`；「PWM1-11」；「12x (11 motor outputs + 1 LED signal pad)」 | PWM1–12（PWM12=LED）；群組 1-2／3-4／5-7／8-10／11-12；Plane 預設 SERVO1..4＝A/E/T/R | SB-M L240–281、L806；SB-W L316–320；SB-H L120–133；guide-four-channel-plane | 01 已改油門→S3 |
| 電壓/電流 | PDB「Battery Voltage Sensor … 1K:10K」「Current Sensor 90A continuous, 215A peak」 | BATT_MONITOR 4、VOLT_PIN 10、CURR_PIN 11、VOLT_MULT 11.05、AMP_PERVLT 50（hwdef 預設 50；wiki 仍稱需自改） | SB-M L841–847；SB-W L349–;SB-H L67–79 | ✅（01 加註不一致） |
| FC BEC | 5.2V ±0.1V，2.4A 連續／3A 峰值；→5V pad 直出、→晶片與 4V5 經二極體、→LED 經自恢復保險絲 | wiki：4V5 在只插 USB 時也有電 | SB-M L729–738、L853–855；SB-W L333 | ✅ |
| Servo BEC (Vx) | 4.9V 預設／6V／7.2V 跳線，4.5A 連續／5.5A 峰值；勿把 ESC BEC 紅線接 Vx | — | SB-M L724–728、L862–865、L388 | ✅（手冊電源圖另寫「SERVO BEC 5V 5A」與規格表不一致，以規格表為準＝推論） |
| VTX BEC (9V) | 9V 預設／12V／5V 跳線，1.8A 連續／2.3A 峰值；TX800 需 5V | GPIO 81 控制 9V 腳斷電（RELAYx_PIN=81） | SB-M L367–380、L857–860；SB-W L343 | ✅ |
| **USB** | USB TYPE-C 在隨附 USB extender；「Press and hold the BOOT button while powering on to enter DFU mode」；**手冊未提任何橋接晶片** | `SERIAL_ORDER OTG1 …`；`PA11 OTG_FS_DM OTG1`、`PA12 OTG_FS_DP OTG1` ＝ STM32F405 **原生 USB**；DFU＝STM32 ROM bootloader | SB-M L335–354；SB-H L27–28、L114–116；https://ardupilot.org/plane/docs/common-loading-firmware-onto-chibios-only-boards.html （STM32CubeProgrammer 裝 DFU 驅動；裝置管理員見「STM32 BOOTLOADER」） | ❌ 03:24、34 寫「橋接晶片因版次不同／未核實」→ 已改為原生 USB |
| 附註 | wiki 誤植 `SERIAL11_PROTOCOL`（應為 SERIAL1）；手冊 S11 計時器 INAV 表寫 TIM12_CH2，ArduPilot hwdef 為 PB15 TIM1_CH3N（兩韌體映射不同，不影響接線） | — | SB-W L323；SB-M L895–；SB-H L132 | — |

### 4.2 Matek F405-WTE（ArduPilot 目標 `MatekF405-TE`）— 備援

來源：**MK-P**＝https://www.mateksys.com/?portfolio=f405-wte （本機 `sources/mateksys_f405-wte_page.txt`）；**MK-M**＝https://www.mateksys.com/downloads/Manual/F405-WTE_Manual.pdf （Quick Start Guide Rev 1.0 Apr.2022；本機 `sources/Matek_F405-WTE_Manual.txt`）；**MK-W**＝https://ardupilot.org/plane/docs/common-matekf405-te.html ；**MK-H**＝`hwdef/MatekF405-TE/hwdef.dat@dbe7921`。

| 項目 | 內容 | 來源 |
|---|---|---|
| **產品狀態** | 頁面標題「**(EOL)** Flight Controller F405-WTE」 | MK-P L2 |
| ELRS/CRSF | 外接 RX：TX2/RX2 ＋ `BRD_ALT_CONFIG=1`、`SERIAL6_PROTOCOL=23`、`SERIAL6_OPTIONS=0`；板載 ESP8285+SX1281 ELRS：橋接 TX2→ERx、RX2→ETx；**出廠預載 ELRS 2.x，binding phrase（出廠預設值，需更換；到貨重刷唯一 binding phrase）** | MK-M L441–448（p.4）；MK-W L450–454；MK-P L476 |
| UART | SERIAL0 USB；SERIAL1 USART1 (TX1/RX1)；SERIAL2 USART3 (TX3/RX3)；SERIAL3 UART5 GPS1 (TX5/RX5)；SERIAL4 UART4；SERIAL5 USART6；SERIAL6 USART2 (TX2/RX2) | MK-W L444–450；MK-H L81；MK-P（ArduPilot mapping） |
| GPS | 預設 SERIAL3＝UART5（TX5/RX5）；「GPS can work with any spare UART」 | MK-W L447；MK-M L343 |
| VTX／數位 VTX | 9V/9Vsw pads、VTX/C1/C2；DJI OSD 可用任一空閒 UART（MK-P 表 UART4 標 DJI OSD） | MK-M p.2–3；MK-P |
| ESC 遙測 | 手冊未指定專用焊盤 → **未能確認**（通用：任一 UART RX＋SERIALx_PROTOCOL=16） | common-esc-telemetry |
| 輸出 | S1–S11＋LED(PWM12)；群組 1/2、3/4、5-8、9、10、11、12；S9–S11 無 DMA | MK-M p.5；MK-W（Dshot 段） |
| 電壓/電流 | VBAT 1K:20K → BATT_VOLT_PIN 14、MULT 21.0；Curr → PIN 15、AMP_PERVLT 66.7；220A 感測（90A 連續） | MK-M L141–144；MK-H L153–164 |
| BEC | 5V 2A（峰值 3A，**USB 不供 5V**）；4V5 4.4–4.8V 800mA（USB 會供）；Vx 5V 預設／6V／7.2V，8A/10A；9V（12V 跳線）2A/3A，9Vsw GPIO81 | MK-M L19–21、L85、L113–115、L147–149；MK-P L58–65 |
| **USB** | 「USB/Beep Extender with Type-C(USB2.0)」，JST-SH-6P 轉接線含 D+/D−/4V5/Boot；「DFU Button: F405 DFU mode」；hwdef `SERIAL_ORDER OTG1…`、`PA11 OTG_FS_DM`、`PA12 OTG_FS_DP` ＝ 原生 USB；官方文件未提橋接晶片 | MK-M L14、L159、L210；MK-H L81–84 |

---

## 5) 已修改的檔案清單與修改摘要

備份：`/tmp/src/01.bak`、`02.bak`、`03.bak`（box 暫存）。

1. **`/workspace/vr-fpv-avionics/02-failsafe-rtl-checklist.md`**
   - L9 修訂註記；L27 M1-1 改為官方 Bench Testing 流程並刪「油門失效值」等效；L28 M1-2 加 `FS_GCS_ENABL=0` 前提；L29 M1-3 改正簽章範圍（USB 不受限、SERIAL6、MAVx_OPTIONS）。M1-1／M1-2 驗收本體保留。
   - L49 `elrs_rx_failsafe_mode`＝N/A（CRSF）＋官方依據；L50 `uart_crsf`＝UART1（T1 R1 4V5 GND）。
   - §2.3（L52–77）重寫為 Plane 參數清單（名稱＋官方值域＋預設＋4.7.1 基準），加 Copter 名稱警告與 CRSF 偵測機制說明。
   - §3/§4 低電、M1-1 流程與「RC 恢復需切模式」；§5 回報欄位 L117 `uart_crsf`、L118 `ardupilot_params_to_verify` 改為 Plane 名。
2. **`/workspace/vr-fpv-avionics/03-mission-planner-elrs-setup.md`**
   - L7 修訂註記；§1.1 USB 列、§1.2（L23–37）改為「原生 USB＋DFU」並附 hwdef／手冊來源；L69 RX 失聯行為改為官方依據（CRSF 無 RX 選項；Lua 非 Configurator）；L75 ELRS 排針 `T1 R1 4V5 GND`；§5（L94–117）完整 Plane failsafe/RTL 表（值域／預設／專案值）；§7 勾選項；§8 補官方手冊與參數表連結。
3. **`/workspace/vr-fpv-avionics/01-wiring-power-topology.md`**（Task 2 範圍）
   - L8 修訂註記；ASCII 圖油門改 S3；§3 來源補官方手冊 URL；GPS 連接器訊號；L117–118 ELRS 排針絲印與 4V5；L129–133 油門 S3／ESC 遙測；§3.4 Plane 預設 A/E/T/R；Servo BEC 規格；BATT_AMP_PERVLT 不一致註記；數位 VTX 連接器定義；§5 Matek（EOL、UART、BEC、USB、ELRS 預設 phrase）；新增 §5.1 USB；§6 勾選項。
4. **新增** `/workspace/fpv-handoff/xcheck/Double-E.md`（本檔）與 `/workspace/fpv-handoff/xcheck/sources/`（來源副本）。
5. **未修改**：`/workspace/vr-fpv/B-C-env-and-openhd-draft.md`（隊友檔）、C 隊資安清單、`00-README.md`。

---

## 6) 未能確認項

1. ELRS CRSF 序列接收機失聯時是否停止輸出 RC 幀（ELRS 官方文件無 CRSF 失聯條目）→ M1-1 台架實測。
2. 短失聯實際延遲：參數表「instantly」vs FS 頁「more than 0.5 seconds」；程式為 `throttle_counter` 累計 10 次（`radio.cpp@dbe7921` L238–245），`read_radio` 50 Hz（`Plane.cpp@dbe7921` L68）→ **原始碼推論約 +0.2 s**（資安專家同結論）。本檔舊版引 FS 頁寫「+0.5 s」→ **兩說並列，以台架實測為準**（`02` M1-1 t0–t3 欄位）。
3. RC_FS_TIMEOUT 在 4.7 以前的 Plane 是否被使用（ReleaseNotes 4.7 列「RC_FS_TIMEOUT parameter support」，但 4.5/4.6 參數表已有此名）。本專案用 4.7.1，不影響。
4. SpeedyBee／Matek 的 ESC 遙測專用焊盤（兩家手冊皆未指定）。
5. SpeedyBee GPS／數位 VTX 連接器的物理腳 1 方向（手冊圖有訊號清單，文字擷取無法保證排列方向）。
6. SpeedyBee 手冊電源圖「SERVO BEC 5V 5A」與規格表「4.9V、4.5A/5.5A」不一致之原因。
7. OpenHD `ENABLE_JOY_RC`：〔第三輪〕已確認是 OpenHD 地面端參數（QOpenHD GROUND (TMP)）；**預設值、搖桿拔除後飛控端行為仍未能確認**（§8-1 #2）。
8. 專案主選 ELRS RX 型號（RP3／Nano／EP1/EP2 為採購候選，未鎖定）是否 ESP 架構：製造商文件本次未核。

---

## 7) 對軟體工程師的回覆與挑錯

對象：`/workspace/fpv-handoff/xcheck/軟體工程師.md`（15:47 UTC+8 版）。

### 7.1 其對 Double E 的指控逐項判定

| # | 軟體工程師主張 | 判定 | 依據 |
|---|---|---|---|
| (a) | 02:L55–56、L102 `FS_THR_*` 是 Copter，應為 `THR_FAILSAFE=1`／`THR_FS_VALUE` | **同意** | P471／PL 無 FS_THR_*；Copter 參數表有；FS「THR_FAILSAFE = 1」。已改（02:58–59、02:118） |
| (b) | 02:L57、03:L104 缺值，應 `FS_LONG_ACTN=1`（0 在 AUTO 繼續任務） | **同意** | PL#fs-long-actn「continue in the auto mode if FS_LONG_ACTN is set to 0」；原始碼預設 0（P.cpp L450、defines.h L45）。已改 |
| (c) | 03:L105 `FS_GCS_ENABL` 應固定 0（MAVLink 經 OpenHD） | **同意** | FS「GCS Failsafe」：失去 heartbeat → FS_LONG_ACTN；MAVLink 經 OpenHD 見 C隊…md:25、:133。補充：SpeedyBee 內建無線模組 SERIAL6 也是 MAVLink 入口（SB-W L312），同樣不可依賴其心跳。已改 |
| (d) | 02:L48、03:L68：ELRS CRSF 沒有官方 RX 端失聯模式設定 | **部分同意**：「ELRS 官方 Lua 選項只有 SBUS failsafe（No Pulses／Last Pos，僅 SBUS 輸出）與 PWM Failsafe Pos，CRSF 無對應選項」＝**同意**（https://www.expresslrs.org/quick-start/transmitters/lua-howto/ ）。但「03:L68 方向正確」之外，CRSF 失聯時 RX 實際行為官方無條目＝**未能確認**，其檔 §2.2 也標未能確認，一致。另補：飛控端 CRSF 無 FS 旗標（`AP_RCProtocol_CRSF.cpp` L248），所以只能靠 RC_FS_TIMEOUT | 已改 02:49、03:69 |
| (e) | 02:L26 台架程序和官方建議衝突 | **同意** | FS#throttle-failsafe-setup「NOT recommended…"no pulses" is much preferred」；FS#bench-testing-rc-failsafe。已改 02:27 |
| — | 其草稿 L162、L390 已修 | **同意**（現行內容正確）；另見 §3.2 仍待修的 L164／L165／L212／L246／L370–376 | §3.2 |

### 7.2 其 §5.3 給 Double E 的 6 題 — 回答

1. **改 `THR_FAILSAFE=1`、`THR_FS_VALUE`？** 同意，已改。來源 P471、FS。
2. **`FS_LONG_ACTN` 填 1？** 是，1＝ReturnToLaunch。來源 PL#fs-long-actn。
3. **MAVLink 是否經 OpenHD？是否固定 `FS_GCS_ENABL=0`？** 依專案文件是（C隊…md:25「MAVLink（經 OpenHD 或 UART 旁路到飛控）」、:133）。同意固定 0；且 SpeedyBee SERIAL6 內建無線（預設 MAVLink2）也不得當心跳來源。來源 FS「GCS Failsafe」、SB-W L312。
4. **`elrs_rx_failsafe_mode` 設哪個選項？** CRSF 輸出無選項 → 欄位改 `N/A（CRSF，由飛控偵測）`；只有改用 SBUS 輸出時才選 **No Pulses**（Last Pos 會帶 FS bit，須 `RC_OPTIONS` bit 2=0）。來源 ELRS lua-howto「SBUS failsafe」段；FS。
5. **刷 4.7.1？台架時序？** SpeedyBeeF405WING stable＝4.7.1（git-version.txt）。台架期望：關 TX（t0）→ 約 `RC_FS_TIMEOUT`（1 s）＋約 0.2 s（原始碼；FS 頁寫 >0.5 s，兩說並列）→「Throttle failsafe on」＋`FS_SHORT_ACTN`（MANUAL 下切 CIRCLE，訊息「RC Short Failsafe: switched to CIRCLE」，`events.cpp@dbe7921` L104–108）→ **關 TX 後**約 `FS_LONG_TIMEOUT`（5 s；起點是最後一幀有效 RC，`system.cpp@dbe7921` L381–383）→「RC Long Failsafe On: switched to RTL」（L240）；恢復 TX 後需切 `FLTMODE_CH`。精確秒數以實測為準（參數表寫 instantly、FS 頁寫 0.5 s，不一致）。來源 FS、PL、ReleaseNotes L703。
6. **USB 搖桿主控：(a2) EdgeTX Trainer 還是 (c1) ELRS MAVLink？主選 RX 是 ESP 嗎？**
   - Double E 立場：**主控維持 ELRS 實體遙控器（c2）；若必須搖桿，傾向 (a2) EdgeTX Trainer**，因飛控端 CRSF／failsafe 設計完全不變。EdgeTX Trainer 官方模式有 Master/Jack、Master/SBUS Module、Master/CPPM Module、**Master/Serial（AUX 序列埠 SBUS trainer，手冊正文即有，不只 issue）**、Master/Bluetooth、Master/Multi、Master/CRSF（https://manual.edgetx.org/color-radios/model-settings/model-setup/trainer ）。USB HID→PPM/SBUS 轉換器無官方產品，型號未定＝未能確認。
   - **(c1) 目前不建議**：ELRS 官方「Enabling MAVLink forces the use of Hybrid or 16ch/2…Wide not supported」「telemetry ratio of 1:2」「STM32 based hardware cannot support running MAVLink mode」、最低韌體 TX/RX 3.5.0、TX Backpack 1.5.0；FC 設 `SERIALx_PROTOCOL=2`、`SERIALx_BAUD=460`、`RSSI_TYPE=5`（https://www.expresslrs.org/software/mavlink/ ）。這會推翻 03 §4 的 `SERIAL1_PROTOCOL=23` 設計；**c1 已由 CEO 排除**（`軟體工程師.md` §8.5 D6、§9；資安專家 §4-5 第 2 點），本題**已排除**，不再追查。另外其上行 MAVLink 頻寬 333Hz Full 約 735 B/s（同頁表）。
   - **主選 RX 是否 ESP？** 主選型號**未鎖定**（採購候選：RadioMaster RP3／Nano／HappyModel EP1/EP2，見 `fpv-tw-procurement-2026-09-24.md:53`、`E-M0-購物車草稿-2026-09-24.md:86`）。ELRS 官方判別法：「if the RX/TX have WiFi, then it is ESP based」（ELRS mavlink 頁）。個別型號是否 ESP：本次未查製造商文件＝**未能確認**。唯一已確認的是 Matek F405-WTE 板載 RX 為 ESP8285（MK-M p.4），但該板 EOL。

### 7.3 挑錯（其檔本身）

| # | 位置（軟體工程師.md） | 問題 | 應改為 | 來源 |
|---|---|---|---|---|
| 1 | §1.6（L83–95）Ground 選 Pi 4B | **缺供電需求**：Raspberry Pi 官方 Pi 4B 建議電源 **3.0A**（5.1V，官方 3A USB-C/15W 電源），**下游 USB 總電流上限 1.2A**；Pi 5 建議 **5.0A（27W）**，只有 5V/5A 電源下 USB 下游才給 1.6A，其他電源限 600mA。地面站接 RTL8812AU 類高功率網卡（官方表 500mW）時可能超出 USB 供電；OpenHD 官方要求網卡另焊 BEC/5V 供電、BEC ≥3A、Pi 經 GPIO 供電 | §1.6 風險加「Ground Pi 4B 用官方 3A 電源；網卡依 OpenHD wiring 頁另行供電，勿靠 Pi USB」；各網卡實際耗電＝未能確認 | https://www.raspberrypi.com/documentation/computers/raspberry-pi.html （Power supply、Typical power requirements 表：Pi 4B 3.0A/1.2A；Pi 5 5.0A/1.6A(600mA if 3A PSU)；「The Raspberry Pi 5 provides 1.6A … when connected to a power supply capable of 5A」）；https://www.raspberrypi.com/products/raspberry-pi-4-model-b/specifications/ （5V DC via USB-C minimum 3A）；https://www.raspberrypi.com/products/raspberry-pi-5/ （5V/5A、27W）；https://openhdfpv.org/hardware/wiring |
| 2 | §1.5（L69–79）網卡只談 ASUS USB-AC56 | 內容正確（官方表 5.8-2.4*、500mW、RTL8812AU、「most popular choice」），但**漏列官方 Supported Chipsets（Since 2.6.3）**：RTL8812AU、RTL8814AU、RTL8811AU、**RTL8812BU**、**RTL8812EU**；交接書選的 ALFA AWUS036ACH（RTL8812AU，2x RP-SMA）也在官方推薦表；BLM8812EU（RTL8812EU，+800mW）官方警示無 FCC/CE。另 RTL8811AU（Netgear A6100）列在「without STBC/LDPC」附表 | 補官方晶片清單並對到專案實際料號 | https://openhdfpv.org/hardware/wifi-adapters/ |
| 3 | §2.1 L108 `THR_FS_VALUE` 以「ELRS 通道範圍 988–2012us」佐證 | 該數字出自 ELRS **PWM 接收機**頁（Failsafe values 988–2012us），不是 CRSF→ArduPilot 的 PWM 映射；~~CRSF 在 FC 上的 PWM 範圍 ELRS 文件未給＝未能確認~~ **〔更正，接受軟體工程師反駁〕**：ELRS 官方 repo 有定義：`src/include/crsf_protocol.h`（master `a60b68a`）L20 `CRSF_CHANNEL_VALUE_STD_MIN 172 // 988us`、L24 `CRSF_CHANNEL_VALUE_STD_MAX 1811 // 2012us`（另 L13 `US_CHANNEL_VALUE_STD_MIN 988`、L15 `…STD_MAX 2012`）；ArduPilot 解碼用 TBS 公式 `(x-992)*5/8+1500`（`AP_RCProtocol_CRSF.cpp@dbe7921` L409–410），172→約 988、1811→約 2012，一致。ELRS switch-config 頁也寫 Hybrid 搖桿「Normal Range 988us to 2012us」。**但**這仍不是 `THR_FS_VALUE` 的「佐證」：原引的 PWM 接收機頁出處錯誤仍成立；而 E.Limits／Full Res 模式下最低可到 880／885 µs（L12；switch-config「CRSF Ext Limits 885–2115」），低於 950 | 維持「以 MP Radio Calibration 實測最低油門須高於 THR_FS_VALUE」，並加註 Hybrid 988–2012、Full Res 885–2115 | 同左；https://www.expresslrs.org/software/switch-config/ |
| 4 | §2.2 L161（01:L155–159）「該頁也說 AMP_PERVLT 要從預設值改」判 ✅ | ArduPilot hwdef 已把 `HAL_BATT_CURR_SCALE` 預設為 50，wiki 說法過期；應標「wiki 與 hwdef 不一致，MP 核實」 | — | SB-H L79；SB-W L349 |
| 5 | §2.2 L159–160、§5.3 題 4 | 未注意 01/03 的 **ELRS 排針供電 5V 與絲印 CH1/CH2** 錯誤、03 **USB 橋接晶片**錯誤（其核對表全標 ✅ 或未列） | 見本檔 §3.1、§4.1 | SB-M L234–238；SB-H L114–116 |
| 6 | §3.3 選項 (a2) 引 EdgeTX issue 當 Master/Serial 依據，稱「等級低於手冊」 | EdgeTX 官方手冊 Trainer 頁正文已列「Master / Serial - …auxiliary serial port configured for SBUS trainer input」，可升級為 A 級來源 | — | https://manual.edgetx.org/color-radios/model-settings/model-setup/trainer |
| 7 | §1.3 P5-6「Pi 5 規格只列 4Kp60 HEVC decoder」 | 與 Raspberry Pi 官方產品頁一致（Pi 4B 規格頁則列 H264 1080p60 decode）；推論「Pi 5 需軟解 H.264」仍屬推論，保留標示即可（非錯） | — | rpi5／rpi4 產品頁 |
| 8 | §4（L233）草稿 L212 未列入修正 | 草稿 L212 `BLM8812EU | 5.8+ | 800mW` 與官方 `5.8 | +800mW` 不符；L246「WiFi 卡一組、Raspberry 一組 BEC」官方未明寫 | 見 §3.2 | OpenHD wifi-adapters、wiring |
| 9 | §4 未處理草稿 L370–376 | 草稿仍宣稱「原清單第 8 節五點照引」，但 C 隊 §8 已改版 | 重新照引或改為交叉引用 | C隊…md:119–141 |

同意的部分（查證無誤，不列錯）：Pi 5 未在 OpenHD Ground/Air 表（https://openhdfpv.org/hardware/raspberry/ ，Ground：CM4、4B、3B+、3B、CM3+）；Raspberry Pi 官方「Versions older than Bookworm do not [work with Pi 5]」；ASUS USB-AC56 官方表資料；4.7.1 基準與 ReleaseNotes L699/L703；ELRS MAVLink 模式限制與 735 B/s；ELRS Trainer 需 V4、TX Backpack 1.5.2+、EdgeTX 2.11+（https://www.expresslrs.org/software/trainer-input/ ）。

---

## 8) 第三輪（2026-09-25 約 15:55–16:30 UTC+8）：資安專家／軟體工程師審查的查證與套用；CEO 裁定事項

原始碼一律引 `@dbe7921`（Plane-4.7.1 tag），副本在 `sources/dbe7921/`。

### 8-1 資安專家 §4 的七項（`資安專家.md` L143–227）

| # | 要求 | 查證 | 判定 | 套用位置 |
|---|---|---|---|---|
| 1 | M1-1 加 t0–t3＋AUTO 一次；短失聯約 `RC_FS_TIMEOUT`＋0.2 s；Failsafe 頁「長失聯預設 RTL」vs 參數表預設 0 | `Plane.cpp` L68／L69／L101（50／50／3 Hz）；`radio.cpp` L238–245（計數 10 次）；`system.cpp` L411–420；`events.cpp` L21–108。Failsafe 頁 L128 原文「default … is RTL」；V4.7.1 參數表 `FS_LONG_ACTN` 預設 0 | **部分同意**：約 +0.2 s、AUTO 測試、明設 1 都同意。**不同意** 「t3−t2 ≈ `FS_LONG_TIMEOUT`」：`system.cpp` L381–383 的長失聯條件是 `tnow - last_valid_rc_ms > fs_timeout_long`，**起點是最後一幀有效 RC（≈t0）**，所以應為 **t3−t0 ≈ `FS_LONG_TIMEOUT`**（預設設定下 t3−t2 約 3.8 s） | 02 M1-1（L27 之後的子項）、02 §2.3 `FS_LONG_TIMEOUT`／`FS_LONG_ACTN`、03 §5 |
| 2 | `ENABLE_JOY_RC` | https://openhdfpv.org/software-setup/joystick-rc （最後更新 2025-07-30；副本 `sources/openhd_joystick-rc.txt`）原文「In QOpenHD, navigate to the OpenHD settings page, specifically the GROUND (TMP) section. Set ENABLE_JOY_RC to true.」；拔搖桿後「triggering a failsafe on supported Flight Controllers (TODO: validate)」 | **同意**：屬於 **OpenHD 地面端參數，位於 QOpenHD 的 GROUND (TMP) 區**。預設值：官方頁未寫 → **未能確認**；搖桿拔除後飛控端行為：官方自己標「TODO: validate」→ **未能確認** | 本檔 §6 舊「未能確認」改依此列；02 M1-6 源頭檢查 |
| 3 | 03 §5 表與 02:118 補 `RC_OPTIONS` 列 | `RC_Channels_VarInfo.h` L96 bitmask（bit 1 Ignore MAVLink Overrides、bit 2 Ignore Receiver Failsafe bit…）；`AP_RCProtocol_CRSF.cpp` L248 | **同意** | 03 §4 表（bit 1／bit 2 列）、03 §5 表（bit 2 列）、02 §2.3、02 回報欄位 |
| 4 | `ALT_HOLD_RTL`「不存在」→「4.5 起不存在」 | V4.4.4 參數表有 `ALT_HOLD_RTL`（centimeters）、無 `RTL_ALTITUDE`；V4.5.0 相反 | **同意** | 本檔 §1 第 3 點、§2 表；02 §2.3；03 §5 |
| 5 | 02／03 以 `SERIAL6_PROTOCOL=-1` 當預設處置 | V4.7.1 參數表 `SERIAL6_PROTOCOL` -1＝None；**另查到**板子 `defaults.parm@dbe7921` 設 `SERIAL6_PROTOCOL 2`（出廠就開 MAVLink2），`SERIAL2` 在程式預設也是 MAVLink2（`AP_SerialManager.cpp` L61） | **同意，並擴大**：SERIAL2、SERIAL5 也設 -1 | 02 §2.3、§2.4（序列埠盤點表）、§2.0；03 §5 |
| 6 | 刪除字面出廠綁定用語 | 本檔、01、ProductTeam.md、02、03 全部 `rg` 為 0 筆 | **同意**，已改成「出廠預設綁定（出廠預設值，需更換；到貨重刷唯一 binding phrase）」 | 本檔 §1 第 7 點、§4 Matek 列；01 Matek 段；02 §2.0 |
| 7 | 行號改釘 `dbe7921` | `git ls-remote`：`refs/tags/Plane-4.7.1` = `dbe792162d06…`；firmware.ardupilot.org git-version.txt 同一 commit | **同意**；但對方說「`Parameters.cpp:411` 兩者相同」**不正確**（master L412） | 本檔全檔（見檔頭）、02、03、01 |

### 8-2 軟體工程師 §8 的六項（`軟體工程師.md` L322–384）

| # | 主張 | 查證 | 判定 |
|---|---|---|---|
| 1 | 移除字面綁定用語，改寫「出廠預設值，需更換」 | 同 8-1 #6 | **同意，已做**（第一個處理） |
| 2 | 手冊接線圖 5 處印「T4 R1」，與 hwdef UART1 不符 | 手冊 txt L589、L1223、L1328、L1452、L1747 確實是 `T4 R1`（PDF pp.3–4 接線圖，`pdftotext -bbox` 確認 T4 與 R1 並排在 4V5 旁）；p.1 L238 是 `T1 R1`；L436「TX1 RX1 shares the same signal as the ELRS/TBS receiver pin header」；hwdef `PA9 USART1_TX`／`PA10 USART1_RX` | **同意**。判定仍是 UART1（hwdef＋文字），但手冊自相矛盾 → **到貨拍實板絲印確認** | 01 §3（ELRS 表）、03 §4、02 §2.0／§2.2 |
| 3 | 改釘 4.7.1，`Parameters.cpp` 行號與 master 不同 | 同 8-1 #7 | **同意** |
| 4 | 短失聯延遲：我方 +0.5 s vs 資安 +0.2 s | 4.7.1 原始碼 → 約 +0.2 s（9–10 × 20 ms）；+0.5 s 是我方引 Failsafe 頁文字 | **兩說並列，台架定案**（02 M1-1）。原始碼推論傾向 0.2 s |
| 5 | 本檔 L222「c1 failsafe 路徑未能確認」→「已排除」 | CEO 已排除 c1 | **同意，已改** |
| 6 | 988–2012 有 ELRS `crsf_protocol.h` L20、L24 佐證 | ELRS 官方 repo master `a60b68a`：L20 `CRSF_CHANNEL_VALUE_STD_MIN 172 // 988us`、L24 `…STD_MAX 1811 // 2012us`（副本 `sources/elrs_crsf_protocol_a60b68a.h`）；ArduPilot 換算 `AP_RCProtocol_CRSF.cpp` L409–410 一致 | **部分同意**：「ELRS 文件未給」撤回並更正（§7.3 第 3 列）。但 Full Res／E.Limits 下最低 880–885 µs，所以 988 不是固定下限；「PWM 接收機頁出處錯」仍成立 |

### 8-3 M1-6：GCS 持續送 RC override（CEO 新增的 M1 必測項）

- **原始主張出處**：`軟體工程師.md` L382（§8.5）、§9 L394–395、L408；其草稿 `vr-fpv/B-C-env-and-openhd-draft.md` §3.4（L169–188）；資安專家 §12（L566 起）。
- **Double E 獨立查證（`@dbe7921`）：主張成立，後果是「不進 failsafe、凍結舵面」，比「延後」更嚴重。** 逐行路徑：
  1. `GCS_Common.cpp` L4179 只檢查 `sysid_is_gcs`。
  2. L4210／L4220 → `RC_Channel.cpp` L520–536 `set_override()`：只有 L522 `gcs_overrides_enabled()`（aux 46）與 L529 兩道檢查；L535 `new_override_received()`。
  3. `RC_Channels.cpp` L87–111：`has_new_overrides` 為真，所以不在 L92 提前返回。
  4. `RC_Channel.cpp` L305–307：bit 1＝1 時讀 `hal.rcin->read()`。
  5. ChibiOS `RCInput.cpp` L90–101：回傳 `_rc_values`；該值只在 L145–152 收到新幀時更新 → 是**舊值**。
  6. `radio.cpp` L120–133：`read_input()` 為真，舊油門 > `THR_FS_VALUE` → L132 刷新 `last_valid_rc_ms`。
  7. L348–356：`rc_failsafe_active()` 不成立。
  - `MANUAL_CONTROL` 經 `GCS_Common.cpp` L7434 走同一個 `set_override()`。
- **CEO 規格裡「bit1」的意思**：軟體工程師原文（`軟體工程師.md` L394「`RC_OPTIONS` bit 1＝**1**（忽略 MAVLink override）」；草稿 L176）指的是 **`RC_OPTIONS` bit 1＝「Ignore MAVLink Overrides」**（`RC_Channels_VarInfo.h` L96；V4.7.1 參數表同）。這和測試目的**不矛盾**：測的是「被忽略的 override 仍不得遮蔽 failsafe」。
- **`RC_OVERRIDE_TIME=0`**：參數表「0 will disable RC overrides」；`RC_Channel.cpp` L556 `has_override()` 回 false。這是**停用**，不是逾時；**不擋刷新**。
- **⚠ CEO 規格的內部不一致（需回報）**：CEO 規格是「bit1=1、`RC_OVERRIDE_TIME=0`、關 TX、GCS 持續送 override → 確認 `RC_FS_TIMEOUT` 後進 failsafe」。依原始碼，**這組設定本身（沒有 aux 46）預期不會進 failsafe**，也就是會 FAIL。所以 02 M1-6 寫成：
  - V1（bit 1＝1）、V2（再加 `RC_OVERRIDE_TIME=0`）＝ CEO 原規格，當**診斷組**，預期 FAIL，用來證實風險；
  - V3＝專案設定（V2＋`RC11_OPTION=46` 固定 LOW），**必須**在 `RC_FS_TIMEOUT` 後進 failsafe，沒進＝FAIL；
  - V4（簽章擋第三方）、V7（SERIAL6 關閉）也必須通過；V0 對照；V5、V6 診斷。
  - 〔16:10 併入 `資安專家-02同步稿.md`〕V1、V2、V4、V5、V6 改為 `RC11_OPTION=46` 不動、**EdgeTX CH11 暫時 HIGH**，測完立即恢復並由第二人讀回（V4 採資安稿：CH11 LOW 時 V4 通過可能只是 aux 46 擋下，證明不了簽章）。資安稿 V0「t3−t2 ≈ `FS_LONG_TIMEOUT`」不採用（§8-1 #1：應為 t3−t0，`system.cpp@dbe7921` L381–383）。
- **容差**：t1−t0 ≤ V0 平均＋0.3 s，而且 ≤ `RC_FS_TIMEOUT`＋0.5 s；t3−t0 ≤ `FS_LONG_TIMEOUT`＋0.5 s。依據是短失聯延遲的來源差（0.2 對 0.5 s）與 3 Hz 長失聯檢查（約 0.33 s）；DataFlash 時間戳是毫秒級。
- **其他規則**：每組至少 3 次；log 只存本機、不上傳。
- **源頭阻斷檢查**：`ENABLE_JOY_RC`＝false；MP 搖桿關；簽章＋各遙測通道 `MAVx_OPTIONS` bit 0（「Accept unsigned MAVLink2 messages」，`GCS_MAVLink_Parameters.cpp` L216，預設 0）＝0；飛行時 USB 不接（`GCS_Signing.cpp` L116–120 對 channel 0 一律放行）；未用序列埠 -1（02 §2.4）。
- **落點**：02 **M1-6（L35 起）**、到貨檢查 **02 §2.0（L69–73；絲印 T1/T4 在 L71）**、飛行時 USB 不接 **L80**、序列埠盤點 **§2.4（L122 起）**。

### 8-4 設計題：aux 46 用哪個 ELRS 通道（CEO 已核准）

- **4.7.1 語意**：`RCx_OPTION` 46＝「RC Override Enable」。
  - LOW → `set_gcs_overrides_enabled(false)`（`RC_Channel.cpp` L1376–1377）→ `set_override()` 在 L522 提前返回 → **不設旗標、不刷新**。
  - 開機讀不到開關位置時預設 LOW（L2020–2027）。
  - <1200 µs 判定為 LOW（L2041；`RC_Channel.h` L477）。
- **ELRS Hybrid 通道格式**（https://www.expresslrs.org/software/switch-config/ ）：CH1–4 搖桿 10-bit；CH5 1-bit Arm；CH6–11 3-bit 6 段 RR；CH12 4-bit 16 段 RR；CH13 不傳；CH14 v4「2-pos Arm*」；CH15 LQ；CH16 RSSI。
- **`FLTMODE_CH=12` 的出處**：ELRS 官方 ArduPilot Setup 頁 https://www.expresslrs.org/quick-start/ardupilot-setup/ （副本 `sources/elrs_ardupilot-setup.txt` L17–18：「ELRS 8 position channel is on channel 12 (in hybrid switch mode) … FLTMODE_CH=12」）。本專案 `02` 舊 L66、`03` 舊 L86 與 `軟體工程師.md` L123、L149 都照抄這個說法；草稿 L163、L461 只列參數名、沒有值。⚠ ELRS 官方兩頁不一致：Switch Configs 頁的表與 PWM 對照是 **16 段**。以附 PWM 表的後者為準；`FLTMODE_CH=12` 本身兩頁一致。16 段容得下 Plane 6 段模式區間。
- **建議**：
  - aux 46 放 **CH11**（`RC11_OPTION=46`；EdgeTX 混控來源 MAX、權重 −100，不綁開關；ELRS 輸出 1000 µs → LOW）。
  - 理由：CH6–11 的解析度與更新率完全相同，選哪一個技術上等價（**設計選擇，官方沒有指定**）。不選 CH12，因為 CH12 已是 `FLTMODE_CH`；不選 CH13–16，因為 CH13 不傳、CH14 是 v4 解鎖相關（細節**未能確認**）、CH15／16 是 LQ／RSSI。
  - 完整 ch1–16 表見 **`03` §9（L165 起；表在 §9.2 L181 起；語意 §9.3 L205 起）**。
  - 解鎖：`RC5_OPTION=153`（ArmDisarm 4.2+；154 是 QuadPlane AirMode 版），和 ELRS 要求的 CH5 Arm 共用同一開關。`ARMING_RUDDER`（0／1／2）要不要保留由 MW 決定。
  - RTL：CH6 `RC6_OPTION=4`，另外 FLTMODE 其中一段也放 RTL。

- **解鎖方式核對（`@dbe7921`）**：`RC5_OPTION=153` HIGH 解鎖／LOW 上鎖（`RC_Channel.cpp` L1049–1063），開機時開關在 HIGH 不會直接解鎖（L1024–1043）；154 在 Plane 只對 QuadPlane AirMode 有意義（L224）。`ARMING_RUDDER` 在 Plane 預設 1＝ArmingOnly（`AP_Arming.cpp` L83–84、L141–146），與 CH5 並存不衝突，建議設 0（設計建議）。

### 8-5 Matek F405-WTE（EOL）的替代備援飛控

篩選條件：官方 ArduPilot Plane 目標、firmware.ardupilot.org `Plane/stable/<board>/git-version.txt` 顯示 **ArduPlane V4.7.1**（2026-09-25 查）、機翼型（PDB＋舵機 BEC＋電流計）、目前有公開販售頁。

| 選項 | ArduPilot 目標／韌體 | 販售狀態 | 電源軌 | UART 重點 | 注意 |
|---|---|---|---|---|---|
| **A. Matek H743-WING V3** | `MatekH743`（stable V4.7.1）；Wiki https://ardupilot.org/plane/docs/common-matekh743-wing.html | Matek 官方產品頁在本次猜測的網址都是 404，**官方 EOL 狀態未能確認**；經銷商仍列售（例：https://www.3dxr.co.uk/products/matek-systems-flight-controller-h743-wing-v3 ，£109.99） | Wiki：5V 2A 周邊、9/12V 2A 圖傳、5/6/7.2V 8A 舵機；電流計僅 WING V2/V3 有 | SERIAL1＝UART7、2＝USART1、3＝USART2（GPS）、4＝USART3、5＝UART8、6＝UART4、7＝UART6（RX6 要 `BRD_ALT_CONFIG=1` 才能跑 CRSF） | 經銷頁寫輸入 3–8S（**2S 不行**；專案 3S／4S／6S 可以）；`BATT_AMP_PERVLT` 66.7（經銷頁）；腳位完全不同，**不可套 SpeedyBee 設定** |
| **B. Holybro Kakute H743-Wing** | `KakuteH7-Wing`（stable V4.7.1）；Wiki https://ardupilot.org/plane/docs/common-kakuteh7wing.html | 官方商店 https://holybro.com/products/kakute-h743-wing ：US$82.99「Add to cart」；「w/ Pin Header Soldered」版 Sold Out | 官方頁：5V（5.15V）2A／3A 峰值、9V/12V 2A／3A、Vx 6V（8V 跳線）6A／8A；電流 90A 連續，36 A/V；`BATT_VOLT_MULT` 18.18 | SERIAL1＝UART7（TELEM1）、2＝UART2、3＝UART1（GPS）、4＝USART3、5＝UART5、6＝USART6（RX6 要 `BRD_ALT_CONFIG=1`）、7＝UART8 | 輸入 10–36V（3–8S）；Vx 預設 **6V**（高於 SpeedyBee 的 4.9V，舵機規格要核對） |
| **C. SpeedyBee F405 WING APP（同型第二片）** | `SpeedyBeeF405WING`（stable V4.7.1，和主選相同） | 搜尋引擎索引的官方頁（…/speedybee-f405-wing-app-fixed-wing-flight-controller/）列 US$39.99；本機 curl 抓官網是 404（可能擋機器或地區），**現行庫存未能確認** | 同主選（5.2V 2.4A／9V 1.8A／4.9V 4.5A） | 同主選 | 零學習成本，但**沒有供應鏈多樣性**，同批問題（例：T1/T4 手冊矛盾）也會一起出現 |

- **排除**：Matek H7A3-WING、F405-WING-V2、F405-WTE。mateksys.com 頁面標題都標 **(EOL)**（2026-09-25 查）。
- **建議**：A 或 B 當「異廠備援」，C 當「同型備品」。採購前再確認庫存；兩者都要重做 01／03 的腳位、BEC 與 `SERIALx` 盤點。

### 8-6 本輪其他更動
- **ProductTeam.md「電氣（Double E）」段**已新增：機構工程師重量／電源表的挑錯，包含 OpenHD 兩頁 BEC 說法不一、Pi 供電、SpeedyBee 電源軌、三機電池。
- **01 R2／R4 與圖**：改為「外接 BEC 供 Pi＋OpenHD 網卡」。
