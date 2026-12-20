# Product Team 交叉查核

## 電氣（Double E）

- 撰寫：Double E；日期 2026-09-25（Asia/Taipei），網頁存取日期同日。
- 對象：`/workspace/fpv-handoff/xcheck/機構工程師.md`（15:52 版）的 §2–3、§9、§10，以及它和 `/workspace/vr-fpv-avionics/01-wiring-power-topology.md` 的電源拓樸是否相容。
- 規則：每條附官方 URL 或 path:line；查不到寫「未能確認」；「設計判斷」代表是由官方數據推導出的工程判斷，不是官方明文。
- 官方網頁的文字副本放在 `/workspace/fpv-handoff/xcheck/sources/`（`openhd_*.txt`、`rpi_power-supply_excerpt.txt`、`flightory_superstingray.txt`、`SpeedyBee_F405_WING_APP_Manual_EN_20251119.txt`），下面的行號都指這些副本。

### E-1 圖傳列：DJI O3 不在凍結架構 → **已修正，同意現行寫法**
- 專案凍結架構是獨立 OpenHD（ELRS 控制與 OpenHD 圖傳分離）。舊版把「Caddx Ratel 2＋類比圖傳／DJI O3」算進重量，這是錯的。
- 現行版 `機構工程師.md:72` 已刪除這一列，`:73–75` 改成「OpenHD 鏡頭＋Wi-Fi 網卡本體＋天線／CSI 排線／散熱片」，而且不另算 VTX。**同意**。
- 鏡頭下限用 Pi Camera Module 2（IMX219）3 g。這顆確實在 OpenHD 清單上（`sources/openhd_cameras.txt:28–31`，https://openhdfpv.org/hardware/cameras ），但同頁 `:69` 原文是 “These cameras aren't really recommended for FPV … V2 sensor is about to follow”（指停產）。**建議**：下限可以保留當重量參考，但選型不要用 V2；推薦鏡頭（例如 `:21–23` Arducam IMX477M，標 “low weight,small”）的重量**未公開，未能確認**。
- 殘留問題：`01-wiring-power-topology.md:19`（R4）和 `:167–168` 還寫著「類比 VTX／9V 墊」的供電規則。本專案圖傳走 OpenHD，這兩處已過時。我**已更新 01**（見 E-7）。

### E-2 網卡與 Pi 的 BEC：官方原文與共識措辭
- **OpenHD Wiring 頁（Evo／Latest，最後更新 2025-07-29）** https://openhdfpv.org/hardware/wiring 原文（`sources/openhd_wiring.txt`）：
  - `:10` “The solution for those kinds of problems is to solder power from a BEC or other 5v power supply, to the wifi adapter(s).”
  - `:18` “use a quality BEC with at least 3A”
  - `:22` “do power the raspberry pi through the GPIO pins or by soldering power to the underside of the board”
  - `:32` “Example of a raspberry pi powered through the GPIO pins (+ 5V -> pin 4 / ground -> pin 6)”
  - 這一頁**沒有**明文要求網卡和 Pi 各用一顆 BEC。
- **⚠ 更正機構工程師.md:76 的依據**：他寫「舊版 gitbook 寫 one for the Wifi-Adapter and one for the Raspberry，不當作現行要求」。但同一句話**仍然在現行 Evo 文件裡**：
  - First Time Setup 頁 https://openhdfpv.org/hardware/first-time-setup （最後更新 2025-07-29；`sources/openhd_first-time-setup.txt:15–19`）在 “Air cheap／A Raspberry Pi Zero 2” 下方寫：“High Quality BEC's, one for the Wifi-Adapter and one for the Raspberry. (See Wiring -> Power)”
  - 同頁 `:37` 還寫：“most SBC's have limited USB-Output-Power, we need a dedicated BEC for that Card's”
  - 所以 OpenHD 官方兩頁講法不一致：Wiring 頁只要求 ≥3A BEC 供網卡、Pi 走 GPIO；First Time Setup 頁建議兩顆。這不是「舊版才有」。
