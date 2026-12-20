# C 隊｜VR FPV 飛機防禦資安注意清單

> **2026-09-25 修訂：**（資安專家交叉核對，依 ArduPilot Plane 官方參數文件與 Failsafe 頁；詳見 `xcheck/資安專家.md`；原檔備份為同目錄 `.bak-2026-09-25`）
> 1. §8 台架驗收原本**沒有寫任何飛控參數名**，現補上 Plane 正確參數：`THR_FAILSAFE`、`THR_FS_VALUE`、`RC_FS_TIMEOUT`、`FS_SHORT_ACTN`、`FS_LONG_TIMEOUT`、`FS_LONG_ACTN`、`FS_GCS_ENABL`、`RC_OPTIONS`（bit 1、bit 2）、`MAVx_OPTIONS`（bit 0，4.7 起）。明確標註 `FS_THR_ENABLE`／`FS_THR_VALUE` 是 **Copter 參數，Plane 沒有**（官方 Plane 參數表查無此名）。
> 2. §8-2 補上：`FS_GCS_ENABL` 必須為 0（或經 CEO 核可並記錄）。MAVLink 走 OpenHD，圖傳斷了心跳就斷；若 GCS failsafe 有啟用，會觸發 `FS_LONG_ACTN`，違反「圖傳中斷不得影響控制」。另補：OpenHD Joystick RC（`ENABLE_JOY_RC`）必須關閉。
> 3. §8-3 更正：ArduPilot 的 MAVLink 簽章**只作用在非 USB 的序列埠，USB 不受簽章限制**；未簽章的 GCS 仍**收得到遙測**，但不能改參數或下指令。另補：SpeedyBee F405 Wing 的 `SERIAL6` 接內建無線 MAVLink 模組，這個埠也要一併驗證。
> 4. §1 E2 更正：ELRS 失聯時**不要**由接收機輸出預設油門或模式值（ArduPilot 官方寫明不建議，較佳做法是「no pulses」）；改由飛控偵測 RC 失聯並執行 `FS_LONG_ACTN=1`（RTL）。
> 5. 版本註記：本專案 SpeedyBeeF405WING 的 Plane stable 為 4.7.1（firmware.ardupilot.org，2026-09-25 查詢）。`FS_SHORT_TIMEOUT` 已在 4.7 移除（4.6 以前仍有）；RTL 高度參數自 4.5 起是 `RTL_ALTITUDE`（單位公尺），舊名 `ALT_HOLD_RTL` 的單位是公分。
> 6. §5 更正：原寫「民航局註冊號碼不能進公開頻道」，與遙控無人機管理規則第 8 條（號碼必須標在機身、肉眼可辨）衝突。改為：註冊號碼必須依法標在機身；限制的是公開發布的照片、影片中露出號碼或 QR，並與姓名、住址、常飛場地一起出現；發布前打碼。發布規則草案見 `xcheck/資安專家.md` §8（待法規部門確認）。
> 7. 〔2026-09-25 下午追加，依 Double E xcheck 查證〕新增兩個入口：**E6** 接收機「出廠預設綁定」與 ELRS WiFi（如 Matek F405-WTE 板載 ESP8285 ELRS 出廠即預載公開的綁定用語，必須重刷自己的綁定用語；值不寫入任何文件）；**M7** SpeedyBee F405 Wing 內建無線板（UART6／`SERIAL6`，預設 MAVLink2，WiFi／藍牙）是另一個 MAVLink 指令入口，飛行時關閉。§8 第 1 項補「實測短失聯延遲」，第 3 項補無線板測試。§8 `RC_OPTIONS` 列另加註 ELRS MAVLink 模式的互斥。詳見 `xcheck/資安專家.md` §4、§10。原檔備份 `.bak-2026-09-25`；本次修改前快照 `.bak-2026-09-25b`。
> 8. 〔2026-09-25 第二輪，CEO 裁定後〕原始碼確認：即使 `RC_OPTIONS` bit 1＝1 或 `RC_OVERRIDE_TIME`＝0，收到的 `RC_CHANNELS_OVERRIDE`／`MANUAL_CONTROL` 仍會刷新飛控的 RC 有效時間，ELRS 失聯時飛機會帶著凍結桿量繼續飛、不進 failsafe（條件：override 間隔 < `RC_FS_TIMEOUT` 且 ELRS 最後收到的油門 > `THR_FS_VALUE`）。§8 新增第 6 項台架與前置要求（MP 搖桿關、飛行時 USB 淨空、`SERIAL6_PROTOCOL=-1`、建議 aux 46 固定 LOW）。詳見 `xcheck/資安專家.md` §12。本次修改前快照 `.bak-2026-09-25c`。
> 9. 〔2026-09-25 CEO 定案〕**採用 aux 46**：一個 ELRS 通道設 `RCx_OPTION=46`（通道待 Double E 確認），EdgeTX 固定輸出最低值、**不綁任何實體開關**。§8 第 6 項 V3 為**首飛前必過**，V0–V5 全部納入 M1 台架。上游 issue 不對外發布，草稿先交 CEO。詳見 `xcheck/資安專家.md` §12-5。本次修改前快照 `.bak-2026-09-25d`。
> 10. 〔2026-09-25 依軟體工程師審閱〕§8 第 6 項：V4 改為 aux 46 暫時打開後驗證簽章（否則無法區分是簽章還是 aux 46 擋下），測完恢復並由第二人讀回；「不進 failsafe」補兩個條件（override 間隔 < `RC_FS_TIMEOUT`、ELRS 最後油門 > `THR_FS_VALUE`）；aux 46「開機預設 LOW」只適用於已設 aux 46 的通道，未設時預設允許 override。本次修改前快照 `.bak-2026-09-25e`。
> 11. 〔2026-09-25 16:15，Double E 合併 02 後複核〕長失聯計時起點更正：依 ArduPlane `system.cpp`@dbe7921 L381–383，`FS_LONG_TIMEOUT` 是從**最後一個有效 RC 幀**（≈ 關 TX 的 t0）起算，不是從短失聯起算；§8 第 1、6 項改寫為 t3−t0 ≈ `FS_LONG_TIMEOUT`（3 Hz 檢查，約 ±0.33 s），並統一 t0–t3 定義。§8 第 6 項另補：暫時 HIGH 恢復後做一次「V3 複驗」，建議用專用 EdgeTX 測試模型。

