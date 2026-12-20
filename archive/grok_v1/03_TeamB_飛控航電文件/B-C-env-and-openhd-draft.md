# VR FPV — B／C 環境與映像安裝草稿

> **性質**：環境與映像安裝步驟草稿（繁體中文），供 CEO／Double E 轉閱。  
> **範圍**：B＝Windows 地面站（Mission Planner＋ELRS Configurator）；C＝OpenHD Air／Ground 映像、OSD、HDMI、網卡白名單。  
> **日期**：2026-09-24（Asia/Taipei）；2026-09-25 依軟體工程師 xcheck 修訂 Pi 5、Plane 參數名、相機註記；同日第二輪依 Double E／資安專家質詢與 CEO 裁定修訂 CRSF 腳位、控制鏈定案（§3.4）、地面站離網前提、熱點與 ELRS WiFi（修改行號見 `/workspace/fpv-handoff/xcheck/軟體工程師.md` 第二輪）  
> **版本**：**r4，2026-09-25 16:15（UTC+8）**——§3.4：aux 46 定為 **CH11／`RC11_OPTION=46`**（引 Double E `vr-fpv-avionics/03-mission-planner-elrs-setup.md` §9.2，CH11 列在 L197）；暫時改高的變體改為 V1、V2、V4、V5；02 引用改為 207 行版（16:11）新行號；飛前檢查表加「CH11 讀值 LOW」；補 `ENABLE_JOY_RC` 官方出處（https://openhdfpv.org/software-setup/joystick-rc ，頁面最後更新 2025-07-30）；明列「不進 failsafe」的兩個條件。  
> **r4 行號同步 16:17（UTC+8）**——02 改依 209 行版（16:14）、03 依 218 行版（16:14）以 rg 重核：02 引用行號全數更新（M1-6 L36–68、通過條件 L62–63、T1/T4 L76、USB L85、`RC11_OPTION` L118、§2.4 L132–146、2b L171、回報欄位 L182–200）；補「恢復後 V3 複驗」（02 L59）與「專用 EdgeTX 測試模型」（02 L60）；飛前檢查表加 `ARMING_RUDDER=0`（03 L120、L148）。03 §9.2（L183）與 CH11 列（L197）實測**未移動**，維持原引用。
> **r4 CEO 必過裁定同步 16:19（UTC+8）**——依 CEO 16:16 裁定：**V3、V4 首飛前必過，V7 選做**；V0–V5 全部都要做，V6、V7 選做；§3.4 原「只有 V3 必過」與「02 與 CEO 定案有差異」的說法已改寫（02 L10、L53、L56、L62、L171、L188、L195；03 L150）。本草稿沒有引用 Full Res 理由，無需改動（03 L170 已改為「Full Res 8ch 不傳 CH9–13」）。
> **r3，2026-09-25 16:06（UTC+8）**——§3.4 依 CEO 核可（aux 46 固定 LOW）與原始碼雙方核實（ArduPilot 4.7.1 commit dbe7921；對照 `xcheck/資安專家.md` 16:03:41 版 §12-1～§12-5，L566–646；§12-4 V0–V7 在 L617–632、§12-5 定案在 L634–646；02 插入稿 `xcheck/資安專家-02同步稿.md` 16:03:41 版）改寫：override 刷新 RC 有效時間的風險、三道前置關卡、`SERIAL6_PROTOCOL=-1`、飛行時 USB 淨空、V0–V5 納入 M1（V3 首飛前必過；**已由 CEO 16:16 裁定改為 V3、V4 必過、V7 選做**，見上方 r4 同步註記）、V1／V2／V5 暫時解除 aux 46 並由第二人讀回、通過條件、飛前檢查表（人工核對）。r2＝15:57 第二輪；r1＝15:45 第一輪。  
> **硬限制**：只查公開官方文件；不 clone 倉庫；不發明未鎖定硬體腳位；不寫攻擊手法；不放金鑰／密碼明文。

---

## 0. 狀態與假設（硬體待鎖定）

| 項目 | 平台級假設／主選 | 狀態 |
|---|---|---|
| Air SBC | Raspberry Pi **Zero 2 W** | 平台假設（官方 Air 清單含 Zero 2） |
| Ground SBC | Raspberry Pi **4B**（定案建議）；Pi **5 官方未支援**（見 §5 #1） | Pi 4B 在官方 Ground 清單；Pi 5 不在 https://openhdfpv.org/hardware/raspberry/ ，官方 ImageWriter 映像索引的 Raspberry Pi 映像只標「Raspberry-Pi 2,3,4 and Zero2W」（2026-09-25 查） |
| 圖傳 | OpenHD（獨立 WiFi 廣播鏈） | 鎖定架構 |
| 控制 | ExpressLRS（CRSF）→ FC UART | 鎖定架構；**唯一飛控指令路徑** |
| 地面站軟體（調參／任務） | Mission Planner（Windows） | 鎖定平台 |
| 主顯示 | Ground **HDMI** → 螢幕／頭顯（QOpenHD／OSD） | 鎖定；**不是** Quest 直連、**不是** WebRTC 主畫面 |
| 飛控（FC） | **SpeedyBee F405 Wing**（CEO／Double E 主選） | 主選已對齊；**CRSF＝UART1／`SERIAL1`**（ELRS 排針絲印 `T1 R1 4V5 GND`，供電 4V5 非 5V；依 SpeedyBee 官方手冊 https://spcdn.speedybee.cn/cdn/199051892796428288.pdf 「ELRS/CRSF receiver Supported, connected to UART1」與 ArduPilot hwdef `PA9/PA10 USART1`）；手冊部分接線圖印成 `T4 R1`，**收貨後拍實板絲印確認**（2026-09-25 第二輪） |
| ELRS 接收機 | **ELRS RX**（CEO／Double E 主選） | 主選已對齊；具體型號／腳位 **待 E 鎖定**／對板確認 |
| 相機 | （待 E 鎖定） | 不寫死型號；刷 Air 映像時在 ImageWriter／QOpenHD 選官方支援相機。**官方明示不支援任何自動對焦相機，含 Raspberry Pi Camera Module 3（V3）系列**（https://openhdfpv.org/hardware/cameras/ ） |
| 網卡 | 僅 OpenHD 官方白名單晶片／型號 | 見 §4.1 |

**航電補充文件（已落地）**：Double E `/workspace/vr-fpv-avionics/03-mission-planner-elrs-setup.md`（另見同目錄 `01-wiring-power-topology.md`、`02-failsafe-rtl-checklist.md`）。本草稿 B 節只做環境安裝；刷 Plane／CRSF UART／綁定細節以 03 為準；Failsafe／參數欄位名對齊（見 §3.3）。`uart_crsf`＝UART1／`SERIAL1`（2026-09-25 定案，見 §3.3；實板拍照確認絲印）。

**資安引用來源**：`/workspace/fpv-handoff/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md`（日期 **2026-09-24**）。本草稿不重寫整份清單，只引用第 2／3／6／7／8 節必要檢查項（見 §資安）。

---

## 1. 系統邊界（控制 vs 圖傳 vs 顯示）

```
[實體遙控器 / ELRS TX]
        │  ELRS RF（獨立控制鏈）
        ▼
[ELRS RX] --CRSF--> [FC UART] --舵機／油門--> 機體
                         │
                         │ MAVLink（遙測／調參；不得當主控）
                         ▼
              [Mission Planner 等 GCS]（USB／有線優先）

[相機] --> [Air: Pi Zero 2 W + OpenHD + 白名單網卡]
                    │  OpenHD 圖傳（獨立 WiFi 廣播）
                    ▼
           [Ground: Pi 4B + OpenHD + 白名單網卡]
                    │  HDMI（主顯示路徑）
                    ▼
           [螢幕／頭顯 + QOpenHD OSD]
```

