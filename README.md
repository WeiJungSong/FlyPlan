# FlyPlan

X-40 Nightmare 1,000 mm 級遙控固定翼的設計、模擬、列印、採購與法規資料，依版本演進整理成 Git 歷史。
資料來源：Google Drive《飛行計劃》。本倉庫為私人倉庫。

## 最新版本一覽：X-40 v5.30 與 v5.30-HDZero（下方外觀與電路圖目前為 v5.18 rev3）

兩條版本線並存，同版本號是同一架機體，只有圖傳相關的零件、參數與採購項目不同：

| 版本 | 圖傳 | 設計檔 | 改版說明與首飛前地面測試 |
|---|---|---|---|
| v5.30 | DJI O4 Pro | `design/`、`models/print_3mf/`、`models/small_parts_stl.zip` | `docs/versions/v5.30/X40 v5.30 薄殼列印檔與組裝拆解檢查報告.md` |
| v5.30-HDZero | HDZero Race V3 | `design/hdzero/`、`models/hdzero/print_3mf/`、`models/hdzero/small_parts_stl.zip` | `docs/versions/v5.30-HDZero/X40 v5.30-HDZero 薄殼列印檔與組裝拆解檢查報告.md` |

- 設計重量 1,894.7 g（DJI）與 1,877.6 g（HDZero），翼展 1,360 mm；比產品標準的 1,850 g 管制線多 44.7 g 與 27.6 g。組裝後要秤重，模擬驗證到 1,950 g，重心 −13 到 −2 mm。v5.30 沒有重跑飛行模擬，沿用 v5.29.1 的結果。
- 全部為設計、計算、切片與模擬，還沒有列印、焊接或通電，實飛未核實。先印 `0_先試印` 並通過「列印與組裝說明」的六項試印才印整架；裝槳之前做完 v5.29.1 報告附錄四的 14 項上電檢查；首飛前照做 v5.27 報告第十節的地面測試，加上 v5.28 報告第八節多出的檢查。首飛限風速 3 m/s 以下，前幾次降落不用煞車。
- 列印只用 v5.30 的 .3mf（Bambu Studio 2.8 以上、X2D），不要混用 v5.29.1 或更早的發泡件，膠合面不同。`models/print_parts.zip` 與 `models/hdzero/print_parts.zip` 仍是 v5.29.1 的實心列印包，不要用來印 v5.30。
- `1_機身_發泡PLA.3mf` 與 `2_內翼_發泡PLA.3mf` 還沒有收進倉庫（檔案超過下載工具的 10 MB 上限），兩個檔在 Drive「v5.30／1_列印與機體」與「v5.30-HDZero／1_列印與機體」。
- 接線、飛控參數與遙控器設定和 v5.29.1 相同，接線看同資料夾的「接線圖與線路審查」PDF。v5.28.1 與 v5.29 已被取代，接線圖不要照做：v5.28.1 照原設計裝不起來（13 個機構問題），v5.29 的高度感測器與伺服機供電超出原廠規格。
- 主起落架槽旁邊的外皮是最弱的地方：主輪承受 168 N 時外皮應力 13.1 MPa，發泡 PLA 約 15–20 MPa 斷裂（查到的資料，不是實測），餘量 1.1 到 1.5 倍。
- 伺服機電源靠電阻 R12 調到 5.4–5.7 V：先焊 33 kΩ，量電壓後照報告附錄四的表更換。伺服機因此慢約 8%；空速計故障時，24 m/s 的滾轉晃動最大 10 度（v5.28 是 3.8 度）。
- 沒有裝 battery_bar 橫桿不可以起飛。
- 自動降落的風速上限是 5 m/s。v5.28 的模擬在逆風 8 m/s 時主輪受力最高 154 N，上限 168 N。v5.27 的模擬器驗證報告重測 200 次，有 11 次超過 168 N、其中 2 次損壞；v5.28 以後沒有在那個模擬器重測。
- 方向舵左右各一顆舵機：右舵接 S5，左舵接 S9。
- 尾翼尖端只能承受約 1 kg 的側推力，搬運時不要抓尾翼。
- 三重遙控飛機場不要往西南起飛（v5.27 模擬器驗證報告，450 次有 73 次撞樹；之後的版本沒有重跑這一項）。
- 遙控器設定與腳本和 v5.27 相同；S1 不可以再接到 CH8。
- v5.23 與 v5.23-HDZero 不要拿來飛（自動降落與起落架問題，見 v5.24 改版說明）。

