# FlyPlan

X-40 Nightmare 1,000 mm 級遙控固定翼的設計、模擬、列印、採購與法規資料，依版本演進整理成 Git 歷史。
資料來源：Google Drive《飛行計劃》。本倉庫為私人倉庫。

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

目前最新的 X-40 版本是 **v5.14**。v5.15 仍在開發中，依指示暫不納入本倉庫。

## 目錄

```
FlyPlan/
├── README.md
├── CHANGELOG.md
├── design/            X-40 設計原始檔（固定檔名，逐版覆蓋）
│   ├── x40_rc_airframe.scad
│   ├── arduplane_baseline.param      （v5.0 起）
│   └── scripts/bowden_route.py       （v4.7 提供）
├── sim/               模擬與稽核數據
│   ├── simulation_results.json
│   ├── openscad_mesh_audit.json / review_results.json / tube_path.json / antenna_paths.json
│   └── cfd/           CFD 案例（.tgz）
├── models/            由 SCAD 匯出的模型
│   ├── x40_rc_airframe_1000mm_outer_mold.stl
│   ├── x40_rc_airframe_1000mm_print.stl
│   ├── x40_rc_airframe_landing_gear_preview.stl
│   └── print_parts.zip（v5.5 為 verified_stls.zip、v5.7 為 changed_parts_stls.zip）
├── docs/
│   ├── versions/      每版改進說明、報告、圖表
│   ├── law/           法規核實報告、官方資料 sources_2026-12-19/、更新前備份 backup/
│   ├── requirements/  飛控系統需求清單
│   ├── manufacturing/ 機體 3D 列印規格與台灣列印服務比較
│   └── procurement/   v5.0 採購 BOM、v5.14 台灣採購表（每分頁一個 CSV）
├── archive/
│   └── grok_v1/       2026-09 開源 VR FPV 專案，原結構保存
└── simulator/         3D 模擬器，依機體版本分子資料夾（對應 Drive「3D模擬器/vX.XX」）
    └── v5.14/         現行正式版 x40_v5.14_sim_v1.2.3_offline.html（單檔，用瀏覽器開啟）
                       ＋使用與驗證說明、空氣力學真實度驗證與 Code Review 報告（.md）
        └── 舊版封存_archive/  sim-v1.0.0 ～ sim-v1.2.2 舊版 HTML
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