### Double E 對齊（控制 vs 圖傳）

| 鏈路 | 規則 |
|---|---|
| **控制** | ELRS（CRSF）→ FC UART；**唯一**飛控指令路徑。失聯：ELRS RX failsafe ＋ ArduPilot Plane failsafe；目標 **ELRS 失聯 → RTL**。 |
| **圖傳** | 獨立 OpenHD（Air Pi／Ground）；與 ELRS **實體與協定分離**。圖傳中斷 **不得** 進飛控 failsafe、**不得** 影響舵機／油門。 |
| **控制不走 WiFi** | 圖傳可用 OpenHD 白名單網卡。**禁止** RC 掛在 OpenHD／家用熱點。 |
| **空中 Pi** | 只做圖傳／OSD；**獨立 BEC**；**禁與舵機共 5V**；**Pi 不是飛控**。 |

### 顯示路徑（強制）

- **主顯示路徑**＝Ground SBC 的 **HDMI**（或官方支援的地面顯示／QOpenHD on Ground）。
- **禁止**把 WebRTC 當主飛畫面。
- **禁止**把 Quest 直連飛機當**唯一**顯示。
- OpenHD 熱點**永久關閉**（資安 O5；v2.3.6 的「armed 時自動關熱點」只保護 arm 之後，且預設密碼已公開）；不使用手機／平板連熱點鏡像。

---

## 2. 禁止事項

下列必須寫進驗收與採購紅線（與架構凍結、資安清單一致）：

1. **不可用 WebRTC 當主飛畫面。**
2. **不可用 Quest 直連飛機當唯一顯示。**
3. **不可圖傳與控制同 WiFi 且無獨立 Failsafe**（控制應走獨立 RC 鏈路如 ELRS；圖傳走 OpenHD）。
4. **不可把普通 USB WiFi 或家用熱點當主圖傳**；網卡必須對照官方清單：https://openhdfpv.org/hardware/wifi-adapters/
5. **不可把 RC／控制掛在 OpenHD 或家用熱點上**當主控。
6. **不可**讓圖傳中斷觸發飛控 failsafe 或切斷舵機／油門。
7. **不可**空中 Pi 與舵機共 5V 供電；Pi 必須獨立 BEC。
8. **不可**把未核實的 UART 腳位寫死進 BOM。CRSF＝UART1（`T1 R1 4V5 GND`）已依官方手冊＋hwdef 定案；其餘腳位仍須對 SpeedyBee F405 Wing **板絲印確認**後才定稿。
9. **不可**在公開頻道／repo 放置 ELRS binding phrase、MAVLink signing key、預設密碼（見資安清單第 5／7 節）。
10. **不可**從非官方來源下載 OpenHD／ELRS／Mission Planner 映像或安裝檔。

---

## 3. B：Windows 地面站環境

> 目標：在 Windows 上就緒 Mission Planner（調參／任務／連飛控）與 ExpressLRS Configurator（刷 TX／RX），並與 Double E 參數／Failsafe 欄位對齊。  
> 航電細節見 Double E 已落地：`/workspace/vr-fpv-avionics/03-mission-planner-elrs-setup.md`（另見 `01` 配線、`02` Failsafe）。

### 3.1 Mission Planner

**官方來源**

| 項目 | URL／說明 |
|---|---|
| 安裝說明 | https://ardupilot.org/planner/docs/mission-planner-installation.html |
| 最新 MSI（建議） | https://firmware.ardupilot.org/Tools/MissionPlanner/MissionPlanner-latest.msi |
| 最新 ZIP（免安裝／可攜） | https://firmware.ardupilot.org/Tools/MissionPlanner/MissionPlanner-latest.zip |
| GitHub Releases | https://github.com/ArduPilot/MissionPlanner/releases |

**Windows 安裝步驟（可照做）**

1. 以瀏覽器開啟官方下載目錄或安裝說明頁，下載 **`MissionPlanner-latest.msi`**（或當日最新穩定版 `.msi`）。
2. 雙擊 `.msi`，依安裝精靈完成。官方說明：安裝程式會一併安裝必要驅動。
3. 若出現 DirectX 相關錯誤：依官方文件至 Windows Download Center 更新 DirectX。
4. 若出現驅動簽章警告：依官方文件選擇「仍要安裝此驅動程式軟體」（Install this driver software anyway）。
5. 預設安裝路徑（官方）：`C:\Program Files (x86)\Mission Planner`。
6. 安裝完成後從捷徑開啟 Mission Planner。
7. 連線前建議：專用地面站帳號／專用機（資安清單 S2）；正式機只裝官方 MP／QGC 建置（M6）。
8. 連飛控：優先 **USB**；飛行中不以第二套 GCS 同時下指令（見 §資安／最小權限）。

**可攜安裝（選用）**：下載 `MissionPlanner-latest.zip`，解壓後執行 `MissionPlanner.exe`（官方 GitHub README 亦指向此路徑）。

**驗收（環境層）**

- [ ] Mission Planner 可啟動、可偵測 COM 埠（接上 FC USB 後）。
- [ ] 版本號記入內部 BOM（資安 S1：只從 ArduPilot 官方取得）。

### 3.2 ELRS Configurator

**官方來源**

| 項目 | URL／說明 |
|---|---|
| 安裝說明 | https://www.expresslrs.org/quick-start/installing-configurator/ |
| Configurator Releases | https://github.com/ExpressLRS/ExpressLRS-Configurator/releases |
| 接收機更新／刷機步驟 | https://www.expresslrs.org/quick-start/receivers/updating/ |
| Windows 安裝檔命名（以 Releases 頁當日最新為準） | `ExpressLRS-Configurator-Setup-<version>.exe`（官方標註支援 Windows 8／10／11） |

**Windows 安裝步驟（可照做）**

1. 開啟 https://github.com/ExpressLRS/ExpressLRS-Configurator/releases ，下載當日最新 **Windows Setup `.exe`**（檔名形如 `ExpressLRS-Configurator-Setup-x.y.z.exe`；**勿自編版本號**，以 Releases 頁為準）。
2. 執行安裝程式完成安裝。官方：最低 Windows 8；建議 64-bit。
3. 啟動 ExpressLRS Configurator。
4. 確認水平分頁為 **`Official Releases`**（官方刷機文件強制要求）。
5. 選擇要刷入的 **Released version**、**Device Category**、**Device target**（必須與實機硬體一致；RX／TX 具體型號 **待 E 鎖定**，選定後再填 target）。
6. 選擇刷機方式（依硬體與官方該頁說明）：
   - `BetaflightPassthrough`（經 FC USB；刷前關閉其他 FC Configurator、必要時 power-cycle）
   - `UART`（獨立 USB-UART 轉接；Boot 按鍵／焊墊依官方步驟）
   - ~~`WiFi`~~：**本專案不用**。ELRS 的 WiFi 更新熱點使用官方公開的預設密碼，屬入口（資安 E6）；韌體更新**只走 USB**（上面兩種）。ESP 接收機的 `AUTO_WIFI_ON_INTERVAL`（開機 N 秒內沒連上 TX 就自動開 WiFi，https://www.expresslrs.org/software/user-defines/ ）評估關閉；飛機只在 TX 已開機時上電
