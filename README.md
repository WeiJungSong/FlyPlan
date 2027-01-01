# FlyPlan

X-40 Nightmare 遙控固定翼（v1 以 1,000 mm 級起案，v5.32 翼展 1,360 mm）的設計、模擬、列印、採購與法規資料，依版本演進整理成 Git 歷史。
資料來源：Google Drive《飛行計劃》。本倉庫為私人倉庫。

## 最新版本一覽：X-40 v5.32 與 v5.32-HDZero

![X-40 v5.32 上面與下面，標出和 v5.31 不同的地方](docs/images/x40_v5_32_changes.png)

*v5.32 的 3D 模型算圖，不是照片：機體還沒有列印。橘色是這一版減到 0.38 mm 的零件，藍色是貼片，綠色是留下來的四片艙蓋。取自《X40 v5.32 減重版設計與驗證報告》圖 1。*

兩條版本線並存，同版本號是同一架機體，只有圖傳相關的零件、參數與採購項目不同：

| 版本 | 圖傳 | 設計檔 | 改版說明與印機身前的測試 |
|---|---|---|---|
| v5.32 | DJI O4 Pro | `design/`、`models/print_3mf/`、`models/small_parts_stl.zip` | `docs/versions/v5.32/X40 v5.32 減重版設計與驗證報告.md` |
| v5.32-HDZero | HDZero Race V3 | `design/hdzero/`、`models/hdzero/print_3mf/`、`models/hdzero/small_parts_stl.zip` | `docs/versions/v5.32-HDZero/X40 v5.32-HDZero 減重版設計與驗證報告.md` |

- 和[產品標準](docs/standards/X40_產品標準.md) v1.7 不一致、還沒有決定的有四項：1,850 g 管制線、HDZero 版的重心、落下測試的「輪腳不變形」、馬達座溫度測試用的 83% 油門，列在標準文末。
- 設計重量 1,916.6 g（DJI）與 1,899.5 g（HDZero），比 v5.31 各少 80.9 g；比產品標準的 1,850 g 管制線多 66.6 g 與 49.5 g，離 2,000 g 還有 83.4 g 與 100.5 g。到 2,000 g 就要有普通操作證，也不再列入免檢驗的機型。每印一件就秤重。
- 採用[減重評估報告](<docs/versions/v5.31/X40 機身減重可能性評估報告.md>)的方案二，方案三、四沒有採用。
- **v5.31 已被取代，v5.30 強度不夠，兩版都不要印來飛。** v5.32 報告把機翼表面吸力算進去之後，v5.31 在 42.5 m/s 拉滿桿時外翼會裂開（外皮用到 147%）；v5.31 報告寫的「過關」沒有算這個力。
- 強度（計算）：平常的飛行與落地，外皮最多用到 56%；極限情況最多 88%，肋會有不再擴大的小裂縫。42.5 m/s 同時拉滿桿與打滿滾轉會裂開。**MANUAL 超過 30 m/s 不要拉滿桿，也不要同時打滿滾轉。**
- **主輪鋼線改成 4.0 mm，重落地時會先彎**：單輪 118 N 開始永久彎曲，162 N 彎約 1.5 mm，200 N 折倒。每次落地後從正前方看，左右輪高低差超過 5 mm 就換，不要扳回來再用。舊文件裡的 168 N 界線不適用 v5.32。
- 用 v5.32 自己的質量表執行 `x40_v5_32_mass_cg.py`，兩版都印出 `RESULT OK`；`x40_v5_32_param_check.py` 兩版都是 88 項通過、0 項失敗，另外提醒升降副翼端點要在實機上量過才能飛。
- 電池中心兩版都固定在 y = 322 mm，不可以再往後，否則 battery_bar 壓不到電池。沒有裝 battery_bar 不可以起飛。
- 重心程式與 HDZero 版的組裝說明都寫模擬過 −13 到 +3 mm；HDZero 版參數檔記載的自動降落只飛過 −12 到 −1 mm（DJI 版是 −8 到 +3 mm）。HDZero 版的設計重心 −6.6 mm 在這個範圍內。
- 全部為設計、計算、切片與模擬，還沒有列印、焊接或通電，實飛未核實。先印 `0_先試印`，拉薄壁與「列印與組裝說明」的試印都合格才印機身；機翼黏好、裝電子設備之前先壓機翼，主輪鋼線先試彎（v5.32 報告第十節）。裝槳之前做完 v5.29.1 報告附錄四的 14 項上電檢查；首飛前照做 v5.27 報告第十節的地面測試，加上 v5.28 報告第八節多出的檢查。首飛限風速 3 m/s 以下，前幾次降落不用煞車。
- 列印摘要（盤數、件數、溫度）看 [v5.32 列印資訊](<docs/manufacturing/X40_v5.32_列印資訊（根目錄）.md>)，印表機看 [印表機與列印地點選擇](<docs/manufacturing/X40_v5.32_印表機與列印地點選擇_2026-12-30.md>)，還沒有決定買哪一台。
- 列印只用 v5.32 的 .3mf（Bambu Studio 2.8 以上、X2D），兩版各 14 個：`0`、`1A`、`1B`、`1C`、`2A`、`2B`、`2C`、`3A`、`3B`、`4`、`5`、`6`、`7`、`8`。所有發泡件與 `gear_rib`、`gear_strap`、`root_frame` 都要用這一包重印，不要混用 v5.31 的；其他小零件和 v5.31 相同。
- 電路接法與腳位和 v5.29.1 相同，但 W1、W2、W3、W10 的線長變短，剪線看 v5.32 的「接線圖與線路審查」PDF。飛控參數的數值和 v5.29.1 相同，只改檔頭說明與檢查程式的落地界線。v5.28.1 與 v5.29 的接線圖不要照做。
- 12 片小艙蓋改成 0.1 mm PET 貼片，照「艙蓋貼片」A4 1 比 1 紙型剪，每次飛行前用手指沿邊緣壓一遍。cover_steer 與 cover_fc 要先掀後緣、往後拉 6 mm 再往上拿，直接往上拔會折斷舌片。
- 機腹橫帶 gear_strap 的 4 顆螺絲少一顆就不可以起飛，兩支輪腳往外撐的力全部走這一件。
- 伺服機電源靠電阻 R12 調到 5.4–5.7 V：先焊 33 kΩ，量電壓後照 v5.29.1 報告附錄四的表更換。伺服機因此慢約 8%；空速計故障時，24 m/s 的滾轉晃動最大 10 度（v5.28 是 3.8 度）。
- 自動降落的風速上限是 5 m/s。v5.32 報告記載重跑自動降落 280 次，沒有機體受損；5 m/s 以內單輪最大 107 N，逆風 8 m/s 最大 126 N，有 1 次超過 118 N，鋼線會稍微彎。手動降落時機頭不要抬超過 8 度。
- **模擬器 4.0 對上一條的補充**（[驗證報告](<simulator/v5.32/X-40 v5.32 iOS 模擬器 4.0 驗證報告.md>)）：280 次裡有 6 次在 8 m/s 逆風時被起飛保護中止，實際降落 274 次，0 次損壞的結論不變。8 m/s 逆風比 v5.32 報告寫的重，96 次降落有 29 次單輪超過 118 N，最高 170 N。兩個飛行場的 5 m/s 逆風起降 56 次有 7 次超過 118 N，最高 179 N，**5 m/s 逆風落地後也要檢查主輪鋼線**。
- 方向舵左右各一顆舵機：右舵接 S5，左舵接 S9。
- 尾翼尖端只能承受約 1 kg 的側推力，搬運時不要抓尾翼。
- 三重遙控飛機場不要往西南起飛（模擬器 4.0 驗證報告，v5.32 兩版合計 126 次有 13 次撞樹；v5.27 是 450 次有 73 次）。
- 遙控器設定與腳本和 v5.27 相同；S1 不可以再接到 CH8。
- v5.23 與 v5.23-HDZero 不要拿來飛（自動降落與起落架問題，見 v5.24 改版說明）。