- **共識措辭（照用）**：「一顆 3A 以上 BEC 同時供網卡與 Pi，是否拆兩顆待網卡耗電查到再定」。這句符合 Wiring 頁，但要**附註**：OpenHD First Time Setup 建議兩顆（上面的出處），所以「一顆」屬於暫定，不是官方唯一做法。
- 網卡耗電：OpenHD 只列 TX 功率，例如 BLM8812EU “5.8 | +800mW”（`sources/openhd_wifi-adapters.txt:23–26`）。這是射頻輸出功率，**不是** 5V 耗電流。BL-M8812EU2、ASUS USB-AC56 的 5V 耗電在官方頁**未能確認**。
- 網卡重量：沿用機構工程師.md:74（BL-M8812EU2 未公開、假設 5 g；USB-AC56 官方 50.2 g）。我**未另外查核**這兩個數字的官方頁。
- **額外風險（給法規部門）**：OpenHD 網卡頁 `sources/openhd_wifi-adapters.txt:84` 原文 “This wifi chip/module doesnt have FCC and CE certification to use or buy in EU”（BLM8812EU）。機構工程師.md:338 建議用「BL-M8812EU2 級輕量網卡」壓到 1 kg 以下，所以這張卡在台灣的 NCC 型式認證狀態要查；**未能確認**。

### E-3 OpenHD 對 Pi Zero 2 W 的支援 → **部分同意**
- **Evo（Latest）AirSBC 清單** https://openhdfpv.org/hardware/raspberry （最後更新 2025-07-29；`sources/openhd_raspberry.txt:5–17`）：
  - 標題原文 “Supported Raspberry's for the AirSBC in descending order from good to worse”。
  - 依序是 CM4、4B、3B+、3B、3B mini、3A、CM3+、2B v1.2、3A+、**Zero 2**（**最後一名**）。
  - Zero 2 的註腳 3 原文是 “The most widely used and cost/effective”。
  - 清單上**沒有 Pi 5**。
- **GroundSBC 清單**（`:22–28`）：CM4、4B、3B+、3B、CM3+。Pi 4B 當地面站**有列**；Zero 2 **沒列**。
- 2.0 Legacy 文件（`sources/openhd_2.0_sbcs.txt:45–47`，https://openhdfpv.org/2.0/hardware/sbcs ）寫 “Raspberry Pi Zero 2 W — yes（Air）— no（Ground）”。這份是舊版文件，只能當輔助。
- 下載頁 https://openhdfpv.org/downloads （`sources/openhd_downloads.txt:39`）寫 “Current Version: 2.6.4-evo”；同頁 `:25` 的系統需求寫 “Raspberry Pi 4B or compatible SBC”。
- **判斷**：
  - 團隊說「2.6.4 支援 Pi 2／3／4／Zero 2 W，不支援 Pi 5」，和 Evo 文件清單**一致**。
  - 但 Evo 文件沒有標版本號，映像檔**逐版**的支援說明**未能確認**。
  - 「不支援 Pi 5」只能說「官方清單未列」，**沒有看到明文排除**。
  - 注意：Legacy 的 “Building an Image” 頁有 `--platform = rpi5` 範例，但該頁標示 “no longer actively maintained”，不能當支援證據。
- **Zero 2 W 的鏡頭／編碼限制**：
  - Evo 文件**沒有**針對 Zero 2 W 的解析度、幀率或編碼限制，**未能確認**。
  - 相關原文只有以下幾段：
    - First Time Setup `:20` “the Pi Zero uses a 22 Pin type B csi cable”：鏡頭排線要選 22-pin，這會影響鼻艙排線長度與型號。
    - `:23` 把 CM4＋Ochin 列為 “better for advanced features/dual Camera”：雙鏡頭**不建議**用 Zero 2。
    - Wiring `:24` “On the raspberry pi zero, the camera connection is not very secure”：排線要加膠帶或熱熔膠固定。
    - Camera Settings https://openhdfpv.org/software-setup/camera-settings （`sources/openhd_camera-settings.txt:14–15`）：在 Raspberry Pi 上 “720p resolution at 120fps … may lead to issues”，建議 “720p at 30fps” 恢復穩定。這條泛指 Raspberry Pi，不是專對 Zero 2。
  - 所以機構工程師.md:77、:346 寫「Zero 2 W 能否順跑選定鏡頭與網卡仍待確認」是**正確**的。