下方兩張圖沒有畫出 v5.22 以後的改動：升降副翼改為每側兩片、共四顆舵機（內片 S1／S2、外片 S7／S8），馬達座與外翼（v5.22）、機鼻與天線座（v5.23）、起落架與機腹通氣孔（v5.24、v5.25）、馬達、尾翼與 GPS 位置（v5.26）、外翼、起落架與 Pi 艙（v5.27）、鉸鏈、伺服機座、方向舵傳動、鼻輪轉向與尾翼插片（v5.28）、接線與降壓板位置（v5.28.1）、電池艙線槽、橫桿與電容夾座（v5.29）、伺服機與高度感測器供電（v5.29.1）、薄殼列印與 C2 分成兩件（v5.30）也已更改。

### 最新 3D 外觀圖（v5.18 rev3）

![X-40 v5.18 rev3 最新 3D 外觀圖](docs/images/x40_v5_18_rev3_3d.png)

- 內容：主視角（右前上方斜視）、後上方斜視、俯視、前視、側視，以及 v5.18 rev3 關鍵規格。
- 模型來源：`design/x40_rc_airframe.scad`（v5.18 rev3）以 OpenSCAD 匯出的整機網格（`part="all"`）與起落架預覽幾何（`part="gear_preview"`），並組上 `models/print_parts.zip` 內的艙蓋、天線夾與起落架夾（左右對稱件以鏡射補上）。
- 注意：CAD 沒有建立螺旋槳、馬達與電子元件的實體；兩具推進槳裝在兩側槳艙尾端（槳面 y = −445 mm）。
- 規格來源：`docs/versions/v5.18_rev3/X40 v5.18 rev3 改進說明.md`、rev3 質量模型（AUW 1,493.1 g）、`docs/versions/v5.17/X40 v5.17 改進與驗證說明.md`（展長 1.216 m）；全長約 986 mm 為模型外形尺寸。

### 電路與航電架構圖（v5.18 rev3）

![X-40 v5.18 rev3 電路與航電架構圖](docs/images/x40_v5_18_rev3_electrical_architecture.png)

- 內容：電池與主電源、降壓供電（Pi 專用 UBEC 5 V、舵機 BEC 6.0 V）、飛控各 UART／I2C／PWM／DShot 連接、電調與馬達、舵機、ELRS 與 DJI O4 無線鏈路，以及遙控器、地面站與飛行眼鏡。
- 資料來源：`design/arduplane_baseline.param`、`design/x40_rc_airframe.scad`、`docs/versions/v5.18_rev3/`，並參考 v5.0、v5.16、v5.17、v5.18 的接線與電源說明。只畫文件有記載的連接。
- 待確認：圖傳供電方式（v5.0 規則為電池直供；v5.17 列 9 V BEC 溫升桌測），以及電調 TLM 遙測輸出是否具備（v5.16 列為未核實）。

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
| `v5.30` | X-40 DJI O4 Pro 版：發泡件改成薄殼，附 Bambu Lab X2D 列印專案檔；接線與參數和 v5.29.1 相同 |
| `v5.23-HDZero` ～ `v5.30-HDZero` | 同版本號機體的 HDZero 圖傳版（設計檔在 `design/hdzero/`） |