### 主要規格（v5.32，全部為設計值與計算值）

| 項目 | v5.32（DJI） | v5.32-HDZero |
|---|---|---|
| 起飛重量（計算） | 1,916.6 g | 1,899.5 g |
| 圖傳 | DJI O4 Pro | HDZero Race V3 |
| 電池中心 | y = 322 mm | 相同 |
| 重心 | y = −2.6 mm | y = −6.6 mm |
| 翼展／機長 | 1,360 mm／約 986 mm（3D 模型外形，不含空速管；v5.32 外形沒有改） | 相同 |
| 主輪鋼線 | 4.0 mm 琴鋼線（v5.31 是 4.5 mm） | 相同 |
| 動力 | 2 × EMAX ECO II 2306 1700KV，後推；左 APC 7x5E、右 APC 7x5EP | 相同 |
| 電池 | 4S1P Molicel P50B | 相同 |
| 續航（16 m/s，計算） | 約 40 分鐘 | 相同 |
| 飛控 | SpeedyBee F405 WING，ArduPlane 4.7.3 | 相同 |
| 伺服機 | 升降副翼 4 顆與鼻輪轉向 1 顆 ES08MA II、方向舵 2 顆 ES9052MD | 相同 |

來源：各版本的 `mass_budget.csv`、SCAD 檔頭、v5.32 減重版報告與接線圖。

### 3D 外觀圖（v5.31，v5.32 外形相同）

![X-40 v5.31 3D 外觀圖](docs/images/x40_v5_31_3d.png)

這張圖由 v5.31 的 `design/x40_rc_airframe.scad` 以 OpenSCAD 匯出後算圖，視角是右前上方、左後上方、機腹補強近看、俯視、前視與右側視。DJI 與 HDZero 兩版的外形相同，圖上的天線座與相機座是 DJI 版。

- v5.32 的外形、翼樑與鼻輪沒有改；和這張圖不同的是貼片艙蓋與比較細的主輪鋼線，看最上面那張。
- 綠色是機腹橫帶 gear_strap，藍色是 gear_rib，黑色長條是碳片。翼根框 root_frame 夾在 C3 與內翼之間，從外面看不到。
- 模型沒有畫出螺旋槳、馬達、電子設備與空速管。SCAD 裡是實心外形，薄殼與內部補強只在 .3mf 專案檔裡。