### E-4 Pi 供電（raspberrypi.com）與 BEC 容量推論
- 出處：https://www.raspberrypi.com/documentation/computers/raspberry-pi.html “Power supply” 一節（`sources/rpi_power-supply_excerpt.txt`）：
  - `:3` “All models require a 5.1V supply”
  - `:53–56` Pi 4 Model B：Recommended PSU 3.0A；Maximum total USB peripheral 1.2A；Typical bare-board active 600mA
  - `:81–84` **Zero 2 W：Recommended PSU 2A**；USB 是 “Limited by PSU, board, and connector ratings only.”；bare-board 350mA
  - `:88` “The Camera Module requires 250mA.”
  - Zero 2 W 產品頁 https://www.raspberrypi.com/products/raspberry-pi-zero-2-w/ 推薦官方 “Raspberry Pi 12.5W Micro USB Power Supply”。
- **推論（設計判斷）**：
  - 機上用 **Zero 2 W**：Pi 建議 2A，加上網卡耗電（未知），剛好碰到 OpenHD 的 ≥3A 下限。網卡如果是 +800mW 級（BLM8812EU），3A 共用是否夠**未能確認**。所以共識措辭保留「拆兩顆待網卡耗電再定」是對的。
  - 機上如果改用 **Pi 4B**：Pi 自己就建議 3.0A，一顆 3A BEC 已經全部給 Pi，**不應**再和網卡共用。這時應該拆兩顆，或單顆容量明顯高於 3A（實際數值待網卡耗電確定）。
  - 地面站 Pi 4B：網卡如果吃 Pi 的 USB，受 1.2A 總上限限制；Wiring 頁 `:8` 也警告 Pi USB 電不夠時會出現假干擾和斷訊。地面站網卡同樣建議外部供電。
  - 電壓：Pi 要求 5.1V，BEC 輸出應選 5.0–5.2V 級。實際容差範圍官方沒有在該節寫出，**未能確認**。

### E-5 SpeedyBee 板載電源軌與「Pi 不得共用 Vx」
- 手冊（2025-11-19 版，`sources/SpeedyBee_F405_WING_APP_Manual_EN_20251119.txt`）規格表：
  - `:853–855` FC BEC “Output 5.2V +/- 0.1V DC Continuous current 2.4 Amps, 3A Peak”
  - `:857–860` VTX BEC “9V +/- 0.1V DC Continuous current 1.8 Amps, 2.3A Peak；Voltage adjustable, 9V Default, 12V or 5V via jumper”
  - `:862–864` Servo BEC “4.9V +/- 0.1V DC Continuous current 4.5 Amps, 5.5A Peak；Voltage adjustable, 4.9V Default, 6V or 7.2V via jumper”
  - 手冊內部不一致：`:711–713` 電源圖寫 “SERVO BEC 5V 5A”。以規格表為準，實機再確認。
- `:735–740`：FC BEC 如果不接 LED，5V 墊 “will have a 1.3A surplus”。
- **Pi 不得共用 Vx（R3）的依據**：
  1. Vx 預設 4.9V ±0.1，低於 Raspberry Pi 要求的 5.1V（E-4 `:3`）。
  2. 同一個跳線可以把 Vx 切到 6V／7.2V（`:863–864`），誤切會直接超過 Pi 的供電規格。
  3. 舵機堵轉或急動造成的電流尖峰會落在同一軌上（設計判斷；舵機堵轉電流**未能確認**）。
  - 手冊本身**沒有**「Pi 不可接 Vx」的明文，本條屬於依官方數據推導的設計規則。
- **其他板載軌也不適合 Pi＋網卡**：
  - FC 5V 墊只剩 1.3A，低於 Zero 2 W 建議的 2A，也低於 OpenHD 的 ≥3A。
  - VTX BEC 就算跳成 5V，連續 1.8A 也低於 2A 和 3A。
  - 所以 OpenHD 機上端**必須另外裝 BEC**，這和 01 R2「機上 Pi 必須獨立 BEC」一致。

### E-6 三架候選機的設計者電池 vs 01 電源拓樸
- **01 的前提**：`01-wiring-power-topology.md:31`「LiPo 2S–6S」；SpeedyBee 手冊 `:833–835` “Input voltage range 7~36V (2~6S LiPo)”。