- **專案**：開源 VR FPV 3D 列印遙控飛機  
- **依據**：2026-09-24 架構凍結（搖桿—ELRS—飛控獨立；相機—空中 Pi OpenHD—地面 Pi—HDMI 頭顯；MAVLink 連飛控）  
- **範圍**：OpenHD／地面站／MAVLink／遙控鏈  
- **性質**：只做防禦注意與可執行控管；**不寫攻擊步驟、不給 exploit**  
- **日期**：2026-09-24（Asia/Taipei）

---

## 0. 架構前提（審核邊界）

| 鏈路 | 用途 | 凍結約束 |
|---|---|---|
| ELRS 2.4G → 機上 RX → CRSF → 飛控 | **唯一主控** | 與圖傳分離；失聯 → 飛控 Failsafe／RTL |
| 相機 → 空中 Pi（OpenHD）→ WiFi broadcast → 地面 Pi → HDMI | 畫面／OSD | 禁止家用熱點當主圖傳；網卡須 OpenHD 支援清單（如 RTL8812AU） |
| MAVLink（經 OpenHD 或 UART 旁路到飛控） | 遙測／參數／任務 | 不得取代 ELRS 當主控；圖傳中斷不得影響控制 |
| USB 搖桿／頭顯 | 人機介面 | VR **只顯示**；備援保留實體 ELRS 遙控器 |

**紅線（與凍結一致）**：WebRTC 當主飛畫面、Quest 直連飛機當唯一顯示、圖傳與控制共用同一 WiFi 且無獨立 Failsafe、普通 USB WiFi／家用熱點當主圖傳。