### v5.31 的補強（v5.32 沿用）

![v5.31 翼根補強零件的分解圖](docs/images/x40_v5_31_root_reinforcement.png)

翼根補強零件，從右前下方看，沿著裝入的方向拉開：root_frame（PETG）與 gear_strap（PA6-CF），加厚加長的 gear_rib，以及機腹的碳片。v5.32 的線槽跟著 4.0 mm 鋼線改小，要重印。

![v5.30 與 v5.31 薄殼內部的比較](docs/images/x40_v5_30_v5_31_shell_compare.png)

拿掉上表面看薄殼內部，左邊是 v5.30，右邊是 v5.31：接縫整面封起來、內翼的肋變密、馬達艙下面加地板、鼻輪附近加斜隔板。

兩張圖取自《X40 v5.31 薄殼機體強度驗證與補強報告》圖 2、圖 3。

### 總接線圖（v5.32）

![X-40 v5.32 總接線圖](docs/images/x40_v5_32_wiring.png)

- 這是 DJI 版《接線圖與線路審查》PDF 的第 1 頁。
- 焊接時看完整的 6 頁 PDF（腳位、線長、線徑與上電檢查）：[DJI 版](docs/versions/v5.32/x40_v5_32_接線圖與線路審查.pdf)、[HDZero 版](docs/versions/v5.32-HDZero/x40_v5_32_HDZero_接線圖與線路審查.pdf)。HDZero 版的圖傳接線不同，不要照這張圖接。

### 模擬器畫面（模擬器 4.1 與 4.0，機體 v5.32）

**4.1 新增的功能**

| | |
|---|---|
| ![組裝教學，自己動手裝內翼](docs/images/sim41_lesson_wing_hands_on.jpg)<br>組裝教學第 31 步，按「自己動手」把內翼沿翼樑推進去，藍色是目標位置 | ![組裝教學，飛控艙接線](docs/images/sim41_lesson_plugs.jpg)<br>組裝教學第 69 步，飛控艙的訊號插頭與腳位表 |
| ![組裝教學，機翼內的線](docs/images/sim41_lesson_wires.jpg)<br>組裝教學第 41 步，用透視看伺服機延長線的走線 | ![機況小圖示](docs/images/sim41_hud_damage.jpg)<br>重落地後，左上角的機況小圖示標出每一塊的受力與損壞位置 |

**機庫、檢查與墜機重播（4.0 的畫面）**

| | |
|---|---|
| ![機庫開始畫面](docs/images/sim40_hangar.jpg)<br>開始畫面是機庫，機體是 v5.32 DJI 版 | ![透視與零件卡](docs/images/sim40_xray_ribs.jpg)<br>透視模式看外皮裡面的列印肋，零件卡是右中翼前段 M1 |
| ![遙控器](docs/images/sim40_transmitter.jpg)<br>桌上的遙控器，可以操作搖桿、開關與煞車按鈕 | ![舵面方向檢查](docs/images/sim40_surface_check.jpg)<br>拿起機體傾斜，檢查自穩的舵面方向 |
| ![墜機重播](docs/images/sim40_crash_replay.jpg)<br>墜機重播，撞擊前 3 秒，左邊有機殼受力與單輪受力 | ![損傷評估](docs/images/sim40_damage_report.jpg)<br>墜機後的損傷評估：要重印的零件、材料與更換項目 |

- 4.1 的四張是 X40Sim532_v41 在 iPhone 17 Pro 模擬器上的實際截圖，2026-12-30，取自 `X40Sim532_v41_process_data.zip` 的 `screenshots/`，沒有修圖。
- 4.0 的六張是原生 iOS App X40Sim532（模擬器 4.0）在 iPhone 18 Pro 模擬器（iOS 27.0）上的實際截圖，2026-12-30，取自 `X40Sim532_process_data.zip`，沒有修圖。資料夾說明（2026-12-30 13:51 版）記載 4.0 已經在實體 iPhone 上執行過。
- **最新的模擬器是 4.1**（機體仍是 v5.32，飛行物理與飛控參數沒有改），在 `simulator/v5.32/iOS原生版_X40Sim532_v41/`：新增 15 章 96 步的組裝教學與飛行中的機況小圖示，修正機庫拖曳方向與透視閃爍，並加上 Mac Catalyst 目標（Scheme `X40SimMac`，鍵盤與遊戲搖桿），見 [4.1 更新與檔案說明](<simulator/v5.32/iOS原生版_X40Sim532_v41/X-40 iOS 模擬器 4.1 更新與檔案說明.md>)。iOS 版只在 Mac 的 iPhone 17 Pro 模擬器上跑過，還沒有在實體 iPhone 上測。Mac 版在 Apple M5 Pro 虛擬機、macOS 26.6.2 上編譯並執行過，需要 Apple 晶片。
- 4.0 的 App、還原方法與原始碼在 `simulator/v5.32/iOS原生版_X40Sim532/`，測試結果見 [模擬器 4.0 驗證報告](<simulator/v5.32/X-40 v5.32 iOS 模擬器 4.0 驗證報告.md>)。
- 上一版模擬器 3.0（X40Sim527，機體 v5.27）在 `simulator/v5.27/iOS原生版_X40Sim527/`，測試結果見 [模擬器驗證報告](<simulator/v5.27/X40 v5.27 iOS 模擬器驗證報告.md>)。它的六張畫面仍留在 `docs/images/sim_ios_*.jpg`。不用 Xcode 就能開的是網頁版，最新到 v5.20 機體的 sim-v1.6.4（`simulator/v5.20/`）。