目前倉庫已同步至 **v5.30 與 v5.30-HDZero**（2026-12-27 23:01 台北時間的 Drive 內容，缺上面寫的兩個 .3mf）；模擬器最新是 v5.27 版。v5.22 依修改順序分成多個 commit：2026-12-22 初版、AUTOLAND 參數、連桿 v2、實機修正；較早的狀態用 `git log -- design/` 查看，實機只用 tag `v5.22` 之後的檔案。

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
├── sim/               模擬與稽核數據
│   ├── simulation_results.json
│   ├── openscad_mesh_audit.json / review_results.json / tube_path.json / antenna_paths.json
│   └── cfd/           CFD 案例（.tgz）
├── models/            由 SCAD 匯出的模型
│   ├── x40_rc_airframe_1000mm_outer_mold.stl
│   ├── x40_rc_airframe_1000mm_print.stl
│   ├── x40_rc_airframe_landing_gear_preview.stl
│   ├── print_3mf/                    Bambu Lab X2D 列印專案檔，發泡件是薄殼（v5.30 起）
│   ├── small_parts_stl.zip           PETG、PA6-CF、TPU 小零件 STL（v5.30 起）
│   ├── print_parts.zip（v5.5 為 verified_stls.zip、v5.7 為 changed_parts_stls.zip；內容停在 v5.29.1）
│   └── hdzero/                       HDZero 圖傳版的列印件，檔名相同（print_parts.zip 從 v5.23-HDZero 起）
├── docs/
│   ├── versions/      每版改進說明、報告、圖表
│   ├── images/        README 用圖：v5.18 rev3 3D 外觀圖、電路與航電架構圖
│   ├── law/           法規核實報告、官方資料 sources_2026-12-19/、更新前備份 backup/
│   ├── requirements/  飛控系統需求清單、v5.20 自主導航擴充方案草稿
│   ├── manufacturing/ 機體 3D 列印規格與台灣列印服務比較
│   │                  ＋機殼自印 3D 印表機台灣比較（深度擴充版）與 backup/ 深度擴充前備份
│   │                  ＋v5.28 自印 3D 印表機比較（2026-12-26，含 PA6-CF 試印件）
│   ├── standards/     X40 產品標準（現行 v1.6）與 backup/ v1.0、v1.1 備份
│   └── procurement/   v5.0 採購 BOM、v5.14、v5.20、v5.22、v5.25 至 v5.30 與各自 HDZero 版的台灣採購表（每分頁一個 CSV）
├── archive/
│   └── grok_v1/       2026-09 開源 VR FPV 專案，原結構保存
└── simulator/         3D 模擬器，依機體版本分子資料夾（對應 Drive「3D模擬器/vX.XX」）
    ├── v5.14/         現行正式版 x40_v5.14_sim_v1.3.0_offline.html（單檔，用瀏覽器開啟）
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
    └── v5.27/         模擬器 3.0 驗證報告
        └── iOS原生版_X40Sim527/  模擬器 3.0（v5.27 與 v5.27-HDZero 兩架）：App 與韌體原始碼 zip、原始碼_Source/、
                           場景資料/（26 個分割檔）、還原工具與檔案說明、過程資料 zip