| 機體 | 設計者原文電池 | 出處 | 是否在 FC 2–6S 內 | 備註 |
|---|---|---|---|---|
| Lime Spy 413429 | “2200mAh 3s Li-Po” | 機構工程師.md:29（Printables API 原文） | 是 | 無 |
| HAWk 422806 | 建議配置 “4S 1300mAh LiPo”；原型 “4S 1200mAh”；高速配置 “6S 800-900mAh LiPo” | Printables 422806 描述（Printables 公開 GraphQL API `print(id:422806){description}` 取回）；機構工程師.md:333 只寫 4S 1300 | 是（6S 在上限） | 用 6S 時，外接 BEC 的輸入範圍必須涵蓋 6S；BEC 型號未定，**未能確認** |
| Super Stingray | “4S (max 4S4P 14Ah Li-Ion) or smaller pack / LiPo” | https://flightory.com/product/superstingray/ （`sources/flightory_superstingray.txt:145–146`） | 是（4S） | **機構工程師.md 沒寫這台的電池**；§2-3 的電池上限 238 g（4S 2200 LiPo）也不涵蓋 4S4P Li-ion。這台的重量直接引 AUW 1000–2500 g（:332），不受影響 |

- **相容性判斷**：三台的電池電壓都在 SpeedyBee 的 2–6S 範圍內，也符合 01 的拓樸（電池 → PDB＋ESC 直通＋外接 BEC）。要補的地方：
  1. 01 原本寫「獨立 BEC（僅 Pi）」，沒有包含網卡，和 OpenHD Wiring 頁 `:10` 不一致。**已改成「Pi＋網卡」**（E-7）。
  2. 如果採用 Li-ion（Super Stingray 選項），`BATT_LOW_VOLT`／`BATT_CRT_VOLT` 的每芯門檻要依電芯規格另訂；官方 Plane 文件沒有給 Li-ion 建議值，**未能確認**。
  3. 外接 BEC 的輸入電壓範圍必須涵蓋所選電池（3S～6S）。型號未定，**未能確認**。

### E-7 本次對 01 的更動（Double E 自有檔）
- R2、R4、ASCII 圖、mermaid、§3 圖傳列都改了：外接 BEC 供「Pi＋OpenHD 網卡」（暫定一顆 ≥3A，是否拆兩顆待網卡耗電再定）；類比 VTX／9V 墊改註為「本專案不用（OpenHD 取代）」。
- 來源同 E-2 到 E-5。

### E-8 機構工程師.md 錯誤／待修清單（電氣面）
1. `:76` 說「one for the Wifi-Adapter and one for the Raspberry」只在舊版 gitbook：**錯**。現行 Evo First Time Setup 頁仍有這句（E-2）。共識措辭不變，但依據要改成「OpenHD 兩頁說法不一」。
2. `:73` 鏡頭下限用 Pi Cam V2：OpenHD 自己寫 “aren't really recommended for FPV”。重量參考可以留，但要註明不採用。
3. `:74`、`:338` 推薦 BL-M8812EU2：OpenHD 註明它沒有 FCC／CE 認證，台灣 NCC 狀態**未能確認**。要交給法規部門。
4. `:77`、`:347` 寫 Evo 清單「列了 Zero 2」：正確。但漏了「清單按由好到差排序，Zero 2 排最後」和「雙鏡頭建議 CM4」，也漏了 Zero 用 22-pin 排線（影響鼻艙排線）。
5. 電池欄（`:82`）和 §10 沒有寫 Super Stingray 的設計者電池（4S，最大 4S4P 14Ah Li-ion），也沒寫 HAWk 的 6S 800–900 選項。
6. `:70` 說 SpeedyBee 官網 404、規格引經銷商託管手冊：官方下載頁 https://www.speedybee.com/f405-wing-app-download/ 可以取得 2025-11-19 版手冊（https://spcdn.speedybee.cn/cdn/199051892796428288.pdf ），建議改引官方來源。新版手冊 `:50–56` 仍寫 “52（L） x 32（W） x 19（H） mm”、“35g（with USB extender）”；FC 板 8.9 g（`:828–830`）、PDB 11.4 g（`:867–869`）、無線板 4.2 g（`:891–895`），數字一致。