### Mac 版怎麼建置與執行

Mac 版和 iPhone 版是同一個專案。機庫、96 步組裝教學、飛行、HUD、飛行重播、墜機重播、物理和飛控都相同。差別是 Mac 用滑鼠點選單，飛行用鍵盤或遊戲搖桿。

**需要什麼**

- Apple 晶片的 Mac。Intel Mac 不能跑，因為場景貼圖和算圖用的是 Apple GPU 才有的功能。
- Xcode。
- 這次是在 macOS 26.6.2 的虛擬機上建置和操作的。還沒有用實體遊戲搖桿測過。

**步驟**

1. 在倉庫裡執行 `git pull`，確認目前在 `main`。
2. 執行 `bash simulator/v5.32/iOS原生版_X40Sim532_v41/X40Sim532_v41_restore.sh`。腳本會核對檔案，並組出完整專案。已經有同名資料夾時，它不會覆蓋。
3. 用 Xcode 打開還原出來的 `X40Sim.xcodeproj`。
4. Scheme 選 `X40SimMac`，裝置選 My Mac。
5. 在 Signing & Capabilities 選你的 Team。
6. 按 Run。

iPhone 仍用 Scheme `X40Sim`，觸控操作不變。

**鍵盤**

| 按鍵 | 作用 |
| --- | --- |
| W / S | 俯仰 |
| A / D | 滾轉 |
| Q / E | 方向 |
| Shift 或 R | 加油門 |
| Ctrl 或 F | 收油門 |
| 空白鍵 | 解鎖或上鎖。重播時是播放或暫停 |
| 1 / 2 / 3 | FBWA、自動起飛、手動 |
| 4 / 5 | 返航、自動降落 |
| C | 切換視角 |
| Tab | 空域顯示 |
| M | 地圖 |
| Z | 按住放大 |
| B | 按住煞車 |
| Esc 或 P | 暫停 |
| H | 顯示或收起按鍵說明 |
| ← / → | 重播時倒轉或快轉 |
| [ / ] | 重播時減慢或加快 |
| 方向鍵 | 機庫轉視角 |
| + / − | 機庫縮放 |
| Enter | 機庫開始飛行 |
| . / , | 組裝教學下一步、上一步 |

**遊戲搖桿**

Xbox、PlayStation、MFi，以及 GameController 支援的 HID 手把都可以用。預設 Mode 2：左桿是油門和方向，右桿是升降和副翼。可改 Mode 1 到 Mode 4。死區、曲線、反向，以及 A、B、X、選單鍵，都可以在「操控」頁調整。插入或拔掉手把會更新連線狀態。沒有實體手把時，同一頁可以打開虛擬搖桿。

預設按鍵：A 解鎖，B 手動，X 切換視角，選單鍵暫停。Y 是空域，L1 是返航、長按自動降落，R1 切換模式，L2 煞車，R2 放大。

Drive 上的 4.1 app zip 還是 Mac 修正之前的檔案，和這個倉庫裡的不一樣。在 Mac 上請用這個倉庫還原，不要用 Drive 上那份舊 zip。

**T.Flight Hotas NEO**

這支搖桿在 Mac 上是一般 USB HID，GameController 讀不到。同一支搖桿會以兩種模式出現：`044F:2801` 是 8 位元 Game Pad，`044F:2800` 是 16 位元 Joystick。Mac 版用 IOHIDManager 讀 Vendor ID `044F` 的 Joystick 和 Game Pad，並依裝置的報告描述解析，插入或拔掉都會更新。Xbox、PlayStation 這類手把仍走原本的 GameController，不會被當成這支搖桿。收到第一筆有效報告之後才接手操作；還沒有資料時油門是 0。預設：X 副翼，Y 升降，扭轉 Rz 方向，油門桿 Z。`2800` 模式另外有 Rx、Ry 和 Slider，預設不用。油門不反向；靜止時實機 Z 約 0.60。按鈕 1 解鎖，2 視角，3 暫停，4 返航，5 切換模式。苦力帽左右切換視角。「操控」頁會顯示偵測到的 PID，也可以看即時軸和按鈕、改每一軸的用途、反向和死區，也可以校正。把某一軸改成某個用途時，原本負責這個用途的軸會改成不用。升降和油門的方向還沒有用推動測試核對。設定 `X40_HID_LOG=1` 時，主控台會印出連線的 VID/PID，並約每秒 5 次印出正規化軸值、苦力帽和按下的按鈕。