7. 設定 **Regulatory Domain**（強制，依飛行地區）、**Binding Phrase**（選用但強烈建議；TX／RX 必須相同）。**Phrase 不得寫進公開 repo／截圖**（資安 E1／第 5 節）。
8. 點 **Flash**，等待綠色 Success。

**本專案約束（刷機後行為）**

- 控制＝ELRS CRSF → FC；目標 **ELRS 失聯 → RTL**（精確 RX failsafe 模式與 ArduPilot 參數值：下單後在 MP 核實，見 §3.3）。
- Configurator 備份檔含綁定資訊：只放本機加密磁區或離線 USB（資安 E4）。

### 3.3 與參數／Failsafe 文件對齊欄位（預留，標「待 Double E」）

> 下列專案 key 名稱沿用；**ArduPilot 參數名一律以 Plane 官方參數表為準**（2026-09-25 修正：原列 Copter 參數 `FS_THR_ENABLE`／`FS_THR_VALUE`，Plane 無此參數，已改為 `THR_FAILSAFE`／`THR_FS_VALUE`；來源 https://ardupilot.org/plane/docs/parameters.html ）。數值／腳位標「下單後在 MP 核實」或「腳位未核實前不寫死」。  
> 詳細刷機／綁定／CRSF 操作見 Double E：`/workspace/vr-fpv-avionics/03-mission-planner-elrs-setup.md`（已落地）。

| Key | 對齊值／說明 | 狀態 |
|---|---|---|
| `link_control` | `ELRS_CRSF` | 已對齊 |
| `link_video` | `INDEPENDENT_OPENHD` | 已對齊 |
| `fs_elrs_loss_action` | `RTL` | 已對齊（目標：ELRS 失聯 → RTL） |
| `fs_video_loss_affects_control` | `false` | 已對齊（圖傳中斷不得影響控制） |
| `ardupilot_params_to_verify` | Plane：`THR_FAILSAFE`（=1）、`THR_FS_VALUE`（預設 950，須低於正常最低油門）、`RC_FS_TIMEOUT`、`FS_SHORT_ACTN`、`FS_LONG_TIMEOUT`、`FS_LONG_ACTN`（=1 RTL）、`FS_GCS_ENABL`（=0，避免圖傳／遙測斷線觸發 failsafe）、`FLTMODE_CH`、`RTL_ALTITUDE`（公尺，相對 Home；原始碼預設 100；-1＝維持當前高度）、`RTL_AUTOLAND`（0–4，預設 0）、`RC_OPTIONS`（bit 2＝0 不忽略接收機 failsafe 旗標；bit 1＝1 忽略 MAVLink RC override）、`RC_OVERRIDE_TIME`（見 §3.4）；Plane 4.7 起已無 `FS_SHORT_TIMEOUT`；`ALT_HOLD_RTL` 在 Plane 4.7.1 參數頁**不存在**（勿用） | **精確值標「下單後在 MP 核實」**；依據 https://ardupilot.org/plane/docs/apms-failsafe-function.html |
| `elrs_bind` | Binding phrase／綁定程序欄位 | 待 Double E；**密文不進本檔** |
| `elrs_rx_failsafe_mode` | `N/A（CRSF）` | 已對齊：ELRS 的 CRSF 輸出沒有 RX 端失聯模式選項（Lua 只有 SBUS failsafe 與 PWM failsafe）；ArduPilot CRSF 解碼器送出的 failsafe 旗標固定為 false（`AP_RCProtocol_CRSF.cpp` L248，4.7.1 commit dbe7921 與 9f648cc 相同），失聯靠「有效幀中斷超過 `RC_FS_TIMEOUT`」偵測；RX 不得輸出預設值冒充有效訊號。台架 M1-1 實測 |
| `uart_crsf` | `UART1`／`SERIAL1`（`SERIAL1_PROTOCOL=23`，ELRS 另設 `RC_OPTIONS` bit 13） | 已定案：SpeedyBee 手冊「TX1 RX1 shares the same signal as the ELRS/TBS receiver pin header」、排針絲印 `T1 R1 4V5 GND`；hwdef `PA9 USART1_TX`／`PA10 USART1_RX`；ArduPilot 板頁 SERIAL1→USART1 (Serial RC input)。收貨後實板拍照確認 |

**硬體主選（勿擅自改）**：SpeedyBee F405 Wing ＋ ELRS RX＝**CEO／Double E 主選**；CRSF 接 UART1，實板拍照確認絲印。

### 3.4 控制鏈定案（CEO 裁定，2026-09-25）與 `RC_OVERRIDE_TIME` 安全設定建議

**CEO 裁定（依 MW 核准的三鏈分離架構）**
- 主控＝**ELRS 實體遙控器**，飛控走 **CRSF**（`SERIAL1_PROTOCOL=23`）。
- **排除** ELRS MAVLink 模式（c1）：ELRS 接收機在該模式下每 10 ms 把桿量包成 `RC_CHANNELS_OVERRIDE` 送飛控（ExpressLRS `src/src/rx-serial/SerialMavlink.cpp`），會與 `RC_OPTIONS` bit 1＝1、MAVLink 簽章（未簽章封包只放行 `RADIO_STATUS`／`RADIO`，ArduPilot `GCS_Signing.cpp`）互斥。
- **排除**經 OpenHD 的 RC override（OpenHD Joystick RC，`ENABLE_JOY_RC` 保持關閉）：它走圖傳鏈，違反「圖傳中斷不得影響控制」。
- USB 搖桿若要用，**只能**經 USB→PPM／SBUS 轉換器接 EdgeTX **Trainer** 輸入（EdgeTX 手冊 Trainer 頁：Master / Jack、Master / Serial 等）；轉換器列為高風險信任元件（鎖型號、韌體版本與雜湊；實體 Trainer 開關；台架測「停止輸出」與「凍結輸出」）。
- `RC_OPTIONS` bit 1＝1（忽略 MAVLink RC override）；`FS_GCS_ENABL`＝0。

**`RC_OVERRIDE_TIME` 安全設定建議**（來源：Plane 4.7.1 官方參數頁 https://ardupilot.org/plane/docs/parameters-Plane-stable-V4.7.1.html#rc-override-time-rc-override-timeout ；joystick 頁 https://ardupilot.org/plane/docs/common-joystick.html ）

| 項目 | 內容 |
|---|---|
| 官方定義 | 「Timeout after which RC overrides will no longer be used, and RC input will resume, 0 will disable RC overrides, -1 will never timeout, and continue using overrides until they are disabled」；範圍 0–120 s |
| 預設值 | **3 s**（joystick 頁；原始碼 `RC_Channels_VarInfo.h` `_OVERRIDE_TIME` 預設 3.0） |
| **-1** | **禁止**：override 永不逾時，來源斷掉後飛控會一直沿用最後的 override 值 |
| **0** | 停用 RC override（`has_override()` 直接回傳 false） |
| 建議值 | 本專案不使用 override → 設 **0**；若日後 CEO 另行核准任何 override 方案，才改為 >0 且 **≤3 s**，並重新評估整段 |
| 與 bit 1＝1 的關係 | bit 1＝1 時飛控不採用 override 值（`RC_Channel.cpp:305`）；設 0 是「不用 override 值」的第二道開關（`RC_Channel.cpp:556`，逾時為 0 時 `has_override()` 回傳 false）。**加註：`RC_OVERRIDE_TIME=0` 和 bit 1＝1 都擋不住下列「刷新 RC 有效時間」**，兩者只在 `update()` 決定用不用 override 值，不在 `set_override()` |

**殘餘風險：override 封包刷新 RC 有效時間（原始碼雙方核實〔軟體工程師＋資安專家 §12-1〕，待台架實測）**