```

## 整理規則

- 各版資料夾內的 `x40_rc_airframe_vX_*_parametric.scad`、`x40_vX_arduplane_baseline.param` 等檔案，在倉庫中改用去掉版本號的固定檔名。
- v1～v3、v4.1 的 `*_1000mm.stl` 依 v4 說明屬於氣動外形，對應到 `models/x40_rc_airframe_1000mm_outer_mold.stl`。
- 若某一版的資料夾沒有提供某個設計、模型或模擬檔（例如 v5.1、v5.3 沒有 STL），該檔會在那一版的 commit 中移除，讓每個 tag 的內容與原資料夾一致；先前版本仍可用 tag 取回。例外：`design/scripts/bowden_route.py` 只在 v4.7 交付，之後沿用。
- Google 文件匯出為 Markdown；Google 試算表每個分頁匯出為一個 CSV。
- v5.1 的 SCAD 與 param 在 Drive 只存成 Google 文件，已匯出為純文字原始碼（移除檔頭 BOM，換行改為 LF）。
- 不納入的重複檔：grok_v1 `limespy_stl/x/` 底下 84 個 3MF 解壓檔（可由同層 .3mf 還原），以及 v1、v2、v4.3 的 SCAD 與 v5.14 的 SCAD、param 共 5 份同名 Google 文件副本。
- 大檔直接存入倉庫，不使用 Git LFS。
- `simulator/` 依版本分子資料夾保存，各版模擬器並存、只新增不覆蓋，方便跨版本比對。模擬器採「機體版本」與「模擬器版本（sim-vX.Y.Z）」雙軌命名；各機體版本目錄只放最新正式版 HTML，舊版放 `舊版封存_archive/`。sim-v1.1.0 起為離線單檔，不需連網。
- v5.16 沒有改機體（沿用 v5.15 的 SCAD 與模型），只更新參數與軟體。v5.17、v5.18 資料夾各自附帶的腳本、Lua、驗證 zip 與舊版歸檔放在 `docs/versions/<版本>/`；v5.18 的 rev2、rev3 文件分別放在 `docs/versions/v5.18_rev2/`、`docs/versions/v5.18_rev3/`。
- v5.18 資料夾沒有提供整機、外形與起落架預覽 STL，因此這三個檔在 v5.18 起的快照中移除（可由 tag v5.17 取回）；v5.17 沒有提供 simulation_results，同樣移除（可由 tag v5.16 取回）。v5.18 的驗證結果檔 `x40_v5_18_verification.json` 依慣例存為 `sim/simulation_results.json`。
- iOS 版模擬器依 Drive 原結構保存 Xcode 專案 zip、原始碼、說明與編譯執行檔（未簽章）。
- v5.22 資料夾的 tools.zip、radio.zip 以解壓後的檔案存放（`docs/versions/v5.22/` 與其 `radio/`），過程資料 zip 依 Drive 原檔放在 `docs/versions/v5.22/過程資料/`；Drive「舊版勿用」的檔案即歷史 commit 中的較早狀態，不另存一份。
- v5.22 模擬器 X40Sim522 的完整專案由 app zip、firmware zip 與 `場景資料/` 的 23 個分割檔組成，用同資料夾的 `X40Sim522_restore.sh` 組回，步驟見 `X40Sim522 檔案說明.md`。`原始碼_Source/` 只供看差異與歷史，不含 `model.bin`、`break.bin` 與場景資料，不能單獨編譯。約 1.2 GB 的原始地圖圖磚與樹木原始模型沒有收錄。
- Drive「v5.22 改版目標／過程資料」的 v5.21 原始軌跡、飛控日誌與 CFD 網格／流場分割檔（26 個檔，約 133 MB）在 2026-12-24 補收，依 Drive 原檔放在 `docs/versions/v5.22/改版目標/過程資料/`；`.001`、`.002`… 分割檔的合併方法與 SHA-256 見同資料夾的 `分割檔合併說明.txt`。同資料夾的 `x40_全部結果_紀錄_圖檔.zip` 先前已收錄在上一層。
- v5.23 起有 DJI 與 HDZero 兩條版本線：`design/`、`models/` 是 DJI 版，`design/hdzero/`、`models/hdzero/` 是 HDZero 版，各自逐版覆蓋。兩版資料夾裡相同的腳本、radio 內容、彎折圖與過程資料依 Drive 原樣各存一份，方便單獨取用。
- v5.23 起的 tools.zip、radio.zip 同樣以解壓後的檔案存放在 `docs/versions/<版本>/`；過程資料與飛行軌跡 zip 依 Drive 原檔放在 `docs/versions/<版本>/過程資料/`。
- 模擬器最新是 v5.27 版（模擬器 3.0，X40Sim527），組成與還原方式和 X40Sim522 相同：app zip、firmware zip 與 `場景資料/` 的 26 個分割檔，用 `X40Sim527_restore.sh` 組回 1,943 個檔案，步驟見 `X40Sim527 檔案說明.md`；`原始碼_Source/` 只供看差異與歷史，不能單獨編譯。v5.23 至 v5.26、v5.28 至 v5.30 沒有對應的模擬器，App 裡的機體仍是 v5.27。
- v5.30 起列印件改用 Bambu Studio 專案檔（.3mf），放在 `models/print_3mf/` 與 `models/hdzero/print_3mf/`，檔名去掉版本號；Drive 的「列印與組裝說明」放在 `docs/versions/<版本>/`。Drive 上檔名開頭是「可刪除_有一處數字漏印」的兩個 txt 是印錯的副本，沒有收錄。
- v5.27 設計過程的完整原始檔（模型、計算、模擬輸出、CFD 網格與流場）放在 `docs/versions/v5.27/過程資料/過程資料（完整）/`，DJI 與 HDZero 共用一份；第 8 包切成 8 個分割檔，合併方法見同資料夾的說明。
- v5.26、v5.26-HDZero 沒有提供 `lidar_on.param`（光達選配沒有用新機重新驗證），依慣例從 `design/` 與 `design/hdzero/` 移除，可由 v5.25 的 commit 取回。
- `docs/procurement/X40_v5.22_台灣採購表/` 的內容在 2026-12-23 更新為先買 HDZero（v5.23-HDZero 的規格），Drive 檔名沒有更改；v5.25 以後的採購看各版本與其 HDZero 版自己的採購表。