iPhone 沒有公開的方法直接讀這支搖桿。iOS 版改成接收 Mac 傳來的操作：兩邊要在同一個區域網路，兩邊都按下確認，而且配對代碼相同，才開始傳送操作。沒有配對的控制封包會被丟掉。連線中斷後，iPhone 回到螢幕搖桿。這條連線也還沒有用實機和實機網路測過。

## 版本怎麼看

- 採用「覆蓋演進式」：設計原始檔放在固定路徑、檔名不含版本號，每一版一個 commit，並以 tag 標記。
- 看某一版：`git checkout <tag>`，例如 `git checkout v5.6`。
- 比較兩版差異：`git diff v5.13 v5.14 -- design/`。
- 每版的改進說明、報告 PDF 與圖表放在 `docs/versions/<版本>/`，保留版本號，只新增不覆蓋。
- 每版詳細變更寫在該版的 commit message（`git log`），一行摘要見 [CHANGELOG.md](CHANGELOG.md)。

| Tag | 內容 |
|---|---|
| `grok_v1` | 2026-09 開源 VR FPV 專案（早期獨立專案，存於 `archive/grok_v1/`） |
| `v1` ～ `v4`、`v4.1` ～ `v4.7`、`v5.0` ～ `v5.14` | X-40 各版本 |
| `docs-law-2026-12-19` | 法規核實用的官方資料 |
| `docs-2026-12-20` | 最外層專案文件（法規核實報告、飛控需求清單、3D 列印比較、台灣採購表） |
| `simulator-v5.14` | v5.14 全 3D 組裝與 CFD 擬真飛行模擬器 |
| `v5.15` ～ `v5.18`、`v5.18-rev2`、`v5.18-rev3` | X-40 v5.15 以後各版本與 v5.18 修訂版（2026-12-21 補入） |
| `docs-standards-2026-12-21` | 《X40 產品標準》v1.1 |
| `v5.18-rev3.1`、`v5.18-rev3.2` | v5.18 rev3 後續修訂（油門／偏航參數與 CG 前移至 y = 0 mm） |
| `v5.19` ～ `v5.21` | X-40 v5.19 升版、v5.20 飛控與滿舵修正、v5.21 實秤配重與首飛空速計基準（2026-12-23 補入，v5.22 之前） |
| `v5.22` | X-40 v5.22：四片升降副翼、預設 FBWA、失聯與低電壓自動降落；tag 標在 2026-12-23 實機修正版（圍欄只警告、連桿 v2） |
| `v5.23`、`v5.24`、`v5.25` | X-40 DJI O4 Pro 版：機鼻與圖傳整合、起落架與自動降落重做、複查 14 項修正 |
| `v5.26`、`v5.27` | X-40 DJI O4 Pro 版：減重與直立尾翼（v5.26）、加寬外翼、後拖臂鼻輪、落地煞車與 Pi 艙（v5.27） |
| `v5.28` | X-40 DJI O4 Pro 版：機構檢查後修正 18 個組裝、拆解與強度問題，機翼外形與飛控增益不變 |
| `v5.28.1` | X-40 DJI O4 Pro 版：電路檢查後修正 11 個接線與供電問題，附全機接線圖；已被取代，不要照做 |
| `v5.29` | X-40 DJI O4 Pro 版：修正 13 個組裝與拆解問題；接線已被 v5.29.1 取代 |
| `v5.29.1` | X-40 DJI O4 Pro 版：伺服機與高度感測器供電改到原廠規格內，列印件和 v5.29 相同 |
| `v5.30` | X-40 DJI O4 Pro 版：發泡件改成薄殼，附 Bambu Lab X2D 列印專案檔；接線與參數和 v5.29.1 相同；強度不夠，不要印來飛 |
| `v5.31` | X-40 DJI O4 Pro 版：補強薄殼機體（翼根框、機腹橫帶、碳片），外形、接線與參數不變；已被 v5.32 取代，42.5 m/s 拉滿桿時外翼會裂開 |
| `v5.32` | X-40 DJI O4 Pro 版：減重 80.9 g（薄壁、4.0 mm 主輪鋼線、貼片艙蓋）並加強外翼前緣；參數數值不變，4 條線變短 |
| `v5.23-HDZero` ～ `v5.32-HDZero` | 同版本號機體的 HDZero 圖傳版（設計檔在 `design/hdzero/`） |

`v5.31`、`v5.31-HDZero`、`v5.32`、`v5.32-HDZero` 四個 tag 還沒有推上 GitHub（2026-12-30 讀取，遠端最新的 tag 是 `v5.30-HDZero`），推上去之前用 commit 取回：`caa2f5cd3c`、`84236da94b`、`687eddf11f`、`91ec7ba723`。

目前倉庫已同步至 **v5.32 與 v5.32-HDZero**（2026-12-29 20:59 台北時間的 Drive 內容）；產品標準 v1.7、v5.32 列印資訊、資料夾說明與採購表備註是 2026-12-30 更新版；模擬器最新是 v5.32 版（模擬器 4.1，2026-12-30 13:49）。v5.22 依修改順序分成多個 commit：2026-12-22 初版、AUTOLAND 參數、連桿 v2、實機修正；較早的狀態用 `git log -- design/` 查看，實機只用 tag `v5.22` 之後的檔案。