程式路徑（ArduPilot 4.7.1，commit dbe7921，permalink 前綴 `https://github.com/ArduPilot/ardupilot/blob/dbe792162d06cab66c3475fd5556bf7a120f119e/`）：
1. `RC_CHANNELS_OVERRIDE` → `GCS_Common.cpp:4177` `handle_rc_channels_override()`，只檢查 `sysid_is_gcs()`（:4179），在 :4210、:4220 呼叫 `set_override`。`MANUAL_CONTROL` 走同一條路：`handle_manual_control()`（:7437，另檢查 sysid 與 target）→ Plane `handle_manual_control_axes()`（`ArduPlane/GCS_MAVLink_Plane.cpp:1007–1013`，四軸）→ `manual_override()` → `set_override`（:7434）。
2. `RC_Channel.cpp:520–536` `set_override()`：只檢查 aux 46 狀態（:522 `gcs_overrides_enabled()`）與「本通道是 aux 46 就跳過」（:529）；通過即寫時間戳（:533）並 `new_override_received()`（:535）→ `has_new_overrides = true`（`RC_Channel.h:767–768`）。**不看 bit 1、不看 `RC_OVERRIDE_TIME`。**
3. `RC_Channels.cpp:87–110` `read_input()`：ELRS 已斷但有新 override → 仍對各通道 `update()`；`RC_Channel.cpp:305–308`：bit 1＝1 時改讀 `hal.rcin->read()`（ChibiOS `RCInput.cpp:90–101` 回傳最後一幀的舊值，只在新幀時更新），並回傳 true。
4. `ArduPlane/radio.cpp:131–132`：油門舊值高於 `THR_FS_VALUE` → `failsafe.last_valid_rc_ms = millis()`；`radio.cpp:348–356` 的 RC failsafe 判定因此不成立。

**後果（加重）**：只要 override／MANUAL_CONTROL 串流持續（間隔小於 `RC_FS_TIMEOUT`），且斷線前最後一幀油門高於 `THR_FS_VALUE`，飛機會拿 **ELRS 斷線前最後一幀的桿量持續飛行，可能完全不進 failsafe**（不進 CIRCLE／RTL）；串流停止後約 `RC_FS_TIMEOUT` 才進 failsafe。bit 1＝0 時則是 override 值取代 ELRS，同樣不進 failsafe。

**寫入時間戳之前唯一能擋下的三道**：
1. **MAVLink2 簽章**（解析層，`GCS_Signing.cpp` `accept_unsigned_callback`）：擋第三方未簽章封包；**USB（channel 0）不在範圍內**。**Mission Planner 持有簽章金鑰，它送出的 override／MANUAL_CONTROL 都是有效簽章，簽章擋不住** →「MP 搖桿關閉」是**必要的人為控管**。
2. **`MAV_GCS_SYSID`／`_HI`**（`sysid_is_gcs()`，`GCS.cpp:699–705`）：只防誤設，**system ID 可以偽造**。
3. **aux 46「RC Override Enable」＝LOW**（`RC_Channel.cpp:522` 在寫時間戳之前 return）：LOW 由 `do_aux_function_rc_override_enable()`（:1366–1380）設定；開機時讀不到有效開關位置則預設 LOW（`init_aux()` :2020–2027）。注意：**沒有設定 aux 46 通道時，`_gcs_overrides_enabled` 預設為 true（`RC_Channel.h:793`），閘門是開的**。

**定案對策（CEO 核可，2026-09-25）**
- 源頭不送：`ENABLE_JOY_RC` 關閉（官方：QOpenHD → OpenHD settings → **GROUND (TMP)** 區段設定 `ENABLE_JOY_RC`；啟用時 OpenHD 以 `RC_CHANNELS_OVERRIDE` 經同一條遙測 UART 送飛控，https://openhdfpv.org/software-setup/joystick-rc ，最後更新 2025-07-30）；MP 搖桿關閉（並在 MP 設定中移除搖桿對應）。
- 簽章啟用、每個遙測通道 `MAVx_OPTIONS` bit 0＝0。
- **`SERIAL6_PROTOCOL=-1`**：SpeedyBee F405 Wing 的 SERIAL6＝USART6（PC6/PC7，hwdef 註記「onboard Telemetry」，即內建無線板）；USB 是 **SERIAL0**（hwdef `SERIAL_ORDER OTG1 USART1 USART2 USART3 UART4 UART5 USART6`，`PA11/PA12 OTG_FS`）。
- **飛行時 USB 不接任何設備**（USB 不受簽章保護；台架接筆電是已知例外）。
- **aux 46 固定 LOW（已核可）**：**CH11，`RC11_OPTION=46`**（Double E 確認；`vr-fpv-avionics/03-mission-planner-elrs-setup.md` §9.2 L183 起，CH11 列 L197）。EdgeTX 對 CH11 用 mixer 來源 MAX、權重 **−100%**（固定 LOW），不綁任何開關。ELRS Hybrid 模式 CH11（AUX7）為 3-bit 6 段 round-robin，−100% 對應輸出約 1000 µs（ELRS Switch Configs 頁 https://www.expresslrs.org/software/switch-config/ Hybrid 表），低於 ArduPilot 的 LOW 門檻 1200 µs（`RC_Channel.h` L477 `AUX_SWITCH_PWM_TRIGGER_LOW = 1200`）；與 CH5 解鎖、CH6 RTL、CH12 `FLTMODE_CH` 為不同通道。
- `RC_OPTIONS` bit 1＝1、`RC_OVERRIDE_TIME`＝0 保留，但**不視為防刷新手段**。

**台架（拆槳；測試組照 `xcheck/資安專家.md` §12-4 的 V0–V7，定案見同檔 §12-5；航電執行版＝02 §1 M1-6，L36–68）**
- 共同前置：`THR_FAILSAFE=1`、`RC_FS_TIMEOUT=1`、`FS_SHORT_ACTN` 0/1、`FS_LONG_ACTN=1`、`FS_GCS_ENABL=0`、MANUAL 模式、ELRS 已連線過；每個變體記錄 **t0（關 TX）→ t1（Throttle failsafe on）→ t2（短失聯）→ t3（長失聯）**（DataFlash log 為準、MP 訊息為輔；欄位定義見 02 L29）。**關 TX 前油門置於高於 `THR_FS_VALUE`**（02 L43）。
- **V0–V5 全部都要做**（不可略過 V5）；**V3、V4 首飛前必過（CEO 16:16 裁定），V7 選做**；V6（MANUAL_CONTROL，視 MP 是否支援）、V7（`SERIAL6_PROTOCOL=-1` 連不上無線板）列選做（02 L10、L56、L171）。
  - V0 基準：不送 override。
  - V1：CH11 暫時 HIGH、bit 1＝1、`RC_OVERRIDE_TIME`＝3，MP 經 USB 持續送 override（風險重現）。
  - V2：同 V1（CH11 暫時 HIGH），`RC_OVERRIDE_TIME`＝0（證明 0 擋不住刷新）。
  - **V3（首飛前必過）**：定案設定（CH11 固定 LOW、bit 1＝1、`RC_OVERRIDE_TIME`＝0），MP 經 USB 持續送 override（02 L52）。
  - **V4（首飛前必過，CEO 16:16 裁定）**：**CH11 暫時 HIGH**（否則通過只證明 aux 46，證明不了簽章）＋簽章啟用、該埠 `MAVx_OPTIONS` bit 0＝0，未持金鑰的第二套 GCS 經非 USB 遙測埠送 override（02 L53）。
  - V5：CH11 暫時 HIGH＋簽章啟用，持金鑰的 MP 經非 USB 遙測埠送 override（證明「MP 搖桿關閉」必要）。
