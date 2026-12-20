# Failsafe／RTL 檢查清單（Team B 飛控航電）

- **專案**：開源 VR FPV 3D 列印遙控飛機  
- **韌體**：ArduPilot Plane + ELRS（CRSF）  
- **對齊欄位**：`link_control=ELRS_CRSF`、`link_video=INDEPENDENT_OPENHD`、`fs_elrs_loss_action=RTL`、`fs_video_loss_affects_control=false`  
- **資安 M1 驗收來源**：`/workspace/fpv-handoff/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md` §8  
- **日期**：2026-09-24（Asia/Taipei）  
- **狀態**：台架用初稿；參數數值標「在 Mission Planner 核實」，禁止當出廠定值抄寫  
- **2026-09-25 修訂（Double E 來源核對）**：Plane 參數名已改為官方 Plane 名稱（原 `FS_THR_ENABLE`／`FS_THR_VALUE` 為 **ArduCopter** 參數，Plane 不存在）。逐項來源見 `/workspace/fpv-handoff/xcheck/Double-E.md`。
- **2026-09-25 修訂（CEO 定案 aux 46；併入資安專家同步稿 `xcheck/資安專家-02同步稿.md`）**：採用 aux 46（RC Override Enable，**CH11，`RC11_OPTION=46`**）阻擋 MAVLink override 遮蔽 ELRS 失聯；新增 §1 M1-6（V0–V7，V3、V4 首飛前必過，V7 選做（CEO 2026-09-25 裁定））、§2.0 到貨檢查、§2.2 EdgeTX CH11 固定低值、§2.3 override／簽章參數、§2.4 序列埠盤點、§4 步驟 2b、§5 回報欄位。原始碼依據見 `xcheck/資安專家.md` §12 與 `xcheck/Double-E.md` §8（Plane 4.7.1 `dbe7921`）。

---

## 0. 硬限制（不可改）

| 條件 | 預期行為 |
|------|----------|
| ELRS 失聯（關發射機／拔 TX／RX 無鎖定） | 飛控進入 Failsafe，長失聯動作為 **RTL**（或專案指定之等效安全姿態；預設目標 RTL） |
| 圖傳中斷（拔 OpenHD 網卡／斷空中或地面圖傳） | **舵面與模式仍受 ELRS 控制**；飛控**不得**因圖傳掉線改模式或斷油門 |
| 控制與圖傳 | 不同鏈路；禁止同 WiFi 且無獨立 Failsafe |

---

## 1. 資安 M1 台架驗收（必須通過）

來源：C 隊資安清單 §8；本節為航電側執行版。

- [ ] **M1-1 關發射機 → Failsafe**：台架綁好舵機／螺旋槳拆除或鎖定。關閉 ELRS 發射機（或拔 TX 模組電源）。飛控在預期時間內進入 Failsafe，並依設定走向 **RTL**。依 Plane 官方 Bench Testing 流程：關 TX 後先切到 `FS_SHORT_ACTN` 的模式（預設 CIRCLE），持續 `FS_LONG_TIMEOUT` 秒後切到 `FS_LONG_ACTN`（專案要求 = RTL）；台架需在 Mission Planner DATA 畫面看到這兩段模式切換（來源：https://ardupilot.org/plane/docs/apms-failsafe-function.html#bench-testing-rc-failsafe ）。**不採用**「接收機失聯輸出預設油門 PWM」當主策略（官方：NOT recommended，建議 no pulses）。記錄實際延遲與模式切換畫面。
  - **量測欄位（每次填）**：以 DataFlash log（MSG／MODE 訊息時間戳，毫秒級）為準，MP 訊息視窗為輔。t0＝關 TX；t1＝「Throttle failsafe on」；t2＝短失聯（「RC Short Failsafe: switched to CIRCLE」或「RC Short Failsafe On」）；t3＝長失聯（「RC Long Failsafe On: switched to RTL」）。填 t1−t0、t2−t1、t3−t0、最終模式。
  - **預期（原始碼推論，以實測為準）**：t1−t0 ≈ `RC_FS_TIMEOUT`＋約 0.2 s（`read_radio` 50 Hz，`ArduPlane/Plane.cpp@dbe7921` L68；`throttle_counter` 累計到 10 才設 `rc_failsafe`，`radio.cpp` L238–245 → 約 9–10 × 20 ms）；t2 ≈ t1（`check_short_rc_failsafe` 50 Hz，`Plane.cpp` L69、`system.cpp` L411–420）；**t3−t0 ≈ `FS_LONG_TIMEOUT`**（計時起點是最後一幀有效 RC，`system.cpp` L381–383；3 Hz 檢查，`Plane.cpp` L101，誤差約 0.33 s）。⚠ 官方 Failsafe 頁寫「more than 0.5 seconds」、參數表 `FS_SHORT_ACTN` 寫「triggered instantly」，兩者與原始碼約 0.2 s 都不一致；Double E 舊版曾引 Failsafe 頁寫成 +0.5 s → **兩說並列，以台架實測為準**。
  - **另做一次 AUTO 模式**（拆槳、台架可進 AUTO 時）：AUTO 中 `FS_SHORT_ACTN=0` 不改模式（`events.cpp@dbe7921` L66–92），長失聯時 `FS_LONG_ACTN=1` 必須轉 RTL（L184–218）。⚠ Failsafe 頁寫「The default setting for Long Failsafe action to take is RTL」，但 V4.7.1 參數表預設 0（AUTO 中 Continue）→ **必須明設 `FS_LONG_ACTN=1`**，AUTO 這次就是驗證它。
