# X-40 飛行模擬器（iOS 原生，機體 v5.22）

## 裝到 iPhone
1. 用 Xcode 開 `X40Sim.xcodeproj`，上方 Scheme 選 `X40Sim`。
2. 點左側專案 → Targets 的 X40Sim → Signing & Capabilities → Team 選你的 Apple ID。如果識別碼重複，把 Bundle Identifier 改成自己的名稱。
3. iPhone 接上 Mac，在上方裝置選單選你的 iPhone，按 Run。第一次要在 iPhone 開啟「開發者模式」，並在「一般 → VPN 與裝置管理」信任你的憑證。
4. Backbone One 插上就能用，按鍵表在 App 的「操控」頁。

`X40Sim-Dev` 是開發用的 Scheme，會直接讀這個資料夾的 Data 並輸出測試畫面，平常不用。

## 換機體、改設計
- App 的「設計」頁可以即時改重量、重心、推力、阻力、舵面效力、舵機速度，也可以改幾個 ArduPlane 參數。關掉 App 就回到 v5.22。
- 正式改版：複製 `Data/aircraft/x40_v522`，改名成新的 id，例如 `x40_v523`。
  - `aircraft.json`：質量、重心、慣量、氣動、動力、舵機、起落架接觸點、感測器、相機。`id` 要和資料夾名稱相同。
  - `arduplane.param`：這架飛機的 ArduPlane 參數檔。
  - `model.bin`、`visual.json`：外觀模型和會動的零件。
- 不想重編：把整個機體資料夾放進 iPhone「檔案」App 的 X-40 模擬器／aircraft，重開 App 就會出現在「場地」頁的機體清單。
- 新場地同樣放 `Data/fields/<id>`，或「檔案」App 的 fields 資料夾。
- 目前的氣動核心是無尾翼身融合、雙發推進式、四片升降副翼、雙方向舵。差異大的構型（例如有平尾）要另外寫 `Core/plant.cpp` 的力模型。

## 資料夾
- `App/` 畫面、介面、輸入、聲音（Swift、Metal）
- `Core/` 飛行物理、氣流、電池、舵機、碰撞、空域判斷（C++）
- `Firmware/` ArduPlane 4.7.3（commit d9c5097）與嵌入介面 `x40_fc.*`。控制邏輯沒有改；為了嵌入，更動了 SITL 平台層，並在 EKF3 加了一個只有「回到起點」會用到的重新初始化函式。
- `Data/` 機體、兩個飛行場、共用材質、著色器
- `_work/` 編譯和測試用的暫存檔，可以整個刪掉

## 授權與出處
- ArduPilot：GPLv3。只供自己使用沒有問題；如果把 App 給別人，就要依 GPLv3 一併提供原始碼。
- 建物、道路、2024 正射影像：內政部國土測繪中心。20 m 數值地形：內政部地政司（2025）。
- 道路中心線、橋、樹林：© OpenStreetMap contributors（ODbL）。
- 樹木模型和材質：Poly Haven（CC0）。
- 空域：新北市、臺北市 115 年 12 月 22 日生效的公告，民航局機場四周範圍公告。