- **台架操作註記（依 `xcheck/資安專家.md` §12-5「台架操作註記」列）**：需要暫時改動 aux 46 的變體為 **V1、V2、V4、V5**（資安專家已接受 V4 列入；02 L58 另含選做的 V6）→ 只在該變體期間於 EdgeTX 把 **CH11 暫時改為 +100%（HIGH）**（02 做法：`RC11_OPTION=46` 全程不改，02 L47），**測完立刻恢復**為固定 −100%，並由**第二人讀回** `RC11_OPTION=46`、`RC_OPTIONS`（bit 1＝1、bit 2＝0）、`RC_OVERRIDE_TIME=0`，且在 MP Radio Calibration 確認 CH11 約 1000 µs、EdgeTX mixer 已恢復（02 L58）。V3 一律用定案設定。
- **恢復後 V3 複驗**：所有暫時 HIGH 的變體做完、CH11 恢復 −100% 並讀回後，**最後再跑一次 V3**（MP 看不到 aux 46 目前狀態，用 V3 結果證明閘門已恢復關閉）（02 L59）。
- **專用 EdgeTX 測試模型**：V1、V2、V4、V5（及選做 V6）一律在**另建的 EdgeTX 測試模型**上把 CH11 改 HIGH，**飛行模型全程不動**（02 L60）。
- **通過條件**：實驗組（V3、V4）**必須在 `RC_FS_TIMEOUT` 後進入 failsafe**（依序到 t2、t3＝RTL）；**沒進就判定源頭封鎖失效**，停止首飛準備並回報（02 L62–63；L62 已改為「V3、V4 必過；V7 選做，CEO 裁定」，另加容差：t1−t0 ≤ V0 平均＋0.3 s 且 ≤ `RC_FS_TIMEOUT`＋0.5 s；t3−t0 ≤ `FS_LONG_TIMEOUT`＋0.5 s）。V1、V2、V5 預期不進 failsafe（用來證實風險）；任一變體結果與預期不同都要回報並重新分析原始碼。
- **「不進 failsafe」的兩個條件**（V1／V2／V5 要成立兩者才會重現風險）：① override／MANUAL_CONTROL 串流**持續**，間隔小於 `RC_FS_TIMEOUT`（串流一停，約 `RC_FS_TIMEOUT` 後就會進 failsafe）；② ELRS 斷線前**最後一幀油門高於 `THR_FS_VALUE`**（否則 `rc_throttle_value_ok()` 為 false，仍觸發）。來源：`ArduPlane/radio.cpp` L119–133、L333–356（@dbe7921）。
- **首飛前必過範圍（CEO 16:16 裁定，已與 02／03 同步）**：**V3、V4 首飛前必過，V7 選做**；V0–V5 全部都要做，V6、V7 選做。對應：02 L10（修訂註記）、L53（V4 必過）、L56（V7 選做）、L62（通過條件）、L171（步驟 2b：V0–V5 全做、不可略過 V5）、L188（彙總欄：V3、V4 必過；V7 選做）、L195（V7 欄位可填 skipped）；03 L150（飛前項目）。
- Double E 的 `/workspace/vr-fpv-avionics/02-failsafe-rtl-checklist.md`（209 行版，2026-09-25 16:14（UTC+8）；已併入 `xcheck/資安專家-02同步稿.md`）由 Double E 維護，本草稿不改。對應行號（16:15 以 rg 重新核對）：M1-1 L28（t0–t3 欄位 L29）、M1-3 L33、**M1-6 L36–68**（共同前置 L43、V0–V7 表 L47–56、V3 L52、V4 L53、暫時 HIGH 與第二人複核 L58、恢復後 V3 複驗 L59、專用 EdgeTX 測試模型 L60、通過條件 L62–63、源頭阻斷檢查 L64–68）、到貨絲印 T1/T4 L76、飛行時 USB 淨空 L85、CH11 定義 L96、`dbe7921`＝4.7.1 對應 L102、`RC11_OPTION` L118、序列埠盤點 §2.4 L132–146、台架步驟 2b L171、回報欄位程式碼區塊 L182–200（`m1_override_cannot_mask_failsafe` L188、`aux46_channel` L197、`ardupilot_params_to_verify` L200）。

**飛前檢查表（人工核對）**

原因：Mission Planner 持有簽章金鑰，簽章擋不住它送出的 override；USB 不在簽章範圍內；這幾項只能靠人工確認。

- [ ] Mission Planner 搖桿功能關閉（未啟用 Joystick、無搖桿對應）
- [ ] OpenHD `ENABLE_JOY_RC` 關閉（QOpenHD → GROUND (TMP)；https://openhdfpv.org/software-setup/joystick-rc ）
- [ ] 飛行時飛控 USB 不接任何設備
- [ ] **CH11（aux 46，`RC11_OPTION=46`）讀值 LOW**：MP Radio Calibration 約 1000 µs（<1200）；EdgeTX CH11 mixer 為固定 −100%、未綁開關
- [ ] `SERIAL6_PROTOCOL=-1`（內建無線板關閉）；`SERIAL2_PROTOCOL`、`SERIAL5_PROTOCOL`＝-1（02 §2.4 L132–146）
- [ ] `ARMING_RUDDER=0`（停用方向舵解鎖，只留 CH5 解鎖；讀回確認，並試打右舵＋油門歸零不會解鎖）（03 §5 L120、§7 L148）
---

## 4. C：OpenHD 映像

**官方入口**

| 用途 | URL |
|---|---|
| 安裝／刷機指南 | https://openhdfpv.org/installation-guide/ |
| 首次設定 | https://openhdfpv.org/hardware/first-time-setup/ |
| Raspberry Pi 支援表 | https://openhdfpv.org/hardware/raspberry/ |
| 網卡白名單 | https://openhdfpv.org/hardware/wifi-adapters/ |
| 下載（ImageWriter） | https://openhdfpv.org/downloads/ 與 https://openhdfpv.org/#downloads |
| ImageWriter Releases（備援） | https://github.com/OpenHD/OpenHD-ImageWriter/releases |
| HDMI／顯示（2.0 Legacy，仍描述 HDMI 主路徑） | https://openhdfpv.org/2.0/hardware/displays/ |
| Getting Started（含 HDMI＋QOpenHD） | https://openhdfpv.org/2.0/general/getting-started/ |
| 現行 First Time Setup（QOpenHD／LINK／CAMERA） | https://openhdfpv.org/hardware/first-time-setup/ |

**工具**：官方建議使用 **OpenHD ImageWriter**（基於 Raspberry Pi Imager）。下載：官方 Downloads 頁；Windows／Linux；Mac 支援官方註明已暫停，改用 Linux／Windows 或手動刷機。

**映像檔名**：官方 ImageWriter 會自動下載「latest OpenHD release」。本草稿**不臆造**精確 `.img` 檔名；若需手動刷機，至官方 Downloads／Release 頁取得當日檔名，解壓後選 `.img`（不要直接選 `.zip`）。

### 4.1 網卡白名單（只列官方頁確認的）

**來源（唯一採購依據）**：https://openhdfpv.org/hardware/wifi-adapters/  
（查閱日期：2026-09-24）

> **禁止**：普通家用 USB WiFi、家用熱點當主圖傳。  
> 官方提醒：注意適配器 **version／revision**（同名不同版可能換芯）；2.4 vs 5.8 取捨見該頁；新手不建議多卡 RX diversity。

#### Supported Chipsets（Since Version 2.6.3）— 官方原文區分