- [ ] **M1-2 拔圖傳 → ELRS 仍控**：飛行（或台架）中拔除 OpenHD 網卡，或斷開空中／地面圖傳鏈。確認搖桿舵面／油門／飛行模式**仍只跟 ELRS**；OSD／畫面可黑，但控制不斷。**前置條件**：若 MAVLink 遙測經 OpenHD 傳輸，`FS_GCS_ENABL` 必須為 0（Disabled，預設值），否則圖傳斷線＝GCS heartbeat 中斷，會在 `FS_LONG_TIMEOUT` 後觸發 GCS failsafe 改模式，違反 `fs_video_loss_affects_control=false`（來源：https://ardupilot.org/plane/docs/parameters.html#fs-gcs-enabl-gcs-failsafe-enable ）。
- [ ] **M1-3（資安延伸，軟體／GCS）**：若已啟用 MAVLink 2 signing：未持金鑰的第二套 GCS 在**非 USB 序列埠**（OpenHD 遙測埠、SpeedyBee 內建無線模組 `SERIAL6`）上**不能**讀寫參數或下指令，但仍收得到遙測；**USB 連線不受簽章限制**（ArduPilot 官方設計，https://ardupilot.org/plane/docs/common-MAVLink2-signing.html ）。Plane 4.7+ 另需各遙測埠 `MAVx_OPTIONS` bit 0（Accept unsigned MAVLink2）＝0。（細節見資安清單 §8；本清單只勾是否已驗證。）
- [ ] **M1-4（映像／網卡）**：飛行映像無預設密碼 SSH；圖傳網卡型號在 [OpenHD WiFi Adapters](https://openhdfpv.org/hardware/wifi-adapters/) 清單內。
- [ ] **M1-5（敏感資料抽樣）**：備份目錄無 ELRS binding phrase、無 MAVLink signing key、無證件掃描。
- [ ] **M1-6 GCS 持續送 RC override 不得遮蔽 ELRS 失聯（CEO 裁定新增；軟體工程師提出）**
  - **依據**：`xcheck/軟體工程師.md` §8.5（L382）、§9；其草稿 `vr-fpv/B-C-env-and-openhd-draft.md` §3.4；`xcheck/資安專家.md` §12。Double E 已對 `@dbe7921` 獨立逐行核對（`Double-E.md` §8）。**原始碼推論，尚未台架實測。**
  - **機制（@dbe7921）**：每個 `RC_CHANNELS_OVERRIDE`／`MANUAL_CONTROL` 經 `set_override()`（`RC_Channel.cpp` L520–536）都會設 `has_new_overrides`。`RC_Channels::read_input()`（`RC_Channels.cpp` L87–111）因此在 ELRS 斷線後仍回傳 true。bit 1＝1 時，`update()` 改讀 HAL 的**舊接收機值**（`RC_Channel.cpp` L305–307；ChibiOS `RCInput.cpp` L90–101），舊油門 > `THR_FS_VALUE` → `radio.cpp` L132 刷新 `last_valid_rc_ms` → `rc_failsafe_active()`（L348–356）**永不成立**。結果是凍結舵面繼續飛，而不是延後。
  - **參數語意（V4.7.1 參數表＋原始碼）**：
    - `RC_OPTIONS` bit 1＝「Ignore MAVLink Overrides」（`RC_Channels_VarInfo.h` L96），只在 `update()` 決定用不用 override 值，**不擋刷新**。CEO 規格「bit1=1」指的就是這個，和測試目的一致：驗證「被忽略的 override 也不能遮蔽 failsafe」。
    - `RC_OVERRIDE_TIME=0`＝「0 will disable RC overrides」（L84–90；`RC_Channel.cpp` L556 `has_override()` 回 false），是停用，不是立即逾時；**同樣不擋刷新**。
    - `RCx_OPTION=46` LOW 才會在 `set_override()` L522 提前返回（見 `03` §9.3）。
  - **共同前置**：拆槳；Plane 4.7.1；`SERIAL1_PROTOCOL=23`；`THR_FAILSAFE=1`；`RC_FS_TIMEOUT=1`；`FS_SHORT_ACTN=0`；`FS_LONG_ACTN=1`；`FS_GCS_ENABL=0`；`RC_OPTIONS` bit 1＝1、bit 2＝0；MANUAL；ELRS 已連線過；**關 TX 前油門置於高於 `THR_FS_VALUE`**（遮蔽的兩個條件：override 間隔 < `RC_FS_TIMEOUT`，且最後一幀油門 > `THR_FS_VALUE`，`radio.cpp@dbe7921` L119–133；ELRS 油門最低 988 µs 本來就 > 950）；MP 的 system ID 在 `MAV_GCS_SYSID`（～`_HI`）範圍內（否則封包在 `GCS_Common.cpp` L4179 就被丟，測試無效）。
  - **override 來源**：只用 Mission Planner 內建搖桿／RC override 功能，只在台架。V1–V3、V6 經 USB（台架例外；飛行時 USB 不接，見 §2.1）；V4、V5 經台架非 USB 遙測埠。
  - **做法**：override 持續送 ≥5 s 後關 TX（t0），記錄 t1／t2／t3（欄位同 M1-1）。若 30 s 內未進 failsafe，就停送 override 並記錄停送時刻與之後的 t1。每個變體至少 **3 次**。log 只存本機，**不上傳**任何雲端或公開位置。

  | 變體 | 設定（`RC11_OPTION=46` 全程不改；只改 EdgeTX CH11 輸出） | override | 原始碼預期 | 判定 |
  |---|---|---|---|---|
  | V0 對照 | 專案設定（CH11 固定 −100%＝LOW，`RC_OVERRIDE_TIME=0`） | 無 | t1−t0 ≈ `RC_FS_TIMEOUT`＋0.2 s（≈1.2 s） | 取 3 次平均當基準 |
  | V1 | **CH11 暫時 +100%（HIGH）**，`RC_OVERRIDE_TIME=3` | USB 持續送 | **不進 failsafe**，舵面停在關 TX 前位置；停送後約 1.2 s 才進 | 診斷用（風險證據）：若不進＝證實 bit 1 不足 |
  | V2 | **CH11 暫時 HIGH**，`RC_OVERRIDE_TIME=0` | USB 持續送 | 同 V1 | 診斷用：若不進＝證實 0 也擋不住 |
  | **V3（專案設定）** | CH11 固定 −100%（LOW），`RC_OVERRIDE_TIME=0`，`RC_OPTIONS` bit 1＝1 | USB 持續送 | t1−t0 ≈ 1.2 s，依序到 t2、t3（RTL） | **必須通過；未通過不得首飛** |
  | V4 | **CH11 暫時 HIGH**（否則通過可能只是 aux 46 擋下，證明不了簽章）＋簽章啟用、該埠 `MAVx_OPTIONS` bit 0＝0 | 非 USB 埠，**未持金鑰**的第二套 GCS | 正常進 failsafe（同 V0；未簽章封包被丟，`GCS_Signing.cpp` L111–129） | 必須通過（CEO 裁定） |
  | V5 | **CH11 暫時 HIGH**＋簽章啟用 | 非 USB 埠，**持金鑰**的 MP | 不進 failsafe（簽章有效，同 V1 兩個條件） | 診斷用：證明「MP 搖桿關」與 aux 46 是必要控制 |
  | V6（選） | CH11 暫時 HIGH，改用 `MANUAL_CONTROL` | USB | 同 V1 | 診斷用 |
  | V7 | `SERIAL6_PROTOCOL=-1` | 嘗試用內建無線板連 GCS | 連不上、收不到遙測 | 選做（CEO 裁定；建議仍做） |

  - **⚠ 暫時 HIGH 的恢復與複核（V1、V2、V4、V5、V6）**：aux 46 通道（CH11）只在該變體期間於 EdgeTX 暫時改為 +100%（HIGH），**測完立即恢復**為固定 −100%、不綁開關；同一次台架結束前由**第二人**讀回 `RC11_OPTION=46`、`RC_OPTIONS`（bit 1＝1、bit 2＝0）、`RC_OVERRIDE_TIME=0`，並在 MP Radio Calibration 確認 CH11 讀值約 1000、EdgeTX mixer 已恢復。用 EdgeTX 改 HIGH 而不改 `RC11_OPTION`，是為了參數本身全程不動、減少漏改回的機會；注意若沒有任何通道設 aux 46，飛控預設**允許** override（`RC_Channel.h@dbe7921` L793 `_gcs_overrides_enabled = true`）。
  - **恢復後功能複驗（資安專家建議）**：所有暫時 HIGH 的變體做完、CH11 恢復 −100% 並讀回後，**最後再做一次 V3**。原因：MP 看不到 aux 46 目前狀態（`RC_Channel.cpp@dbe7921` L1365–1380 切換時不送任何訊息），只能用功能驗證。這次 V3 未通過＝不得首飛。
  - **專用 EdgeTX 測試模型**：V1、V2、V4、V5、V6 一律在**另建的 EdgeTX 測試模型**上把 CH11 改 HIGH，**飛行模型全程不動**。兩個模型的 ELRS 綁定與 Model Match 設定要一致，否則測到的不是同一條鏈路。EdgeTX 是否自動存檔：未能確認，所以測完仍要在飛行模型上讀回 CH11≈1000。

  - **通過條件（V3、V4 必過；V7 選做，CEO 裁定）**：每次都**必須**在 `RC_FS_TIMEOUT` 後進入 failsafe，最終模式 RTL。**沒進 failsafe＝FAIL**。容差是 t1−t0 ≤ V0 平均＋0.3 s，而且 ≤ `RC_FS_TIMEOUT`＋0.5 s；t3−t0 ≤ `FS_LONG_TIMEOUT`＋0.5 s。
    - 容差依據：短失聯延遲的來源不確定度（原始碼約 0.2 s 對官方頁 0.5 s，相差 0.3 s）；長失聯 3 Hz 檢查約 0.33 s；DataFlash 時間戳是毫秒級，可忽略。
  - **源頭阻斷檢查（每次飛前，另見 §2.1）**：
    - OpenHD `ENABLE_JOY_RC`＝false（QOpenHD → GROUND (TMP)，https://openhdfpv.org/software-setup/joystick-rc ）。
    - Mission Planner 搖桿功能關閉。MP 持有金鑰，它送的封包簽章有效，簽章擋不住。
    - MAVLink2 簽章啟用；每個遙測通道 `MAVx_OPTIONS` bit 0（「Accept unsigned MAVLink2 messages」，`GCS_MAVLink_Parameters.cpp@dbe7921` L216，預設 0）＝0。
    - `RC11_OPTION=46`，CH11 讀值約 1000。

---

## 2. 起飛前（每次）

### 2.0 到貨檢查（一次性）

- [ ] **SpeedyBee ELRS 排針絲印拍照存檔**：確認實板印的是 `T1 R1`，還是手冊接線圖上的 `T4 R1`。手冊 p.1 與 ArduPilot hwdef 都是 UART1（`PA9/PA10`），但同一手冊接線圖有 5 處印 `T4 R1`（本機 txt L589、L1223、L1328、L1452、L1747）。以實板為準；若實板印 T4，暫停接線並回報。
- [ ] 任何出廠預綁的接收機（例：Matek F405-WTE 板載 ELRS 為出廠預設綁定）：**到貨一律重刷唯一 binding phrase**，文件只記「已重刷」，不記內容；刷完用另一台未綁定 TX 驗證**連不上**。
- [ ] 刷 Plane 4.7.1 後確認 `SERIAL6_PROTOCOL`：`defaults.parm` 出廠值是 2，要改 -1（§2.4）。

### 2.1 硬體與供電

- [ ] 螺旋槳已裝／台架則已拆槳或鎖死  
- [ ] 主電池電壓在允許範圍；電連接牢  
- [ ] 空中 Pi＋OpenHD 網卡走**外接 BEC**（≥3A；見 `01` R2），未與舵機 Vx／FC 5V 共軌  
- [ ] **飛行時 USB 不接任何設備**（USB＝SERIAL0，MAVLink 簽章對 channel 0 一律放行，`GCS_Signing.cpp@dbe7921` L116–120）  
- [ ] OpenHD `ENABLE_JOY_RC`＝false；Mission Planner 搖桿關閉；CH11（aux 46）讀值約 1000  
- [ ] 圖傳供電不走舵機軌  
- [ ] GPS M10 定位狀態可接受（室外）  

### 2.2 ELRS／CRSF

- [ ] `elrs_bind`：本機獨立 binding phrase（不進公開 repo）  
- [ ] RX 鎖定、遙控器通道正確（滾轉／俯仰／油門／偏航／模式）  
- [ ] `elrs_rx_failsafe_mode`：接收機端失聯時**不得**輸出一組「看似有效」的預設通道值（否則飛控無法判定失聯）；以飛控 RTL 為準。Plane 官方：建議接收機失聯時「no pulses」，不建議送預設油門值（來源：https://ardupilot.org/plane/docs/apms-failsafe-function.html#throttle-failsafe-setup ）。ELRS 官方 Lua 說明中，RX 端可設的失聯選項只有 **SBUS failsafe**（No Pulses／Last Pos，僅適用 SBUS 輸出）與 PWM 接收機的 Failsafe Pos；**CRSF 輸出沒有列出 RX 端失聯選項**（https://www.expresslrs.org/quick-start/transmitters/lua-howto/ 「SBUS failsafe」「Receiver Options」段）。本專案用 CRSF → 本欄填 `N/A（CRSF，由飛控偵測）`；CRSF 失聯時 RX 實際輸出行為：**未能確認**，以 M1-1 台架實測為準。  
- [ ] `uart_crsf`：SpeedyBee F405 Wing／WING APP = **UART1（SERIAL1）**，板上 ELRS 排針絲印 `T1 R1 4V5 GND`（來源：SpeedyBee F405 WING APP 手冊 2025-11-19 版 p.1「ELRS receiver pin headers」與「TX1 RX1 shares the same signal as the ELRS/TBS receiver pin header」；ArduPilot Wiki `common-speedybeef405wing`：SERIAL1 -> USART1 (Serial RC input)）。⚠ 同一手冊接線圖有 5 處印 `T4 R1`（與 p.1、hwdef 不一致）→ 依 §2.0 到貨拍照確認。  
- [ ] `aux46_channel`＝**CH11**：EdgeTX mixer 來源＝MAX、權重 **−100%**（固定最低值），**不綁任何實體開關或邏輯開關**（避免誤撥打開 override）。CH11 避開 CH5 解鎖、CH6 RTL、CH12 `FLTMODE_CH`、CH13–16（完整表見 `03` §9.2）。開機後在 MP Radio Calibration 確認 CH11 約 1000 µs（<1200＝LOW，`RC_Channel.h@dbe7921` L475–477）。  

### 2.3 ArduPilot Plane 參數（名稱已依官方 Plane 文件核對；數值在 MP 核實）

欄位群組名：`ardupilot_params_to_verify`  
韌體基準：SpeedyBeeF405WING 的 Plane stable = **4.7.1**（https://firmware.ardupilot.org/Plane/stable/SpeedyBeeF405WING/git-version.txt ）；下列名稱已逐一在 Plane stable V4.7.1 參數表確認存在（https://ardupilot.org/plane/docs/parameters-Plane-stable-V4.7.1.html ）。  
> （版本對應：`dbe7921`＝commit `dbe792162d06cab66c3475fd5556bf7a120f119e`「Plane: version to 4.7.1」，即 https://firmware.ardupilot.org/Plane/stable/SpeedyBeeF405WING/git-version.txt 所列版本；2026-09-25 GitHub tag `ArduPlane-stable` 亦指向此 commit。以 `ArduPlane-4.7.1` 為名的 tag 以 API 查詢為 404，名稱未能確認。）  
來源：Plane 參數全表 https://ardupilot.org/plane/docs/parameters.html 、Plane Failsafe 頁 https://ardupilot.org/plane/docs/apms-failsafe-function.html 、ArduPlane 原始碼（**Plane-4.7.1 tag，commit `dbe792162d06cab66c3475fd5556bf7a120f119e`**；本機 `/workspace/fpv-handoff/xcheck/sources/dbe7921/`）。

- [ ] `THR_FAILSAFE`：RC／油門 failsafe 啟用（0=Disabled、1=Enabled、2=EnabledNoFailsafe）；專案需 **1**。原始碼預設 Enabled(1) — 於 MP 核實  
- [ ] `THR_FS_VALUE`：油門低於此 PWM 即判 throttle failsafe（範圍 925–2200，預設 950）；須低於正常最低油門 — 數值於 MP 核實  
- [ ] `RC_FS_TIMEOUT`：收不到有效 RC 幀多少秒判 RC failsafe（0.1–10 s，預設 1 s）— 於 MP 核實  
- [ ] `FS_SHORT_ACTN`：短 failsafe 動作（0=CIRCLE/no change、1=CIRCLE、2=FBWA 零油門、3=Disable、4=FBWB；預設 0）— 於 MP 核實  
- [ ] `FS_SHORT_TIMEOUT`：**僅舊版存在**（Plane stable V4.6.0 參數表有，預設 1.5 s）；Plane stable V4.7.0／V4.7.1 與 latest 參數表已無此參數（ArduPlane ReleaseNotes 4.7：「Short failsafe simplified by removing FS_SHORT_TIMEOUT」）（原始碼標 `k_param_fs_timeout_short_unused`）。以刷入版本 MP 參數表為準  
- [ ] `FS_LONG_TIMEOUT`：長 failsafe 門檻（1–300 s，預設 5 s）。**從最後一幀有效 RC 起算**，不是從短 failsafe 起算（`system.cpp@dbe7921` L381–383）— 於 MP 核實  
- [ ] `FS_LONG_ACTN`：長 failsafe 動作（0=Continue、1=ReturnToLaunch、2=Glide、3=Deploy Parachute、4=Auto、5=AUTOLAND〔V4.7+〕；預設 0）。**專案要求 = 1（RTL）**：0 在 AUTO/GUIDED 中會「繼續任務」而非 RTL。⚠ Failsafe 頁寫長失聯預設是 RTL，和參數表預設 0 矛盾 → 必須明設 — 於 MP 核實  
- [ ] `FS_GCS_ENABL`：GCS heartbeat failsafe（0=Disabled 預設、1/2/3）。**MAVLink 若走 OpenHD 須維持 0**（見 M1-2）  
- [ ] `FLTMODE_CH`＝**12**（ELRS Hybrid CH12；ELRS 官方兩頁不一致：ArduPilot Setup 頁寫「8 position channel is on channel 12」，Switch Configs 頁的表與 PWM 對照寫 **16 段**；以後者為準，實機 MP 核實）；RTL 可由 CH6 `RC6_OPTION=4` 與 FLTMODE 其中一段切到。完整通道表見 **`03` §9** — 於 MP／手台核實  
- [ ] `RC_OPTIONS`：bit 1＝**1**（Ignore MAVLink Overrides）、bit 2＝**0**（不忽略接收機 FS 位元；CRSF 在 4.7.1 不送 FS 旗標，但日後改 SBUS 時是防呆）、bit 13＝1（ELRS 420k）；bit 9（Suppress CRSF mode/rate message for ELRS）建議開（`03` §4）。⚠ bit 1 只決定「不用 override 值」，**擋不住** override 刷新 RC 有效時間（見 M1-6）— 於 MP 核實  
- [ ] `RC_OVERRIDE_TIME`＝**0**（官方：0＝停用 override；**禁止 -1**＝永不逾時）。同樣**擋不住刷新**，只是第二道「不用 override 值」  
- [ ] 解鎖：`RC5_OPTION`＝**153**（CH5＝ELRS AUX1 Arm）；`ARMING_RUDDER`＝**0**（2026-09-25 CEO 裁定，只留 CH5 解鎖；Plane 預設 1＝右舵解鎖，須明設；見 `03` §9.2 第 5 列）。飛前讀回確認為 0  
- [ ] RTL 開關：`RC6_OPTION`＝**4**（CH6；HIGH 進 RTL）。**完整 ch1–16 通道表見 `03` §9.2**  
- [ ] `RC11_OPTION`＝**46**（RC Override Enable；EdgeTX CH11 固定 −100%＝LOW；見 `03` §9.3、M1-6）。LOW 時 override 在寫入時間戳前就被丟棄（`RC_Channel.cpp@dbe7921` L522）；已設 aux 46 的通道在開機讀不到開關位置時預設 LOW（L2020–2027）；**若沒有任何通道設 aux 46，預設允許 override**（`RC_Channel.h` L793）。CEO 2026-09-25 定案  
- [ ] MAVLink2 簽章：以 Mission Planner 簽章對話框經 **USB** 設定；金鑰**不寫入任何檔案、log 或截圖**。每個保留的遙測通道 `MAVx_OPTIONS` bit 0（Accept unsigned MAVLink2）＝**0**（`GCS_MAVLink_Parameters.cpp@dbe7921` L216）— 於 MP 核實  
- [ ] `SERIAL6_PROTOCOL`＝**-1**（預設處置：關閉內建無線板 MAVLink；替代＝無線板切 wireless off）；其他未用序列埠見 §2.4  
- [ ] `RTL_ALTITUDE`：RTL 目標高度（m，相對 Home；-1=維持當前高度）。原始碼預設 `ALT_HOLD_HOME`=100 — 於 MP 核實。（舊名 `ALT_HOLD_RTL`〔公分〕在 V4.4.4 參數表存在，**4.5 起不存在**）  
- [ ] `RTL_RADIUS`：RTL 盤旋半徑（m；0＝用 `WP_LOITER_RAD`；負值逆時針）— 於 MP 核實  
- [ ] `RTL_AUTOLAND`：抵達後是否自動降落（0=Disable 預設；1/2 需任務含 DO_LAND_START）— 於 MP 核實  
- [ ] `RTL_CLIMB_MIN`：RTL 初始最少爬升（0–30 m，預設 0）— 選用  
- [ ] 電池 failsafe（選用，需電源模組）：`BATT_LOW_VOLT`（Plane 預設 0＝停用）、`BATT_LOW_MAH`、`BATT_FS_LOW_ACT`（0 Warn/1 RTL/2 Land/3 Terminate/4 QLand/5 Parachute/6 Loiter to QLand/7 AUTOLAND or RTL）、`BATT_CRT_VOLT`、`BATT_CRT_MAH`、`BATT_FS_CRT_ACT`、`BATT_LOW_TIMER`（預設 10 s）、`BATT_FS_VOLTSRC`（0 Raw/1 Sag Compensated）；LOW 電壓須高於 CRT 否則 pre-arm 錯誤 — 數值於 MP 核實  
- [ ] Home 點已正確（首次解算後確認）  
- [ ] （選用）地理圍欄：若啟用，違規動作與 RTL 不衝突  

> ⚠️ `FS_THR_ENABLE`／`FS_THR_VALUE` 是 **ArduCopter** 參數（https://ardupilot.org/copter/docs/parameters.html#fs-thr-enable-throttle-failsafe-enable ），Plane 參數表**沒有**，禁止在本專案使用。  
> ⚠️ Plane 的 CRSF 失聯偵測靠「有效 RC 幀中斷 > `RC_FS_TIMEOUT`」或「油門 < `THR_FS_VALUE`」；ArduPilot CRSF 解碼器不帶協定 failsafe 旗標（`AP_RCProtocol_CRSF.cpp@dbe7921` L248 `add_input(..., false, ...)`）。`RC_OPTIONS` bit 2 會忽略接收機 FS bit，本專案**不要**開。

### 2.4 序列埠盤點：關閉未用 MAVLink 入口（SpeedyBeeF405WING，Plane 4.7.1）

來源：hwdef `SERIAL_ORDER OTG1 USART1 USART2 USART3 UART4 UART5 USART6`（`hwdef.dat@dbe7921` L28）；板子 `defaults.parm@dbe7921`（`SERIAL1_PROTOCOL 23`、`SERIAL4_PROTOCOL -1`、`SERIAL6_PROTOCOL 2`）；未在 defaults.parm 指定的埠用 `AP_SerialManager.cpp@dbe7921` 預設（SERIAL2＝MAVLink2 L61、SERIAL3＝GPS L74、SERIAL5＝None L100）；ArduPilot 板頁 `common-speedybeef405wing`。

| SERIALn | UART | 板上用途 | 出廠有效預設 | 本專案設定 |
|---|---|---|---|---|
| 0 | USB（OTG1） | USB-C | MAVLink2 | 保留（台架用）；**飛行時不接設備** |
| 1 | USART1 | ELRS 排針 T1/R1 | 23 RCIN | **23**（CRSF） |
| 2 | USART2 | RX2＝SBUS 反相輸入（預設是 timer 輸入），TX2 焊盤 | **MAVLink2**（程式預設） | **-1**（未用） |
| 3 | USART3 | GPS 連接器 | GPS | **5**（GPS） |
| 4 | UART4 | TELEM2/4 連接器（T4/R4） | -1 | 若 OpenHD 遙測接這裡 → **2**（MAVLink2）；否則 -1。⚠ OpenHD 實際接哪個 UART **未定案**（建議 SERIAL4）；若用 SERIAL4，`01` 建議的 ESC 遙測 R4 要改到別處 |
| 5 | UART5 | DJI／數位 VTX 連接器 | None | **-1**（本專案不用 DJI） |
| 6 | USART6 | 內建無線板（WiFi／BT） | **2**（defaults.parm） | **-1** |

- 規則：只有 OpenHD 遙測埠（一個）與 USB 保留 MAVLink；其餘 MAVLink 埠全部 -1。每個保留的遙測埠 `MAVx_OPTIONS` bit 0＝0。

### 2.5 圖傳（不得影響控制）

- [ ] OpenHD 空中／地面可出圖（或台架可接受無圖）  
- [ ] 確認**沒有**任何腳本／設定把「無圖傳」映射成飛控模式切換  
- [ ] VR／頭顯僅顯示；備援實體 ELRS 遙控器在手  

---

## 3. 任務中／異常處置

| 現象 | 動作 |
|------|------|
| ELRS 訊號品質驟降／警報 | 立刻準備接管；若已 Failsafe，讓 RTL 執行，勿反覆切模式干擾 |
| 圖傳中斷、畫面黑 | **繼續用 ELRS 飛或降落**；不要重啟飛控來「救圖」 |
| GCS／MAVLink 斷線 | 不影響 ELRS 主控；勿在飛行中亂連第二個地面站 |
| 低電量告警 | 依 Plane 電池 Failsafe（`BATT_FS_LOW_ACT`／`BATT_FS_CRT_ACT`，若已設）返航／降落；數值在 MP 核實 |

---

## 4. 台架最小驗證順序（建議一次做完）

1. 拆槳、供電、ELRS 綁定、CRSF 通道確認  
2. **M1-1**：關發射機 → 記錄 t0–t3；先進短 failsafe（`FS_SHORT_ACTN`，預設 CIRCLE），關 TX 後約 `FS_LONG_TIMEOUT` 秒進長 failsafe → RTL（`FS_LONG_ACTN=1`）；另做一次 AUTO  
2b. **M1-6**：override 變體 V0–V5（**全部都要做，不可略過 V5**；V6、V7 選做），每個 3 次、各記 t0–t3；V1、V2、V4、V5 的 CH11 暫時 HIGH，測完立即恢復；全部做完由第二人讀回 `RC11_OPTION`／`RC_OPTIONS`／`RC_OVERRIDE_TIME` 與 EdgeTX mixer。**V3 未通過不得首飛**  
3. 恢復 TX，**用 `FLTMODE_CH` 切一次模式**確認手動恢復控制（官方：長 failsafe 動作在 RC 恢復後不會自動退出，需切模式）  
4. **M1-2**：拔圖傳網卡 → 搖桿仍能動舵  
5. （可選）短暫遮 GPS 測行為（勿當正式失聯定義）  
6. 記錄韌體版本、參數檔檔名（脫敏後存檔）、驗收勾選結果  

---

## 5. 回報欄位（給 CEO／軟體對齊）

```
link_control: ELRS_CRSF
link_video: INDEPENDENT_OPENHD
fs_elrs_loss_action: RTL
fs_video_loss_affects_control: false
m1_tx_off_failsafe: pass|fail|pending
m1_video_unplug_elrs_ok: pass|fail|pending
m1_override_cannot_mask_failsafe: pass|fail|pending   # M1-6 彙總：V3、V4 必過；V7 選做（CEO 裁定）
m1_override_v0_baseline_t1_minus_t0_s: <秒數>|pending
m1_override_v1_masked: yes|no|pending
m1_override_v2_masked: yes|no|pending
m1_override_v3_aux46_block: pass|fail|pending   # 首飛前必須 pass
m1_override_v4_unsigned_rejected: pass|fail|pending   # 首飛前必須 pass
m1_override_v5_signed_mp_masked: yes|no|pending
m1_override_v7_serial6_closed: pass|fail|pending|skipped   # 選做
m1_override_restore_readback: done|pending      # 第二人讀回
aux46_channel: CH11
silkscreen_elrs_header: T1|T4|pending               # §2.0 到貨拍照
uart_crsf: SERIAL1/UART1（SpeedyBee 絲印 T1 R1；實機拍照確認後填 confirmed）
ardupilot_params_to_verify: THR_FAILSAFE, THR_FS_VALUE, RC_FS_TIMEOUT, FS_SHORT_ACTN, FS_LONG_TIMEOUT, FS_LONG_ACTN(=1 RTL), FS_GCS_ENABL(=0 若 MAVLink 走 OpenHD), RC_OPTIONS(bit1=1,bit2=0,bit13=1), RC_OVERRIDE_TIME(=0), RC11_OPTION(=46), MAVx_OPTIONS(bit0=0 每個保留的遙測通道), RC5_OPTION(=153), RC6_OPTION(=4), SERIAL2_PROTOCOL(=-1), SERIAL5_PROTOCOL(=-1), SERIAL6_PROTOCOL(=-1), FLTMODE_CH(=12), RTL_ALTITUDE, RTL_RADIUS, RTL_AUTOLAND, BATT_FS_LOW_ACT, BATT_FS_CRT_ACT, BATT_LOW_VOLT, BATT_CRT_VOLT, BATT_LOW_MAH, BATT_CRT_MAH  # FS_SHORT_TIMEOUT 僅 V4.6 以前
```

---

## 6. 明確不做

- 不把查不到的腳位寫成事實  
- 不寫攻擊／劫持步驟  
- E 隊料號未鎖前不實機外場依賴本清單當唯一安全依據；台架通過後才進首飛清單擴充  