2026-12-23 先前補入 v5.18 rev3.1、v5.18 rev3.2、v5.19、v5.20、v5.21 設計與驗證檔、v5.18 crash beta 模擬器、v5.20 實景／iOS 原生模擬器及相關文件。

## 目錄

```
FlyPlan/
├── README.md
├── CHANGELOG.md
├── design/            X-40 設計原始檔（固定檔名，逐版覆蓋）
│   ├── x40_rc_airframe.scad
│   ├── arduplane_baseline.param      （v5.0 起）
│   ├── arduplane_lidar_on.param      （只在 v5.24、v5.25 提供，用 tag 取回；v5.27 的高度感測器已寫進 baseline）
│   ├── hdzero/                       HDZero 圖傳版的 SCAD 與參數（v5.23-HDZero 起，逐版覆蓋）
│   └── scripts/bowden_route.py       （v4.7 提供）
├── sim/               早期版本的模擬與稽核數據（v5.20 以後的結果在 docs/versions/<版本>/）
│   ├── simulation_results.json       （停在 v5.18）
│   └── tube_path.json / antenna_paths.json（停在 v5.15）
│                      （openscad_mesh_audit.json、review_results.json 與 cfd/ 案例用 tag v5.6、v5.7 取回）
├── models/            由 SCAD 匯出的模型
│   │                  （整機、外形與起落架預覽 STL 從 v5.18 起不再提供，用 tag v5.17 取回）
│   ├── print_3mf/                    Bambu Lab X2D 列印專案檔，發泡件是薄殼（v5.30 起）
│   │                                 （v5.31 起機身、內翼、外翼拆成 1A～3B）
│   ├── small_parts_stl.zip           PETG、PA6-CF、TPU 小零件 STL（v5.30 起）
│   └── hdzero/                       HDZero 圖傳版的列印件，檔名相同
├── docs/
│   ├── versions/      每版改進說明、報告、圖表
│   ├── images/        README 用圖：v5.32 改動與總接線圖、v5.31 外觀與補強、模擬器 4.1 與 4.0 畫面（sim41_*.jpg、sim40_*.jpg）
│   │                  （x40_v5_18_rev3_*.png、x40_v5_29_1_wiring.png、sim_ios_*.jpg 是舊版 README 的圖）
│   ├── law/           法規核實報告、官方資料 sources_2026-12-19/、更新前備份 backup/
│   ├── requirements/  飛控系統需求清單、v5.20 自主導航擴充方案草稿
│   ├── manufacturing/ 機體 3D 列印規格與台灣列印服務比較
│   │                  ＋機殼自印 3D 印表機台灣比較（深度擴充版）與 backup/ 深度擴充前備份
│   │                  ＋v5.28 自印 3D 印表機比較（2026-12-26，含 PA6-CF 試印件）
│   │                  ＋v5.30 列印資訊（根目錄，2026-12-27，已由 v5.32 取代）
│   │                  ＋v5.30 印表機選擇 P2S 與 X2D 重查（2026-12-28）
│   │                  ＋v5.32 列印資訊（根目錄，2026-12-30，現行）
│   │                  ＋v5.32 印表機與列印地點選擇（2026-12-30，現行）
│   ├── standards/     X40 產品標準（現行 v1.7，文末附 v5.32 設計對照與待決定的項目）與 backup/ v1.0、v1.1 備份
│   └── procurement/   v5.0 採購 BOM、v5.14、v5.20、v5.22、v5.25 至 v5.32 與各自 HDZero 版的台灣採購表（每分頁一個 CSV）
├── archive/
│   └── grok_v1/       2026-09 開源 VR FPV 專案，原結構保存
└── simulator/         3D 模擬器，依機體版本分子資料夾（對應 Drive「3D模擬器/vX.XX」）
    ├── v5.14/         v5.14 機體的最後一版 x40_v5.14_sim_v1.3.0_offline.html（單檔，用瀏覽器開啟）
    │                  ＋使用與驗證說明、驗證與查核報告、地面打轉分析報告（.md）與驗證腳本 zip
    │   ├── 舊版封存_archive/  sim-v1.0.0 ～ sim-v1.2.3 舊版 HTML
    │   └── iOS版_sim_v1.3.0/  iOS App：Xcode 專案 zip（含 r2）、原始碼_Source/、執行檔_Build/
    ├── v5.18/         sim-v1.4.0（rev2）、實景版 sim-v1.4.1／v1.4.2（rev2）、sim-v1.4.1（rev3）、
    │                  整合版 sim-v1.4.3（rev3＋實景）、crash beta sim-v1.5.0 與撞擊物理報告 PDF
    │   └── iOS版_…/   v5.18rev3 sim-v1.4.1、v5.18rev2 sim-v1.4.2 實景、v5.18rev3 sim-v1.4.3 實景 三套 iOS App
    ├── v5.20/         實景版 sim-v1.6.0 ～ sim-v1.6.4（離線 HTML＋各版 iOS Xcode 專案）、實景 3D 材質與建模資料包、
    │                  FBWA 滾轉晃動根因分析報告 PDF
    │   └── iOS原生版_…/  sim-v2.0.0、sim-v2.0.1 原生 iOS（C 物理核心＋SceneKit）Xcode 專案
    ├── v5.22/
    │   └── iOS原生版_X40Sim522/  內嵌 ArduPlane 4.7.3 的原生 iOS 模擬器：App 與韌體原始碼 zip、原始碼_Source/、
    │                      場景資料/（23 個分割檔）、還原工具與檔案說明、驗證報告
    ├── v5.27/         模擬器 3.0 驗證報告
    │   └── iOS原生版_X40Sim527/  模擬器 3.0（v5.27 與 v5.27-HDZero 兩架）：App 與韌體原始碼 zip、原始碼_Source/、
    │                      場景資料/（26 個分割檔）、還原工具與檔案說明、過程資料 zip
    └── v5.32/         模擬器 4.0 驗證報告（4.1 的飛行物理沒有改，仍然適用）
        ├── iOS原生版_X40Sim532/  模擬器 4.0（v5.32 與 v5.32-HDZero 兩架）：App 與韌體原始碼 zip、原始碼_Source/、
        │                  場景資料/（28 個分割檔）、還原工具與檔案說明、過程資料 zip
        └── iOS原生版_X40Sim532_v41/  模擬器 4.1（同樣兩架，加上組裝教學）：App 與韌體原始碼 zip、原始碼_Source/、
                           場景資料/（27 個分割檔）、還原工具、更新與檔案說明、過程資料 zip
```