- RTL8812AU
- RTL8814AU
- RTL8811AU
- RTL8812BU
- RTL8812EU

#### Recommended WiFi Dongles（官方測試列表，照抄）

| Name | Band | TX Power（官方表） | Chip | Antennas |
|---|---|---|---|---|
| ALFA AWUS036ACH | 5.8 - 2.4* | 500mW | RTL8812AU | 2x RP-SMA |
| BLM8812EU | 5.8 | +800mW | RTL8812EU | 2x u.fl |
| ASUS USB-AC56 | 5.8 - 2.4* | 500mW | RTL8812AU | 1x RP-SMA 1x MS156 |
| "Taobao Card" | 5.8 - 2.4* | 500mW | RTL8812AU | 2x u.fl |
| ALFA AWUS1900 | 5.8 - 2.4* | 500mW | RTL8814AU | 4x RP-SMA |
| Tenda U12 | 5.8 - 2.4* | 60mW | RTL8812AU | 2x MS156 2x internal |
| Cudy AC 1300 | 5.8 | <50mW | RTL8812BU | internal |
| Aigital AC1200 | 5.8 | ? low power | RTL8812BU | internal |
| COMFAST 1300Mbps | 5.8 | ? low power | RTL8812BU | internal |
| D-Link DWA-182 | 5.8 - 2.4* | 70mW | RTL8812BU | 2x internal |
| TP-LINK T3U Plus | 5.8 - 2.4* | 40mW | RTL8812BU | 2x u.fl 1x RP-SMA |
| TP-Link T3U | 5.8 - 2.4* | 80mW | RTL8812BU | 2x MS156 2x internal |

\*官方註：建議此類晶片以 **5.8GHz** 模式使用。官方並註：列表為已測裝置，尚有更多支援裝置，但**採購仍以本頁晶片／型號為準**。

#### Additional WiFi Devices without STBC/LDPC（官方另列）

| Name | Band | TX Power | Chip | Antennas |
|---|---|---|---|---|
| Netgear A6100 | 5.8 - 2.4* | 50mW | RTL8811AU | 1x internal |

#### 官方明確停用說明（照引精神，非白名單）

- 自 OpenHD 2.5 起，因鏈路效率與 40MHz／FPV 頻段設定，**已放棄 Atheros 晶片組支援**（官方 wifi-adapters 頁）。
- **BLM8812EU**：官方警告無 FCC／CE 認證（EU 購買／使用自負責任）。

**本專案採購建議（不新增清單外型號）**：優先清單內高功率、有外接天線之 RTL8812AU 類（官方亦推 ASUS USB-AC56／ALFA AWUS036ACH 等）；到貨核對晶片與版號（資安 O3）。

### 4.2 Air（Pi Zero 2 W）刷機與首次設定

**平台依據**

- Air 便宜方案官方列 **Raspberry Pi Zero 2**（**Zero 1 不支援**）：https://openhdfpv.org/hardware/first-time-setup/
- 官方 Air SBC 表含 Zero 2（註：最常用／成本效益）：https://openhdfpv.org/hardware/raspberry/
- 相機：（待 E 鎖定）；Pi Zero CSI 為 **22 Pin type B** 線（官方 first-time-setup）。
- 供電：官方 wiring 頁原文為「solder power from a BEC or other 5v power supply, to the wifi adapter(s)」「use a quality BEC with at least 3A」「do power the raspberry pi through the GPIO pins」（https://openhdfpv.org/hardware/wiring ；「網卡與 Pi 各一組 BEC」官方未明寫）。Pi 4B 官方建議電源 3.0A、USB 下游總電流上限 1.2A（https://www.raspberrypi.com/documentation/computers/raspberry-pi.html Power supply 表），高功率網卡不要靠 Pi USB 供電；本專案再加硬限制：**禁與舵機共 5V**；Pi 只做圖傳／OSD，**不是飛控**。
- 網卡：僅 §4.1；官方建議 Air 側盡量 **焊接固定** USB 資料線，避免震動鬆脫。

**刷機步驟（OpenHD ImageWriter — 官方 installation-guide）**

1. 準備品質良好 microSD（官方：Pi 最少 8GB；一般建議 ≥16GB；Downloads 頁亦見 32GB+ 表述—以能完成官方流程為準）。
2. 自 https://openhdfpv.org/#downloads 或 https://openhdfpv.org/downloads/ 安裝 **最新 OpenHD ImageWriter**（備援：GitHub OpenHD-ImageWriter Releases）。
3. 開啟 ImageWriter → 下拉選單選 **最新 OpenHD release**（自動下載），或「Custom image」手動選已解壓的 `.img`。
4. 插入讀卡機，於 Choose storage 選對應 SD。
5. 右下角 **Settings**：
   - 選 **Air**
   - 選要用的相機（可之後在設定改；相機型號待 E 鎖定）
   - 可選 **binding phrase**（Air／Ground 必須相同；改 phrase 需重刷兩邊；max 10 characters — 官方）。**此 phrase 與 ELRS binding 不同系統；仍勿公開貼出。**
   - 點 **SAVE**
6. 點 **Write**，等待完成；刷機中勿拔卡。
7. **手動刷機替代**（任意工具寫入映像後）：在開機分割區建立  
   `/boot/OpenHD/air.txt`  
   （檔名大小寫敏感。若要從 air 改 ground，官方建議重刷再放對應檔。）

**首次開機（官方 first-time-setup）**

1. 接妥獨立 BEC、白名單網卡（建議焊接）、相機 CSI。
2. 上電：首次開機可能數分鐘、多次重啟；完成後應自動開始傳輸影像（若設定正確）。
3. 若 Ground 已連上但黑畫面「rebooting camera」：於 QOpenHD → AIR CAM 1 → `CAMERA_TYPE` 選正確 overlay，等待重啟。
4. 遙測無畫面時：查 FC↔Air UART 接線與 `FC_UART_BAUD`（官方）；**本專案主控仍是 ELRS，不靠 OpenHD RC**。

### 4.3 Ground（Pi 4B）刷機、OSD、HDMI

**平台依據**

- 官方 Ground SBC 表（好→差）：**CM4、Pi 4B、Pi 3B+、Pi 3B、CM3+**。  
  來源：https://openhdfpv.org/hardware/raspberry/  
- **Raspberry Pi 5：官方未支援** → Ground **定案建議 Pi 4B**。依據：raspberry 頁 Air／Ground 表皆無 Pi 5；官方 ImageWriter 映像索引（OpenHD-download-index.json）現行 2.6.4 的 Raspberry Pi 映像為 bullseye 版、只標 Pi 2/3/4/Zero2W；Raspberry Pi 官方說 Pi 5 只支援 Bookworm 以後的系統（https://www.raspberrypi.com/products/raspberry-pi-5/ ）。GitHub 只看到 Pi 5 建置 workflow（開發中），沒有已發布的版本。
- **地面站（及空中 Pi）使用前提（2026-09-25 第二輪）**：2.6.4 的 Pi 映像底層是 Raspberry Pi OS **Bullseye armhf 32 位元**（OpenHD-ImageBuilder `images/pi-bullseye`：`raspios-bullseye-armhf-lite`、`BIT="32"`），而 **Debian 11 LTS 已於 2026-08-31 結束**（https://www.debian.org/releases/bullseye/ ）；`2.6.4` tag 在 GitHub 為**未簽署**（verification: unsigned）。因此：**離網使用、不接網際網路或家用／訪客 WiFi**；升級**只整張重刷官方映像並核對雜湊**（核准當下把 `extract_sha256` 釘進 repo／BOM，比對解壓後的 `.img`）；**不在設備上執行 `apt upgrade`**。
- Ground 載板須支援 **HDMI** 與多個 USB（官方註）。