---

## 1. ExpressLRS（遙控鏈）— 最小權限與敏感資料

| # | 嚴重度 | 注意事項 | 防禦做法 |
|---|---|---|---|
| E1 | 高 | Binding phrase／UID 等同「誰能發舵面指令」。外洩或共用同一組 phrase 會讓多台發射機能對同一接收機有效。 | 每架機／每套測試台使用**獨立** binding phrase；只存在實體遙控器設定與離線備註本，**不要**寫進公開 repo、Discord、截圖、採購單附件。 |
| E2 | 高 | 失聯行為決定安全性，不是「連不連得上」。 | 出廠／首飛前固定：ELRS 失聯 → **由飛控偵測 RC 失聯**（`THR_FAILSAFE=1`）→ 短失聯 `FS_SHORT_ACTN` → 長失聯 `FS_LONG_ACTN=1`（RTL）。**不要**讓接收機在失聯時輸出預設油門或模式值來冒充有效訊號（ArduPilot 官方偏好「no pulses」）；`RC_OPTIONS` bit 2 保持 0。參數值寫進檢查清單並在台架驗證。圖傳掉線**不得**連動改控（`FS_GCS_ENABL=0`，見 §8）。〔2026-09-25 修訂〕 |
| E3 | 中 | 接收機 UART／CRSF 接線錯誤時，可能誤把遙測或調參口當成指令源。 | 飛控只認**指定 UART 上的 CRSF RX**；Mission Planner／QGC 調參走地面站，不透過「隨手插的 USB-TTL」在飛行中改參。 |
| E4 | 中 | Configurator 備份檔含綁定與頻率設定。 | `.json`／備份只放本機加密磁區或離線 USB；分享除錯時先去掉 phrase／UID。 |
| E5 | 低 | 多人同場同頻干擾會造成控制品質下降（防禦視角：可用性）。 | 起飛前確認頻段／功率合規與頻道規劃；消費通路只用合規成品（射頻細節交 F 隊）。 |
| E6 | 高 | **出廠預設綁定**與 ELRS WiFi 入口：部分接收機出廠即預載公開的綁定用語（例：Matek F405-WTE 板載 ESP8285 ELRS，官方產品頁載明出廠預載 ELRS 2.x 與預設綁定用語）；任何知道該公開值的人都能與它配對。ELRS TX／RX 的 WiFi 更新熱點與 TX Backpack WiFi 使用官方公開的預設密碼；ESP 接收機可設定開機後一段時間未連上 TX 就自動開 WiFi（`AUTO_WIFI_ON_INTERVAL`）。 | 到貨一律**重刷**：用本機產生、唯一的綁定用語（不進 repo、不寫入任何文件，只寫「已重刷」）；刷完以另一台未綁定的 TX 驗證**無法**連線。不設定 `HOME_WIFI_SSID`／`HOME_WIFI_PASSWORD`；先開 TX 再給飛機上電；評估關閉或拉長自動開 WiFi；韌體更新只在離場室內進行，完成後確認 WiFi 已關。來源：https://www.mateksys.com/?portfolio=f405-wte ；https://www.expresslrs.org/software/updating/wifi-updating/ ；https://www.expresslrs.org/software/user-defines/ 〔2026-09-25 追加〕 |

---

## 2. OpenHD（空中 Pi／地面 Pi／圖傳）