## 整理規則

- 各版資料夾內的 `x40_rc_airframe_vX_*_parametric.scad`、`x40_vX_arduplane_baseline.param` 等檔案，在倉庫中改用去掉版本號的固定檔名。
- v1～v3、v4.1 的 `*_1000mm.stl` 依 v4 說明屬於氣動外形，對應到 `models/x40_rc_airframe_1000mm_outer_mold.stl`。
- 若某一版的資料夾沒有提供某個設計、模型或模擬檔（例如 v5.1、v5.3 沒有 STL），該檔會在那一版的 commit 中移除，讓每個 tag 的內容與原資料夾一致；先前版本仍可用 tag 取回。例外：`design/scripts/bowden_route.py` 只在 v4.7 交付，之後沿用。
- Google 文件匯出為 Markdown；Google 試算表每個分頁匯出為一個 CSV。
- v5.1 的 SCAD 與 param 在 Drive 只存成 Google 文件，已匯出為純文字原始碼（移除檔頭 BOM，換行改為 LF）。
- 不納入的重複檔：grok_v1 `limespy_stl/x/` 底下 84 個 3MF 解壓檔（可由同層 .3mf 還原），以及 v1、v2、v4.3 的 SCAD 與 v5.14 的 SCAD、param 共 5 份同名 Google 文件副本。
- 大檔直接存入倉庫，不使用 Git LFS。
- `simulator/` 依版本分子資料夾保存，各版模擬器並存、只新增不覆蓋，方便跨版本比對。模擬器採「機體版本」與「模擬器版本（sim-vX.Y.Z）」雙軌命名；v5.14 的舊版 HTML 放在 `舊版封存_archive/`，v5.18、v5.20 的各版 HTML 並列在同一層。sim-v1.1.0 起為離線單檔，不需連網。
- v5.16 沒有改機體（沿用 v5.15 的 SCAD 與模型），只更新參數與軟體。v5.17、v5.18 資料夾各自附帶的腳本、Lua、驗證 zip 與舊版歸檔放在 `docs/versions/<版本>/`；v5.18 的 rev2、rev3 文件分別放在 `docs/versions/v5.18_rev2/`、`docs/versions/v5.18_rev3/`。
- v5.18 資料夾沒有提供整機、外形與起落架預覽 STL，因此這三個檔在 v5.18 起的快照中移除（可由 tag v5.17 取回）；v5.17 沒有提供 simulation_results，同樣移除（可由 tag v5.16 取回）。v5.18 的驗證結果檔 `x40_v5_18_verification.json` 依慣例存為 `sim/simulation_results.json`。
- iOS 版模擬器依 Drive 原結構保存 Xcode 專案 zip、原始碼、說明與編譯執行檔（未簽章）。
- v5.22 資料夾的 tools.zip、radio.zip 以解壓後的檔案存放（`docs/versions/v5.22/` 與其 `radio/`），過程資料 zip 依 Drive 原檔放在 `docs/versions/v5.22/過程資料/`；Drive「舊版勿用」的檔案即歷史 commit 中的較早狀態，不另存一份。
- v5.22 模擬器 X40Sim522 的完整專案由 app zip、firmware zip 與 `場景資料/` 的 23 個分割檔組成，用同資料夾的 `X40Sim522_restore.sh` 組回，步驟見 `X40Sim522 檔案說明.md`。`原始碼_Source/` 只供看差異與歷史，不含 `model.bin`、`break.bin` 與場景資料，不能單獨編譯。約 1.2 GB 的原始地圖圖磚與樹木原始模型沒有收錄。
- Drive「v5.22 改版目標／過程資料」的 v5.21 原始軌跡、飛控日誌與 CFD 網格／流場分割檔（26 個檔，約 133 MB）在 2026-12-24 補收，依 Drive 原檔放在 `docs/versions/v5.22/改版目標/過程資料/`；`.001`、`.002`… 分割檔的合併方法與 SHA-256 見同資料夾的 `分割檔合併說明.txt`。同資料夾的 `x40_全部結果_紀錄_圖檔.zip` 先前已收錄在上一層。
- v5.23 起有 DJI 與 HDZero 兩條版本線：`design/`、`models/` 是 DJI 版，`design/hdzero/`、`models/hdzero/` 是 HDZero 版，各自逐版覆蓋。兩版資料夾裡相同的腳本、radio 內容、彎折圖與過程資料依 Drive 原樣各存一份，方便單獨取用。
- v5.23 起的 tools.zip、radio.zip 同樣以解壓後的檔案存放在 `docs/versions/<版本>/`；過程資料與飛行軌跡 zip 依 Drive 原檔放在 `docs/versions/<版本>/過程資料/`。
- 模擬器最新是 v5.32 版的 4.1（X40Sim532_v41），用 `X40Sim532_v41_restore.sh` 組回 1,966 個檔案，步驟見 `X-40 iOS 模擬器 4.1 更新與檔案說明.md`。同一個專案有 iOS Scheme `X40Sim` 與 Mac Catalyst Scheme `X40SimMac`。韌體 zip 與 shared、sanchong、houcunyan 三組場景分割檔和 4.0 相同，依 Drive 原樣在兩個資料夾各存一份，方便單獨取用；`原始碼_Source/` 同樣不含 `assembly.bin`、`assembly.sdf` 等二進位資料，不能單獨編譯。App 識別碼和 4.0 相同，裝到 iPhone 會直接取代 4.0。
- v5.32 版的模擬器 4.0（X40Sim532）組成與還原方式和前兩版相同：app zip、firmware zip 與 `場景資料/` 的 28 個分割檔，用 `X40Sim532_restore.sh` 組回 1,949 個檔案，步驟見 `X40Sim532 檔案說明.md`；`原始碼_Source/` 只供看差異與歷史，不含 `struct.bin`、`model.bin` 等二進位資料，不能單獨編譯。驗證報告的 Word 版在 app zip 的 `docs/`，沒有另外解出來。
- v5.27 版模擬器（模擬器 3.0，X40Sim527）組成與還原方式和 X40Sim522 相同：app zip、firmware zip 與 `場景資料/` 的 26 個分割檔，用 `X40Sim527_restore.sh` 組回 1,943 個檔案，步驟見 `X40Sim527 檔案說明.md`；`原始碼_Source/` 只供看差異與歷史，不能單獨編譯。v5.23 至 v5.26、v5.28 至 v5.31 沒有對應的模擬器。舊版 README 的模擬器畫面 `docs/images/sim_ios_*.jpg` 取自這一版 process_data.zip 的 `App畫面/`，沒有修圖；現在的 README 改用模擬器 4.0 的畫面。
- v5.30 起列印件改用 Bambu Studio 專案檔（.3mf），放在 `models/print_3mf/` 與 `models/hdzero/print_3mf/`，檔名去掉版本號；Drive 的「列印與組裝說明」放在 `docs/versions/<版本>/`。Drive 上檔名開頭是「可刪除_有一處數字漏印」的兩個 txt 是印錯的副本，沒有收錄（2026-12-28 已從 Drive 移到垃圾桶）。
- v5.31 起沒有提供 `1_機身`、`2_內翼`、`3_外翼` 三個 .3mf（改成 1A～3B 八個檔），兩版各 3 個 v5.30 舊檔與 v5.29.1 的實心列印包 `print_parts.zip` 已在 2026-12-30 移除，用 tag `v5.30-HDZero` 可以取回全部 8 個。`print_parts.zip` 在 v5.5 叫 verified_stls.zip、在 v5.7 叫 changed_parts_stls.zip。
- v5.32 起 Drive 的版本資料夾分成「1_列印與機體」「2_接線與飛控」「3_檢查資料」三個子資料夾，倉庫仍照原本的固定路徑存放，不另外分層。
- v5.27 設計過程的完整原始檔（模型、計算、模擬輸出、CFD 網格與流場）放在 `docs/versions/v5.27/過程資料/過程資料（完整）/`，DJI 與 HDZero 共用一份；第 8 包切成 8 個分割檔，合併方法見同資料夾的說明。
- v5.26、v5.26-HDZero 沒有提供 `lidar_on.param`（光達選配沒有用新機重新驗證），依慣例從 `design/` 與 `design/hdzero/` 移除，可由 v5.25 的 commit 取回。
- `docs/procurement/X40_v5.22_台灣採購表/` 的內容在 2026-12-23 更新為先買 HDZero（v5.23-HDZero 的規格），Drive 檔名沒有更改；v5.25 以後的採購看各版本與其 HDZero 版自己的採購表。