**刷機步驟**

1. 同 §4.2 使用 OpenHD ImageWriter。
2. Settings 選 **Ground** → **SAVE**（Ground 設定較單純，官方）。
3. Binding phrase 若啟用：與 Air **完全相同**。
4. Write 完成後插入 Ground Pi。
5. 手動替代：建立 `/boot/OpenHD/ground.txt`。

**HDMI 與 OSD（主顯示路徑）**

1. 以 HDMI 線連接 Ground Pi 至螢幕／頭顯（官方：幾乎任何 HDMI 螢幕可用；並建議上電前先接好顯示器，因自動偵測多在啟動時發生 — displays 頁）。
2. 上電後應出現 **QOpenHD** 畫面（視訊＋OSD／HUD）。若未自動啟動：官方 first-time-setup（x86 情境）提到可執行桌面上的 OpenHD／QOpenHD；Pi Ground 以映像預設為準。
3. OSD／遙測：需 FC 遙測進 OpenHD 後才有完整飛行資料（官方 next steps／Problem 2）；**OSD 是顯示，不是控制**。
4. 鏈路設定入口（現行 first-time-setup）：QOpenHD 選單 → OPENHD → LINK/QUICK（功率、頻率、STBC／LDPC）；側邊欄可調 LINK／VIDEO／CAMERA／AIR RECORDING。
5. **主顯示＝Ground HDMI**。OpenHD 熱點**永久關閉**，不使用手機／平板 QOpenHD 鏡像（2026-09-25 依資安專家 §10 5.1-4）；台架驗收時用手機掃描確認沒有 OpenHD 熱點 SSID。  
   （舊版 Getting Started 曾描述預設熱點名稱／密碼—**正式飛行映像必須改掉預設密碼並關閉不必要遠端登入**，見資安 O5／本草稿資安節；本檔不抄錄預設密碼當作可沿用憑證。）

**與 Mission Planner 的關係**

- OpenHD 文件（displays／第三方 App）允許 Ground 作為視訊／遙測代理，筆電跑 Mission Planner。  
- 本專案：**飛行主控仍是 ELRS**；MP 用於調參／任務／遙測；MAVLink signing 見資安 M1。

### 4.4 驗收檢查清單（草稿）

**環境／映像**

- [ ] Windows：Mission Planner 可啟動並見 COM 埠  
- [ ] Windows：ELRS Configurator 可啟動，且使用 Official Releases  
- [ ] Air：Zero 2 W，映像角色為 Air（`air.txt` 或 ImageWriter Air）  
- [ ] Ground：Pi 4B（或已確認之平台），映像角色為 Ground  
- [ ] Air／Ground 網卡皆在 https://openhdfpv.org/hardware/wifi-adapters/ 白名單內，晶片／版號已核對  
- [ ] Ground HDMI 有 QOpenHD 視訊＋OSD 路徑  
- [ ] 主顯示不是 WebRTC、不是 Quest 直連唯一顯示  
- [ ] 控制為 ELRS CRSF；圖傳為獨立 OpenHD；二者不同實體鏈路  

**Failsafe／分離（與 Double E／資安第 8 節一致）**

- [ ] `fs_video_loss_affects_control = false`：拔 OpenHD 網卡或斷圖傳 → 舵面／模式仍受 ELRS 控制（前提：Plane `FS_GCS_ENABL=0`）  
- [ ] `fs_elrs_loss_action = RTL`：關 ELRS TX／拔發射機 → 飛控進預期 Failsafe／RTL（台架綁好；Plane：`THR_FAILSAFE=1`、`FS_LONG_ACTN=1`）  
- [ ] 空中 Pi 獨立 BEC、未與舵機共 5V  
- [ ] 未將 RC 掛在 OpenHD／家用熱點；OpenHD `ENABLE_JOY_RC` 關閉；`RC_OPTIONS` bit 1＝1、`RC_OVERRIDE_TIME`＝0（§3.4）  

**資安（摘要；完整勾選見下節）**

- [ ] 映像來自 OpenHD 官方；解壓後 `.img` 的 SHA256 與核准時釘進 repo／BOM 的值一致（OpenHD 目前無簽章）；設備離網、不 `apt upgrade`  
- [ ] 飛行映像無預設密碼 SSH；dev／飛行映像分離  
- [ ] 備份抽樣無 phrase／signing key／證件  

---

## 資安驗收與控管（引用資安清單）

> **來源路徑**：`/workspace/fpv-handoff/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md`  
> **日期**：2026-09-24（Asia/Taipei）  
> **原則**：不重寫整份清單；下列為環境說明必須引用的檢查項與交叉引用。

### 交叉引用（CEO 點名：signing／最小權限／映像 hardening）

**第 3 節 M1（MAVLink signing）** — 原文要點照引：

- 生產／外場前啟用 **MAVLink 2 message signing**（雙方同一 32-byte 金鑰）。
- 金鑰只經 **USB／有線** 佈署（`SETUP_SIGNING`）。
- **禁止**經 WiFi／OpenHD 廣播佈署金鑰。
- 參考：https://mavlink.io/en/guide/message_signing.html

**第 6 節最小權限** — 五點照引：

1. **飛行中**：唯一指令權威 = ELRS → 飛控；OpenHD／GCS 僅遙測與非關鍵顯示；緊急停止策略以飛控 Failsafe 為準。  
2. **調參時**：單一連線（USB 優先）；關閉第二個 GCS；簽署金鑰僅管理員帳號可寫入。  
3. **空中 Pi**：不跑與飛行無關的服務（不要當家用 NAS／VPN 出口）；不開對外 SSH。  
4. **地面 Pi**：HDMI 輸出專職；若需 SSH，僅有線且改密＋金鑰登入。  
5. **開發與量產映像分離**：dev 映像可留除錯；飛行映像關閉。

**第 2 節 O2／O5（映像來源與 hardening）** — 要點照引：

- **O2**：只從 OpenHD 官方發布通道取得映像；核對發布頁的雜湊／簽章（有提供才刷）；禁止「網盤隨便一份 img」。刷機用專用讀卡機，刷完驗證能進官方首次設定流程。
  - 草稿補充（2026-09-25，建議 C 隊採納）：官方索引的 `extract_sha256` 只能防傳輸損壞與 http 下載段被竄改，**不能證明來源真實**（索引無簽章、`2.6.4` tag 未簽署）。做法改為：核准當下把雜湊、檔名、索引取得時間**釘進 repo／BOM**，之後一律比對解壓後的 `.img` 與釘住的值；索引上的值變了要重新核准。
- **O5**：出廠映像關閉不需要的遠端登入，或僅允許本機 USB／乙太網管線；預設密碼立刻改掉並每台不同；正式飛行映像不要留 debug 後門帳號。
- **S1 補充（底層 OS，2026-09-25 建議 C 隊採納）**：記錄映像底層 OS——2.6.4 Pi 映像＝Raspberry Pi OS Bullseye armhf 32 位元（Debian 11），**Debian 11 LTS 已於 2026-08-31 結束**（https://www.debian.org/releases/bullseye/ ）→ Pi 設備離網使用、不接網際網路或家用 WiFi；不在設備上 `apt upgrade`，只整張重刷官方映像並核對釘住的雜湊。

**網卡採購**：仍只認 https://openhdfpv.org/hardware/wifi-adapters/（資安 O3 同指向）。