| # | 嚴重度 | 注意事項 | 防禦做法 |
|---|---|---|---|
| O1 | 高 | 圖傳本質是廣播／近場可攔截的影像鏈；預設**不應假設畫面保密**。 | 當「視線內飛、畫面可被同制式地面站看到」來設計：勿在 OSD／錄影疊加住址、真實姓名、车牌、未公開座標標註；試飛地點敏感時關閉錄影或事後裁切。 |
| O2 | 高 | 空中／地面映像若來自不明來源，等同把 root 殼層掛上飛機與地面站。 | **只**從 OpenHD 官方發布通道取得映像；核對發布頁的雜湊／簽章（有提供才刷）；禁止「網盤隨便一份 img」。刷機用專用讀卡機，刷完驗證能進官方首次設定流程。 |
| O3 | 高 | 網卡韌體／驅動若不對，輕則無圖，重則行為異常或裝到不相容裝置。 | 網卡**必須**對照 [OpenHD WiFi Adapters](https://openhdfpv.org/hardware/wifi-adapters/)（RTL8812AU／8812EU 等）；台灣採購優先 ALFA AWUS036ACH 等清單內型號。收到貨核對 **晶片與版號**（同型號不同 revision 可能換芯）。禁止普通家用 USB WiFi。 |
| O4 | 中 | 空中 Pi 與飛控共電／共 UART 時，Pi 被攻陷或當機會拖垮匯流排（供電與資料）。 | 空中 Pi **獨立 BEC**（凍結已要求，資安再強調）；MAVLink 串列加明確接線表；Pi 當機不得切斷飛控電源。 |
| O5 | 中 | 地面 Pi 常開 SSH／VNC／熱點方便除錯，容易變成「誰連上誰就能看遙測或改設定」。 | 出廠映像：關閉不需要的遠端登入，或僅允許本機 USB／乙太網管線；預設密碼**立刻**改掉並每台不同；正式飛行映像不要留 debug 後門帳號。 |
| O6 | 中 | OpenHD 設定檔（頻段、金鑰若版本有、IP、錄影路徑）會留在 microSD。 | 退役／外借記憶卡先安全抹除；備份設定時不要連同預設金鑰或 Wi‑Fi 密碼貼到公開 issue。若使用版本支援自訂鏈路金鑰／加密選項，**換掉預設值**並只經可信管道佈署（官方文件若標示可自訂金鑰時啟用）。 |
| O7 | 低 | HDMI 頭顯是「顯示終端」，不是信任根。 | 頭顯不存飛控金鑰；不在頭顯／手機側再轉推未審核的雲端直播當主畫面。 |

---

## 3. MAVLink／地面站（Mission Planner 等）

| # | 嚴重度 | 注意事項 | 防禦做法 |
|---|---|---|---|
| M1 | 高 | 未簽章的 MAVLink 預設**任何人能對該鏈發指令**（含參數、任務、部分殼層類指令，視飛控編譯選項）。 | 生產／外場前啟用 **MAVLink 2 message signing**（雙方同一 32-byte 金鑰）；金鑰只經 **USB／有線** 佈署（`SETUP_SIGNING`），**禁止**經 WiFi／OpenHD 廣播佈署金鑰。參考：[MAVLink Message Signing](https://mavlink.io/en/guide/message_signing.html)。 |
| M2 | 高 | 金鑰若寫進參數列表、tlog、DataFlash 公開分享，等於公開認證秘密。 | 金鑰不進公開 log；分享飛行 log 前確認簽章區塊已剝離或依官方建議處理；參數檔不要含簽章密鑰欄。 |
| M3 | 高 | GCS 若把 MAVLink TCP／UDP 綁在 `0.0.0.0` 或接上家用／咖啡廳 WiFi，遙測與指令會暴露在區域網。 | 地面站 MAVLink **只綁本機或 USB**；需要遙測轉發時走獨立、有存取控制的鏈，不接訪客 WiFi。防火牆預設拒絕 14550／5760 等埠對外。 |
| M4 | 中 | Companion（空中 Pi）若開 mavlink-router 到所有介面，等於多一個指令入口。 | 空中 Pi 上 mavlink-router／類似服務：只轉發必要訊息、必要介面；飛行中映像關閉「任意 IP 可連」的除錯轉發。 |
| M5 | 中 | 任務檔、home 點、地理圍欄含位置隱私。 | `.waypoints`／參數備份不當公開 repo 素材；對外 demo 用虛假座標或脫敏。 |
| M6 | 低 | USB 調參當下若同時開著不可信的第三方 GCS 外掛，等於擴大指令面。 | 正式機只裝 Mission Planner／QGC 官方建置；外掛需審查後再裝。 |
| M7 | 高 | **SpeedyBee F405 Wing 內建無線板**：UART6 內部接無線板，ArduPilot 預設 `SERIAL6`＝MAVLink2 遙測（115200）；無線板有 BLE／WiFi／藍牙 SPP／關閉四種模式（按 BOOT 6 秒切換）。它是 OpenHD 之外**另一個無線 MAVLink 指令入口**，而且不經任何我方可控的網路設備。 | 最小權限：**飛行時關閉**。三選一，優先順序：(1) 設 `SERIAL6_PROTOCOL=-1`（None），需要時才在台架用 USB 暫時打開；(2) 無線板切到「wireless off」模式並在飛前檢查 RGB 燈熄滅；(3) 若一定要用，必須啟用 MAVLink2 簽章且該通道 `MAVx_OPTIONS` bit 0＝0，並列入 §8 第 3 項測試。不得當 GCS 心跳來源（`FS_GCS_ENABL=0`）。來源：https://ardupilot.org/plane/docs/common-speedybeef405wing.html （SERIAL6→UART6 tied to internal wireless module）；SpeedyBee F405 WING APP 手冊（`xcheck/sources/SpeedyBee_F405_WING_APP_Manual_EN_20251119.txt:405–417,434–441`）；Plane V4.7.1 參數表 SERIAL6_PROTOCOL（-1 None） 〔2026-09-25 追加〕 |

**能力界線（務實）**：簽章提供**真實性／完整性**，**不是**機密性；能聽得到無線電的人仍可能看到遙測明文。防禦目標是「不被任意裝置下指令」，不是「無線電隱身」。

---

## 4. 地面站電腦／映像與供應鏈

| # | 嚴重度 | 注意事項 | 防禦做法 |
|---|---|---|---|
| S1 | 高 | 飛控韌體、ELRS、OpenHD、網卡驅動來自錯誤建置，會植入後門或變磚。 | 只從 ArduPilot／ExpressLRS／OpenHD **官方 release** 下載；保留版本號與 SHA256 於內部 BOM；升級走變更紀錄，不「最新隨便刷」。 |
| S2 | 中 | Windows 地面筆電若兼作日常瀏覽，憑證與參數檔易被勒索軟體一併加密或外傳。 | 建議專用地面站帳號／專用機；參數與 binding 備份離線一份；關閉自動雲端同步含 `Documents/Mission Planner` 若會上傳。 |
| S3 | 中 | microSD／飛控板實體遭換。 | 機庫上鎖；重要金鑰假設「有實體就可能被讀」—SD 上的 signing key 檔需實體保護（PX4／ArduPilot 生態常見風險說明：實體取卡可改金鑰檔）。 |
| S4 | 低 | 採購仿冒網卡。 | 對照 FCC／拆機照片核對放大器與晶片；仿冒卡可能驅動異常，亦可能來路不明韌體。 |

---

## 5. 敏感資料清冊（什麼不能進公開頻道）

| 資料 | 可否進公開 repo／群組截圖 | 存放建議 |
|---|---|---|
| ELRS binding phrase／UID | 否 | 離線備註、實體遙控器 |
| MAVLink signing key | 否 | 僅 GCS／飛控安全佈署；USB 初次寫入 |
| OpenHD 自訂鏈路金鑰（若啟用） | 否 | 與映像一併離線保管 |
| Home／常飛場精確座標、住址 | 否（對外） | 內部地圖即可 |
| 民航局註冊號碼（機身標示） | **必須依法標在機身**（遙控無人機管理規則第 8 條：固定結構外部、肉眼可辨）；飛行時**不得**遮蓋或移除。限制的是**公開發布的照片、影片**：不得露出號碼或 QR，也不得讓號碼與姓名、住址、常飛場地一起出現；發布前須打碼（用不透明色塊，不要只做模糊），檔名、說明文字、EXIF 也不得含號碼。送主管機關的資料與內部文件不打碼；未打碼的原檔只限內部保存，主管機關要求時提供。〔2026-09-25 修訂〕 | 規則見 `xcheck/資安專家.md` §8 |
| 個人證件（身分證、操作證等） | 否 | 交 F 隊／MW；本清單不存影本 |
| 飛行 tlog／影片含人臉車牌 | 脫敏後才可外傳 | 剪輯流程 |

---

## 6. 最小權限（角色與介面）

1. **飛行中**：唯一指令權威 = ELRS → 飛控；OpenHD／GCS 僅遙測與非關鍵顯示；緊急停止策略以飛控 Failsafe 為準。  
2. **調參時**：單一連線（USB 優先）；關閉第二個 GCS；簽署金鑰僅管理員帳號可寫入。  
3. **空中 Pi**：不跑與飛行無關的服務（不要當家用 NAS／VPN 出口）；不開對外 SSH。  
4. **地面 Pi**：HDMI 輸出專職；若需 SSH，僅有線且改密＋金鑰登入。  
5. **開發與量產映像分離**：dev 映像可留除錯；飛行映像關閉。

---

## 7. 意外外洩常見路徑（檢查用）

- [ ] Git 提交含 `*.params`、binding 備份、簽名金鑰、完整 home 座標  
- [ ] Discord／LINE 貼 OpenHD 設定畫面含金鑰或密碼  
- [ ] 螢幕錄影帶著 OSD 真實 GPS  
- [ ] 報廢 microSD 未抹除就轉售  
- [ ] 地面筆電開著公開 WiFi 熱點當「方便傳檔」卻同時跑 GCS  
- [ ] 測試時用同一組 ELRS phrase 燒錄多架展示機後未改  

---

## 8. 建議納入 M1 台架的資安驗收（防禦）

> 〔2026-09-25 修訂〕以下參數名依 ArduPilot **Plane** 官方文件（https://ardupilot.org/plane/docs/parameters.html 、 https://ardupilot.org/plane/docs/apms-failsafe-function.html ）。**`FS_THR_ENABLE`／`FS_THR_VALUE` 是 Copter 參數，Plane 沒有，不得使用。** 數值於 Mission Planner 核實後記錄，這裡不當出廠定值。

**前置參數（台架前在 MP 確認並記錄）**

| 參數 | 要求 | 說明 |
|---|---|---|
| `THR_FAILSAFE` | **1**（Enabled） | 0＝關閉；2＝EnabledNoFailsafe（偵測到但不動作，本專案**不可**用） |
| `THR_FS_VALUE` | 低於正常最低油門 PWM（預設 950） | 只是油門門檻；ELRS 失聯主要靠「沒有有效 RC 資料」偵測 |
| `RC_FS_TIMEOUT` | 記錄實際值（預設 1 s） | 超過這段時間沒有有效 RC 資料即進入 RC failsafe |
| `FS_SHORT_ACTN` | 0 或 1（CIRCLE），**不要設 3**（Disable） | 進入短失聯時的動作 |
| `FS_LONG_TIMEOUT` | 記錄實際值（預設 5 s） | 失聯持續這麼久就進入長失聯 |
| `FS_LONG_ACTN` | **1**（ReturnToLaunch） | 設 0 時，若當下在 AUTO 會繼續 AUTO，不一定 RTL |
| `FS_GCS_ENABL` | **0** | MAVLink 走 OpenHD，圖傳斷線＝心跳斷；若啟用會觸發 GCS failsafe |
| `RC_OPTIONS` | bit 2＝0；建議 bit 1＝1（忽略 MAVLink RC override） | bit 2 設為 1 會忽略接收機的 failsafe 旗標；bit 1 防止 MAVLink 取代 ELRS。**注意**：bit 1＝1 只適用現行 CRSF 架構（`SERIAL1_PROTOCOL=23`）。若改採 ELRS MAVLink 模式，接收機送給飛控的遙控資料本身就是 `RC_CHANNELS_OVERRIDE`，bit 1 必須＝0，且該埠的簽章會擋掉接收機未簽章的 override，本表需整段重評（見 `xcheck/資安專家.md` §9-5、§10）〔2026-09-25 下午追加〕 |
| `MAVx_OPTIONS`（4.7+） | 每個遙測埠 bit 0＝0 | bit 0＝「接受未簽章 MAVLink2」，設 1 等於讓簽章失效 |

1. **ELRS 關機／拔發射機 → Failsafe**（拆槳、台架綁好，飛控處於 MANUAL／FBWA）：MP 資料頁應看到約 `RC_FS_TIMEOUT`（加上 0.5 s）後切到 `FS_SHORT_ACTN` 指定的模式（CIRCLE），GCS 訊息出現 "Failsafe Short event on: type=1/reason=3"；自關 TX（最後一個有效 RC 幀）起算約 `FS_LONG_TIMEOUT` 秒後切到 **RTL**（`FS_LONG_ACTN=1`；是 t3−t0，不是從短失聯再等 `FS_LONG_TIMEOUT`，`ArduPlane/system.cpp`@dbe7921 L381–383）。開回發射機後，**長失聯的模式不會自動恢復**，需撥 `FLTMODE_CH` 的模式開關才會回到手動模式；請驗證這一步。記錄延遲秒數與截圖。   **〔追加〕實測延遲**：官方參數表寫短失聯「triggered instantly」，Failsafe 頁寫「more than 0.5 seconds」，兩者不一致；原始碼推論約 `RC_FS_TIMEOUT`＋0.2 s。用 MP 訊息時間戳或 DataFlash log 記錄「關 TX → Throttle failsafe on → 短失聯 → 長失聯」三個時間點，填入回報。
2. **拔 OpenHD 網卡或斷圖傳 → 舵面與模式仍受 ELRS 控制**：前提是 `FS_GCS_ENABL=0`，且 OpenHD 的 `ENABLE_JOY_RC` 為 false。觀察至少 `FS_LONG_TIMEOUT`＋10 s，飛行模式**不得**變化，GCS 也不得出現 GCS failsafe（type=3）。  
3. **MAVLink 簽章（若已啟用）**：簽章**只作用在非 USB 的序列埠**，USB 連線不受限制（官方設計，所以 USB 埠與飛控本體的實體保護是信任前提）。驗證方式：在 OpenHD 遙測鏈（以及 SpeedyBee 內建無線模組 `SERIAL6`，若未停用）上，未持金鑰的第二套 GCS **收得到遙測，但讀不到參數、也改不了參數或下不了指令**；持金鑰的 GCS 可以正常操作。同時確認各遙測埠的 `MAVx_OPTIONS` bit 0＝0。   **〔追加〕SpeedyBee 無線板（M7）**：若 `SERIAL6_PROTOCOL=-1` 或無線板已關，用手機或電腦確認掃不到該無線板的 WiFi／藍牙；若保留使用，按本項做未簽章 GCS 測試。
4. 飛行映像不得保留預設密碼的 SSH（OpenHD 官方文件公開載明預設帳密，**不在此轉錄**，須改掉或停用 SSH）；OpenHD 熱點保持關閉；網卡型號在官方清單內。  
5. 備份目錄抽樣：無 ELRS phrase、無 OpenHD 綁定用語、無 signing key、無證件掃描。
6. **〔2026-09-25 第二輪追加〕override 不得遮蔽 ELRS 失聯**（拆槳、MANUAL；原始碼依據見 `xcheck/資安專家.md` §12-1）。
   - **前置（飛行設定）**：OpenHD `ENABLE_JOY_RC`＝false；Mission Planner 搖桿功能關閉（MP 持有簽章金鑰，它送的 override 簽章有效，簽章擋不住）；MAVLink2 簽章啟用、每個遙測通道 `MAVx_OPTIONS` bit 0＝0；`RC_OPTIONS` bit 1＝1；`RC_OVERRIDE_TIME`＝0（合法，停用 override 值，但**擋不住**刷新）；`SERIAL6_PROTOCOL=-1`；飛行時 USB 不接任何設備（USB 不受簽章限制）。
   - **aux 46（CEO 2026-09-25 定案採用）**：一個 ELRS 通道設 `RCx_OPTION=46`（RC Override Enable；**通道編號待 Double E 確認**）。EdgeTX 對該通道用 mixer **固定輸出最低值（−100%）**，**不綁任何實體開關**（避免誤撥）。作用：飛控在寫入時間戳前就丟棄 override，不會遮蔽 ELRS 失聯（`RC_Channel.cpp:522`；sysid 在上游 handler 檢查，不在此處）。開機時已設 aux 46 的通道若讀不到開關位置預設 LOW；**若沒有任何通道設 aux 46，飛控預設允許 override**（`RC_Channel.h:793`）。
   - **台架（V0–V5 全部納入 M1；V3 首飛前必過）**：記錄 t0 關 TX（≈ 最後一個有效 RC 幀）→ t1「Throttle failsafe on」（≈ t0＋`RC_FS_TIMEOUT`＋0.2 s）→ t2 短失聯（≈ t1）→ t3 長失聯／RTL（≈ **t0**＋`FS_LONG_TIMEOUT`，±0.33 s）。(V0) 不送 override：t1−t0 約 `RC_FS_TIMEOUT`＋0.2 s。(V1／V2) **暫時把 aux 46 通道改為最高值**，以 MP 經 USB 持續送 override，`RC_OVERRIDE_TIME` 分別為 3 與 0：關 TX 前油門置於高於 `THR_FS_VALUE`、override 間隔 < `RC_FS_TIMEOUT`，依原始碼預期**不會進 failsafe**、舵面停在關 TX 前的位置 → 記錄結果作為風險證據，測完恢復固定最低。(**V3，首飛前必過**) 定案設定（aux 46 固定最低、`RC_OVERRIDE_TIME`＝0），MP 經 USB 持續送 override：應在約 `RC_FS_TIMEOUT`＋0.2 s 進 failsafe，並依序到 t3。(V4) 簽章啟用、該埠 `MAVx_OPTIONS` bit 0＝0，**暫時把 aux 46 通道改為最高值**（否則通過可能只是 aux 46 擋下，無法證明簽章有效），經非 USB 遙測埠由未持金鑰的 GCS 送：應正常進 failsafe；測完恢復。(V5) 暫時把 aux 46 改為最高值，經非 USB 遙測埠由持金鑰的 MP 送：不進 failsafe（證明「MP 搖桿關」必要），測完恢復。所有暫時改動（V1、V2、V4、V5）完成後，由**第二人**讀回參數與 EdgeTX mixer，確認已恢復定案值；並在 MP 確認 CH11 輸入約 1000 µs，最後以定案設定重做一次 V3（USB 持續送 override＋關 TX，應在容差內進 failsafe）作為功能複驗，因為 aux 46 關卡狀態在 MP 看不到。建議 V1、V2、V4、V5 在**專用 EdgeTX 測試模型**上改 HIGH，飛行模型不動（兩個模型的 ELRS 綁定／Model Match 須一致）。

---

## 9. 明確不做（本隊範圍）

- 不寫干擾、偽冒遙控、劫持圖傳、破解金鑰的步驟或 PoC  
- 不要求繞過民航／NCC；射頻合規交 F 隊  
- 不在 E 隊鎖料前要求實機滲透；本文件供選型與映像／參數設計使用  

---

## 10. 回報摘要（給 CEO）

架構凍結下的主要防禦重心是：**控制鏈與圖傳鏈分離且 Failsafe 獨立**、**ELRS／MAVLink／映像金鑰不當秘密外流**、**OpenHD 與網卡只走官方來源與支援清單**、**GCS 埠與帳號最小暴露**、**位置與註冊個資脫敏**。建議 B／軟體隊在環境說明裡直接引用本清單第 7–8 節當檢查項；E 隊採購網卡時以官方 adapters 頁為準。