### 7. 意外外洩常見路徑（檢查用）— 原清單第 7 節照引

- [ ] Git 提交含 `*.params`、binding 備份、簽名金鑰、完整 home 座標  
- [ ] Discord／LINE 貼 OpenHD 設定畫面含金鑰或密碼  
- [ ] 螢幕錄影帶著 OSD 真實 GPS  
- [ ] 報廢 microSD 未抹除就轉售  
- [ ] 地面筆電開著公開 WiFi 熱點當「方便傳檔」卻同時跑 GCS  
- [ ] 測試時用同一組 ELRS phrase 燒錄多架展示機後未改  

### 8. 建議納入 M1 台架的資安驗收 — 摘要（原文以 C 隊清單為準，2026-09-25 15:54 版）

- 前置參數表（C隊清單:126–138）：`THR_FAILSAFE=1`、`THR_FS_VALUE`＜正常最低油門、`RC_FS_TIMEOUT` 記錄、`FS_SHORT_ACTN` 0 或 1（不可 3）、`FS_LONG_TIMEOUT` 記錄、`FS_LONG_ACTN=1`、`FS_GCS_ENABL=0`、`RC_OPTIONS` bit 2＝0／建議 bit 1＝1、`MAVx_OPTIONS` bit 0＝0。
1. 關 ELRS TX → 約 `RC_FS_TIMEOUT` 後短失聯（CIRCLE）→ `FS_LONG_TIMEOUT` 後 RTL；恢復後須撥模式開關；實測三個時間點（C隊清單:140）。
2. 拔 OpenHD 網卡或斷圖傳 → 舵面與模式仍受 ELRS 控制，前提 `FS_GCS_ENABL=0`、`ENABLE_JOY_RC` 關閉（C隊清單:141）。
3. 簽章只作用在非 USB 序列埠；未持金鑰的第二套 GCS 收得到遙測但不能讀改參數或下指令；含 SpeedyBee 內建無線板 `SERIAL6`（C隊清單:142）。
4. 飛行映像不留預設密碼 SSH；OpenHD 熱點關閉；網卡在官方清單（C隊清單:143）。
5. 備份目錄抽樣：無 ELRS phrase、無 OpenHD 綁定用語、無 signing key、無證件掃描（C隊清單:144）。

---

## 5. 待確認／讀不到的項目

| # | 項目 | 說明 |
|---|---|---|
| 1 | **Raspberry Pi 5 作 Ground** | **2026-09-25 結論：官方未支援。** raspberry 頁 Ground 表無 Pi 5；官方 ImageWriter 映像索引沒有 Pi 5 映像（Raspberry Pi 類別只標 2/3/4/Zero2W，bullseye）；Pi 5 需 Bookworm 以後。Ground 採 **Pi 4B**；日後官方發布 Pi 5 映像再評估。從哪一版開始支援：未能確認（目前沒有發布版）。 |
| 2 | **精確 OpenHD `.img` 檔名** | 官方以 ImageWriter 自動抓 latest；本草稿不臆造檔名。手動刷機時至 Downloads／Release 頁抄當日檔名。 |
| 3 | **現行（非 2.0 Legacy）獨立 Displays 頁細節** | HDMI 主路徑有官方 Getting Started／first-time-setup／2.0 displays 佐證；若需最新 goggles 解析度表，以 openhdfpv.org 現行 wiki 再核一次。 |
| 4 | **相機型號** | 待 E 鎖定；僅知 Pi Zero 需 22-pin type B CSI。**Raspberry Pi Camera Module 3（IMX708，自動對焦）官方不支援**，不得列入；可選清單見 https://openhdfpv.org/hardware/cameras/ 。同為 IMX708 的 **Arducam SkyMaster HDR**（`libcamera_imx708`）在官方支援表、列推薦第 1 名，可列為 Camera Module 3 的替代候選；是否定焦官方頁未寫＝未能確認，由 E 核對規格後鎖定。 |
| 5 | **ELRS RX 具體型號／target 名稱** | CEO／Double E 主選「ELRS RX」；Configurator Device target **下單後依實機填**。 |
| 6 | **`uart_crsf` 腳位** | **2026-09-25 已定案**：UART1／`SERIAL1`，排針絲印 `T1 R1 4V5 GND`（官方手冊＋hwdef）；收貨後實板拍照確認。 |
| 7 | **ArduPilot 參數精確數值** | Plane：`THR_FAILSAFE`／`THR_FS_VALUE`／`RC_FS_TIMEOUT`／`FS_SHORT_ACTN`／`FS_LONG_TIMEOUT`／`FS_LONG_ACTN`／`FS_GCS_ENABL`／`FLTMODE_CH` → **下單後在 MP 核實**（原寫 `FS_THR_ENABLE`／`FS_THR_VALUE` 是 Copter 參數，已改）。 |
| 8 | **OpenHD 發布雜湊／簽章檔位置** | 2026-09-25 查：官方 ImageWriter 索引（https://github.com/OpenHD/OpenHD-ImageWriter/releases/download/Json/OpenHD-download-index.json ）每個映像有 `extract_sha256`（解壓後 .img），無壓縮檔雜湊、無簽章；映像下載網址為 http；`2.6.4` tag 未簽署。核准當下把雜湊釘進 repo／BOM（本草稿不編造雜湊）。 |
| 9 | **Mission Planner 與 OpenHD 遙測串接細節** | 屬航電／配線；本檔只定環境邊界，細節待 Double E。 |

---

## 6. 來源

| # | 來源 | URL |
|---|---|---|
| 1 | OpenHD WiFi Adapters（網卡白名單） | https://openhdfpv.org/hardware/wifi-adapters/ |
| 2 | OpenHD Installation Guide | https://openhdfpv.org/installation-guide/ |
| 3 | OpenHD First Time Setup | https://openhdfpv.org/hardware/first-time-setup/ |
| 4 | OpenHD Raspberry Pi 支援 | https://openhdfpv.org/hardware/raspberry/ |
| 5 | OpenHD Downloads | https://openhdfpv.org/downloads/ 、 https://openhdfpv.org/#downloads |
| 6 | OpenHD ImageWriter Releases | https://github.com/OpenHD/OpenHD-ImageWriter/releases |
| 7 | OpenHD Displays（2.0 Legacy） | https://openhdfpv.org/2.0/hardware/displays/ |
| 8 | OpenHD Getting Started（2.0，含 HDMI） | https://openhdfpv.org/2.0/general/getting-started/ |
| 9 | Mission Planner 安裝說明 | https://ardupilot.org/planner/docs/mission-planner-installation.html |
| 10 | Mission Planner 下載目錄 | https://firmware.ardupilot.org/Tools/MissionPlanner/ |
| 11 | Mission Planner Releases | https://github.com/ArduPilot/MissionPlanner/releases |
| 12 | ExpressLRS 安裝 Configurator | https://www.expresslrs.org/quick-start/installing-configurator/ |
| 13 | ExpressLRS Configurator Releases | https://github.com/ExpressLRS/ExpressLRS-Configurator/releases |
| 14 | ExpressLRS 接收機更新步驟 | https://www.expresslrs.org/quick-start/receivers/updating/ |
| 15 | MAVLink Message Signing（資安交叉引用） | https://mavlink.io/en/guide/message_signing.html |
| 16 | C 隊資安注意清單（本機） | `/workspace/fpv-handoff/C隊-資安注意清單-OpenHD-MAVLink-ELRS-2026-09-24.md`（2026-09-24） |

---

*草稿結束。硬體腳位／參數精確值／Pi 5 官方支援以後續鎖定與官方頁更新為準。*
