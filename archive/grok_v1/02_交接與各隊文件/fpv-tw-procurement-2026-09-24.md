# 台灣 FPV／飛控／ELRS／Pi 採購核對（2026-09-24）

> 查詢日期：2026-09-24（Asia/Taipei）  
> 方法：僅公開官網／商店頁／公開目錄（WebSearch／WebFetch）；未登入付費牆、未下單。  
> 價格僅記「頁面標價／約估」；庫存僅記頁面可見線索，不保證即時可出貨。

## 總結（10 行內）

1. **樹莓派**：奧斯丁 OURSTEAM、莓亞科技、Ricelee、PlayRobot 四家公開入口仍有效；Pi 5 4GB／Zero 2 W 有頁面標價與庫存線索，優先選標發票／代理通路。  
2. **飛控／ELRS／GPS**：翔大模型（Holybro、ELRS Nano、M10 GPS）、酷飛多軸聯盟（RadioMaster ELRS、HDZero）、天鷹露天店、向成／SparkNavi（台製 Blue）可作台灣入口。  
3. **SpeedyBee F405 Wing（固定翼）**：飛比／東森／露天有「Wing APP」公開標價約 NT$1,795–3,582；**須確認品名含 Wing、非穿越機 stack**；Matek F405-WING 原版 EOL，V2 台灣現貨未確認。  
4. **動力／耗材**：3DMart、起點設計（Polymaker）、momo「3D列印基地站」eSUN PLA-LW、翔大 ESC／模型社碳纖棒通路可用。  
5. **OpenHD 網卡**：**禁止買普通家用 USB WiFi**；須對照 [openhdfpv.org WiFi Adapters](https://openhdfpv.org/hardware/wifi-adapters/)；台灣可找 ALFA AWUS036ACH（榆閤／ALFA 台灣頁）或確認晶片為 RTL8812AU 的 ASUS USB-AC56。  
6. **圖傳紅線**：不推薦無 NCC 大功率裸模當消費品、不推薦改機圖傳、不以家用 WiFi 熱點當主圖傳；高功率類比 VTX 標「研究／合法頻段與功率」。  
7. **發票優先**：Pi→代理電商；射頻／飛控→實體模型社（翔大、酷飛）+ LINE 確認現貨。  
8. **模型新天地**：未找到穩定官網商品目錄，暫以 FB／社群線索看待，不列為主入口。  
9. **M0 試作一架**：建議「列印結構＋Wing 飛控＋ELRS＋類比或 OpenHD 二選一＋HDMI IN 頭顯」；總粗估見下方（含草稿估）。  
10. **需電聯**：SpeedyBee Wing 實體店現貨、Matek Wing-V2、IMX477／HQ Camera 各店庫存、NCC 標示與開票細節。

## 通路總表

| 通路名稱 | 類型 | 官網或公開入口 | 電話或 LINE（僅公開資訊） | 適合品類 | 備註（NCC／發票／研究用標示等） |
|---|---|---|---|---|---|
| 奧斯丁國際 OURSTEAM | 代理／教育電商 | https://www.oursteam.com.tw/ ；Pi 專區 https://www.oursteam.com.tw/products.php?category=3 | 04-2375-3535；LINE @oursteam | Pi 5／套件／STEAM | 公開標示代理 Pi 等；頁面有庫存數字；統編公開 |
| 莓亞科技 | 代理／電商 | https://www.meiyagroup.com.tw/ ；Pi 品牌 https://www.meiyagroup.com.tw/brand/raspberry-pi/ | 公開資料可見 02-2898-6280 等（以官網／報價信 sales@meiyagroup.com.tw 為準） | Pi Zero 2 W、Pi 4B／5、相機／週邊 | 頁面寫「售價含稅，隨貨附發票」；Zero 2 有區間標價 |
| Ricelee（萊思禮） | 電商 | https://ricelee.com/ ；Pi https://ricelee.com/raspberry-pi/ | 02-2367-7658（頁面公開）；台北重慶南路三段 143 號 2F | Pi 5／Zero 2 WH／電源／SD | 購物說明：可開二／三聯發票；CC 防護頁可能擋自動抓取 |
| PlayRobot（飆機器人） | 電商／教育 | https://shop.playrobot.com/ ；Pi https://shop.playrobot.com/categories/raspberry-pi | 02-2880-5998；公開信箱 sales@playrobot.com；LINE @playrobot（公開教學／報價頁常見） | Pi Zero 2 W、套件 | Zero 2 W 含針腳頁面標價約 NT$1,020（頁面標價） |
| 翔大模型 | 模型社／電商 | https://www.sdmodel.com.tw/ | 06-2810536；0918-169-709；LINE @sdmodel | Holybro／Cube 週邊、ELRS RX、GPS M10、ESC、類比眼鏡等 | 台南實體；大量 Holybro 商品頁；「總代理」說法**未在 Holybro 公開 dealer 頁雙向證實**→標「經銷／有貨」即可 |
| 酷飛多軸聯盟（zingala） | 模型社／電商 | https://shop.zingala.com/ （RadioMaster、HDZero 等分類） | 0977-248-333；LINE @729jvyax；新北市永和區永和路二段 334 號 | RadioMaster ELRS 遙控器、HDZero BoxPro、部分 VTX | **下單前須 LINE 確認現貨**（賣場明文）；可店取 |
| 天鷹遙控模型 | 模型社／露天 | https://www.ruten.com.tw/store/skyeagle168/ | 0937-630-566；LINE sky72450（露天店公開） | FPV／飛控／零件（含 F405 相關比價線索） | 面交需預約；適合電聯確認 Wing 固定翼款 |
| 向成電子／SparkNavi | 台灣製飛控原廠 | https://www.sparknavi.com/zh/ ；https://www.robotlab.com.tw/zh/ | +886-6-358-6207；ethan@robotlab.com.tw；台南市北區文賢一路 41 號 | SparkNavi Blue、F9P 等 | 台製／NDAA 排紅宣傳；FCC／CE／PSE；**非消費級隨插即用穿越機飛控**，偏研究／工業／專案 |
| 榆閤科技 Yopitek | ALFA 網卡代理電商 | https://yupitek.com/zh-tw/products/alfa/awus036ach/ | +886-2-8732-5338；sales@yupitek.com | ALFA AWUS036ACH（RTL8812AU） | 頁面標晶片 RTL8812AU；Monitor／Injection 標「授權研究用」；**OpenHD 候選，非普通上網卡** |
| ALFA Network 台灣 | 原廠產品頁 | https://www.alfa.com.tw/products/awus036ach_1 | （見官網聯絡） | AWUS036ACH 規格核對 | 用於確認晶片／天線規格 |
| 3DMart 三帝瑪 | 耗材／設備 | https://3dmart.com.tw/ ；eSUN 品牌 https://3dmart.com.tw/products-brand/esun | (02) 2231-6389；client@3dmart.com.tw | eSUN 等線材、設備 | ePLA-LW **是否現貨需進站搜尋確認** |
| 起點設計 Kidendesign | 耗材代理 | https://www.kidendesign.com/polymaker ；商店 https://shop.kidendesign.com/ | （官網／商店聯絡頁） | Polymaker PolyLite PLA 等 | Polymaker 台灣可見入口；LW-PLA 另找 eSUN |
| momo「3D列印基地站」 | 電商賣場 | momo 賣場搜尋「eSUN PLA LW」「3D列印基地站」 | （momo 賣場公開客服） | eSUN PLA-LW 航模線材 | 公開商品頁存在；價格／庫存以當日頁面為準 |
| 學友模型 | 模型社 | http://www.sheyyo.com.tw/ | （站內聯絡） | 碳纖棒／航模材料 | 碳纖規格目錄線索 |
| 露天／蝦皮標 NCC 店 | 電商市集 | 關鍵字搜尋（見零件表） | 各店公開 | 補貨、比價 | **僅作備援**；射頻件優先實體模型社＋發票 |

## 零件核對表

| 零件 | 建議台灣通路 | 公開連結或搜尋關鍵字 | 現貨線索（有／常見／未確認） | 備援料號或替代 | 紅線／注意 |
|---|---|---|---|---|---|
| Pi Zero 2 W／WH | 莓亞；PlayRobot；Ricelee | https://www.meiyagroup.com.tw/product/樹莓派-raspberry-pi-zero-2-wireless/ ；PlayRobot `MCO0205`；Ricelee「Zero 2 WH」 | 有（莓亞頁面區間標價 NT$838–1,038；PlayRobot 約 NT$1,020） | Pico 不適合本機主控 | 選標發票店；WH＝已銲排針 |
| Pi 4B 4GB | 莓亞；Ricelee；OURSTEAM | 莓亞首頁可見 Pi 4B 4GB 頁面標價約 NT$3,998（查詢日） | 有（頁面顯示庫存件數） | Pi 5 4GB | 確認英國製／正貨敘述 |
| Pi 5 4GB | OURSTEAM；莓亞；Ricelee | OURSTEAM RPI119 單板約 NT$4,680；全配 RPI105 約 NT$6,770（頁面標價＋庫存） | 有／常見 | Pi 4B 4GB | 需官方 5V／5A 電源 |
| 官方相機／IMX477 | 莓亞／Ricelee／PlayRobot 搜尋 | 關鍵字：`Raspberry Pi Camera Module 3`、`HQ Camera`、`IMX477` | 未確認（各店型號頁需人工點開） | Module 3（IMX708）作 OpenHD／一般 CSI 備援 | CSI 排線長度與 Zero／Pi5 轉接注意 |
| 電源／SD／CSI | OURSTEAM／Ricelee／莓亞 | 「官方電源」「A2 microSD」「CSI 排線」 | 常見 | 第三方合格電源僅作備援 | Pi 5 勿用不足安培充電器 |
| SpeedyBee F405 **Wing** | 東森／露天／天鷹電聯；酷飛／翔大詢問 | 飛比「SpeedyBee F405 Wing」；官方 https://www.speedybee.com/speedybee-f405-wing-app-fixed-wing-flight-controller/ | 常見（比價約 NT$1,795–3,582）／門市現貨未確認 | Matek F405-WING-V2；SparkNavi Blue（較貴／專案向） | **必須買 Wing 固定翼，勿買 V3/V4/V5 穿越機 stack** |
| Matek F405-WING | 翔大／天鷹詢問 | Matek 原版 EOL；V2：https://www.mateksys.com/?portfolio=f405-wing-v2 | 未確認 | SpeedyBee F405 Wing | 確認「WING」非 H743-Wing 以外誤購 |
| SparkNavi Blue | 向成／SparkNavi | https://www.sparknavi.com/zh/flight-controller/sparknavi-blue/ ；https://www.robotlab.com.tw/zh/products/blue/ | 未確認（需報價） | Holybro Pixhawk 6C Mini（翔大有頁） | 研究／工業取向；價格與交期電聯 |
| Holybro／Cube 週邊 | 翔大 | https://www.sdmodel.com.tw/ （搜尋 Holybro、Pixhawk） | 有（多個商品頁＋標價） | — | 「台灣總代理」未經 Holybro dealer 頁雙向證實→寫「翔大有售」 |
| ELRS RX（RP3／Nano） | 翔大；酷飛 | 翔大 Nano 例：https://www.sdmodel.com.tw/content.php?cn=item&tid=1205 （頁面標價約 NT$350） | 有／常見 | HappyModel EP1／EP2；Radiomaster RP1/RP3 | 確認 2.4G、固件可刷 ELRS |
| RadioMaster ELRS 遙控器 | 酷飛 | https://shop.zingala.com/酷飛多軸聯盟-radiomaster （TX15／Pocket／GX12 等，頁面標價） | 有（須 LINE 確認） | 飛恩模型等其他模型社 | 選內建 ELRS；功率／頻段合法使用 |
| GPS M10＋羅盤 | 翔大 | https://www.sdmodel.com.tw/content.php?cn=item&tid=1369 （Holybro M10，頁面約 NT$2,500） | 有 | Matek M10Q-5883；DTMT M10S（翔大另有頁） | 磁羅盤遠離電調／動力線 |
| LW-PLA（eSUN） | momo 3D列印基地站；3DMart 搜尋 | momo「eSUN PLA LW」；https://3dmart.com.tw/products-brand/esun | 常見／3DMart 是否上架未確認 | Polymaker 輕量線（若有）／一般 PLA+ 試作結構 | 發泡溫度依原廠 TDS |
| PLA+ | 3DMart；起點；momo | 品牌關鍵字 eSUN／Polymaker PolyLite | 常見 | — | 結構件可先 PLA+ |
| 碳纖棒 4–7mm | 學友模型；露天航模材料店 | http://www.sheyyo.com.tw/ ；露天「碳纖維棒 4mm」 | 常見 | 碳管（中空）依結構圖 | 切割粉塵防護 |
| 無刷馬達＋ESC 30–40A | 翔大；學友；天鷹 | 翔大 Hobbywing SkyWalker 40A 例：tid=194 | 有／常見 | 依推進計算 KV／槳 | ESC 連續電流留裕度；注意 BEC 電流供舵機 |
| 9g 數位舵機 | 模型社／露天 | 「9g 數位金屬齒舵機」 | 常見 | 12g 若力矩不足 | 數位／類比勿混用同一匯流假設 |
| 3S／4S LiPo＋XT60 | 翔大／酷飛／合格電池店 | 「航模 LiPo 3S」「XT60」 | 常見 | — | **運輸法規、放電袋、平衡充**；勿郵寄違規 |
| 杜邦／熱縮／線材 | 電子材料行；露天 | 「杜邦線」「熱縮套管」 | 常見 | — | — |
| OpenHD 用 RTL8812AU | 榆閤 ALFA AWUS036ACH；確認版 ASUS USB-AC56 | https://yupitek.com/zh-tw/products/alfa/awus036ach/ ；清單 https://openhdfpv.org/hardware/wifi-adapters/ | ALFA：通路有；ASUS：需確認晶片版號 | ALFA AWUS1900（8814AU）；清單內其他型號 | **不可買普通 WiFi**；高功率／monitor 標研究用；遵守 NCC |
| 類比 5.8G VTX／VRX | 酷飛；翔大天線／配件；亞拓等 | 酷飛有 GEPRC RAD 5.8G 等頁；**高功率款謹慎** | 部分有 | 低功率合法類比套件 | **禁止推薦無 NCC 大功率裸模當消費品**；選有認證／合法功率 |
| HDMI IN FPV 眼鏡 | 酷飛 HDZero BoxPro；翔大 Skyzone | https://shop.zingala.com/ （HDZero BoxPro／+）；翔大 skyzone 04X V2 | 有（酷飛須 LINE；翔大有標價頁） | 其他 HDMI IN 盒式眼鏡 | BoxPro 支援 HDMI／類比等（依原廠）；非隨插即用 OpenHD 時需確認輸入 |
| 飛行搖桿（Thrustmaster／羅技） | 一般電商（momo／PChome／原廠通路） | 「T.Flight Hotas」「Logitech X52」等 | 常見（消費通路） | 遊戲手把僅作模擬器暫代 | 模擬器訓練用；與機載遙控分開採購 |

## OpenHD 網卡特別說明

### 支援清單來源（請每次採購前重對）

- 現行文件：https://openhdfpv.org/hardware/wifi-adapters/  
- 舊 GitBook（標示可能過時）：https://openhd.gitbook.io/open-hd/hardware/wifi-adapters  

**支援晶片（文件自 2.6.3）**：RTL8812AU／8814AU／8811AU、RTL8812BU、RTL8812EU。  
**入門常見推薦**：ASUS USB-AC56（RTL8812AU）、ALFA AWUS036ACH（RTL8812AU，約 500mW 級文件標示）。

### 台灣怎麼買（對清單方法）

1. 打開 OpenHD 清單，記下**確切型號＋晶片**。  
2. 台灣優先：**ALFA AWUS036ACH** → 榆閤 Yopitek 或 ALFA 台灣產品頁核對規格（RTL8812AU、雙 RP-SMA）。  
3. 或搜「ASUS USB-AC56」，**必須核對硬體版號／拆解／FCC 與 WikiDevi**——同名不同晶片常見，版號每個字母都重要（OpenHD 原文警告）。  
4. 收到貨後：在 OpenHD／Linux 確認晶片與 monitor／injection 行為；**不要假設「能上網＝能跑 OpenHD」**。

### 明確警告

- **不可買普通家用 USB WiFi／路由器熱點當主圖傳。**  
- **不以家用 WiFi 熱點充當 OpenHD 鏈路。**  
- 淘寶卡／無認證高功率模組：文件承認有人用，但易過熱、接線鬆脫，且**可能無 NCC／FCC／CE** → 本專案標「研究用／自行負責」，**不作為消費品推薦**。  
- 射頻輸出須遵守台灣法規與場地規定；清單上的 mW 數字≠台灣可合法發射功率。

## 建議 M0 購物車（試作一架）

> 價格：有公開頁標價寫「頁面標價」；否則「草稿估」。區間僅供交接粗排，**下單前重查**。

### 列印結構
| 項目 | 主料 | 備援 | 粗估 |
|---|---|---|---|
| 機體／翼 | eSUN ePLA-LW 1–2 kg | PLA+ 先打結構驗證 | 草稿估 NT$800–2,000；momo／3DMart 頁面為準 |
| 補強 | 碳纖棒 4–6mm 數支 | 碳管 | 草稿估 NT$200–600 |
| 膠／熱縮／線 | CA、熱縮、杜邦 | — | 草稿估 NT$200–400 |

### 動力
| 項目 | 主料 | 備援 | 粗估 |
|---|---|---|---|
| 無刷馬達 | 依設計 KV（模型社） | 同尺寸另一品牌 | 草稿估 NT$400–1,200 |
| ESC 30–40A | Hobbywing SkyWalker 40A 類（翔大有頁） | 40A 固定翼電調 | 頁面／草稿估 NT$350–800 |
| 槳 | 依馬達建議 | 多備 2 副 | 草稿估 NT$100–300 |
| 電池 | 3S 或 4S LiPo（容量依設計） | 同電壓第二顆 | 草稿估 NT$800–2,000 |
| 接頭 | XT60、子彈頭 | — | 草稿估 NT$100–200 |

### 飛控
| 項目 | 主料 | 備援 | 粗估 |
|---|---|---|---|
| 飛控 | **SpeedyBee F405 Wing APP** | Matek F405-WING-V2（未確認貨）；SparkNavi Blue（專案） | 頁面約估 NT$1,800–3,600 |
| GPS＋羅盤 | Holybro M10（翔大頁約 NT$2,500） | Matek M10Q-5883 | 頁面／草稿估 NT$1,200–2,500 |
| 舵機 | 9g 數位 ×4–6 | 12g | 草稿估 NT$600–1,500 |

### 遙控
| 項目 | 主料 | 備援 | 粗估 |
|---|---|---|---|
| 發射機 | RadioMaster 內建 ELRS（酷飛 TX15／Pocket 等） | 其他 EdgeTX+ELRS | 頁面約估 NT$2,900–7,300（型號差大） |
| 接收機 | ELRS Nano／RP3（翔大約 NT$350 起有 Nano 頁） | EP1/EP2 | 頁面／草稿估 NT$350–800 |

### 圖傳（二選一，勿混用當「主＋主」未規劃前）
| 路線 | 主料 | 備援 | 粗估 | 注意 |
|---|---|---|---|---|
| A. OpenHD | Pi＋相機＋**清單內 RTL8812AU×2**（機／地） | ALFA ACH 優先 | Pi+相機草稿估 NT$3,000–8,000；網卡草稿估各 NT$1,500–3,000 | 對清單；研究用標示；非法功率勿用 |
| B. 類比 | 合法功率 5.8G VTX＋VRX／眼鏡 | 低功率入門套 | 草稿估 NT$1,500–5,000 | **無 NCC 大功率裸模不推薦** |

### 顯示
| 項目 | 主料 | 備援 | 粗估 |
|---|---|---|---|
| 頭顯 | HDZero BoxPro（酷飛，頁面曾見約 NT$13,200 級線索）或 Skyzone 含 HDMI／類比輸入 | 純類比眼鏡＋地端螢幕 | 頁面／草稿估 NT$8,000–18,000 |
| 模擬搖桿（可選） | Thrustmaster／羅技 | — | 草稿估 NT$1,500–5,000 |

### 雜項
| 項目 | 主料 | 備援 | 粗估 |
|---|---|---|---|
| 充電器（平衡充） | 航模平衡充＋電源 | — | 草稿估 NT$1,000–3,000 |
| 工具 | 烙鐵、熱風、六角、紮帶 | — | 草稿估 NT$500–2,000 |
| Pi 週邊（若走 OpenHD） | 官方電源、A2 SD、散熱、CSI | Ricelee／OURSTEAM 套件 | 頁面／草稿估 NT$800–2,500 |

**M0 合計粗估（僅一架試作，含頭顯與遙控）：約 NT$25,000–55,000**（視頭顯／OpenHD vs 類比／遙控器級距；含大量草稿估）。不含列印機本體。

## 無法確認／需人工電聯確認的項目

1. **SpeedyBee F405 Wing** 在翔大／酷飛架上是否常備；目前以飛比／東森／露天公開標價為主 → 電聯天鷹、酷飛 LINE、翔大。  
2. **Matek F405-WING-V2** 台灣現貨與代理。  
3. **Holybro「台灣總代理」** 法律／合約地位（公開僅能證實翔大「有售」）。  
4. **IMX477／HQ Camera、Camera Module 3** 各 Pi 店即時庫存與 CSI 轉接件。  
5. **eSUN ePLA-LW** 在 3DMart 是否上架；momo 賣場當日價格與顏色。  
6. **ASUS USB-AC56** 市售版是否仍為 RTL8812AU（版號漂移風險高）。  
7. **類比 VTX 功率與 NCC**：酷飛等高功率商品是否可作「消費品」出貨、標示與發票方式。  
8. **模型新天地** 穩定電商入口與現貨政策。  
9. **ELRS RP3** 與「Nano 100mW 回傳」型號對照（翔大頁為 Nano 類，RP3 需點名詢問）。  
10. **SparkNavi Blue** 報價、交期、開票與零售／專案門檻。

## 來源清單（URL）

- https://www.oursteam.com.tw/  
- https://www.oursteam.com.tw/products.php?category=3  
- https://www.oursteam.com.tw/products.php?subkey=112  
- https://www.meiyagroup.com.tw/  
- https://www.meiyagroup.com.tw/brand/raspberry-pi/  
- https://www.meiyagroup.com.tw/product/樹莓派-raspberry-pi-zero-2-wireless/  
- https://ricelee.com/  
- https://ricelee.com/raspberry-pi/  
- https://ricelee.com/shopping-and-shipping  
- https://shop.playrobot.com/  
- https://shop.playrobot.com/categories/raspberry-pi  
- https://shop.playrobot.com/products/mco0205  
- https://www.sdmodel.com.tw/  
- https://www.sdmodel.com.tw/content.php?cn=about  
- https://www.sdmodel.com.tw/content.php?cn=item&tid=1369  
- https://www.sdmodel.com.tw/content.php?cn=item&tid=1205  
- https://www.sdmodel.com.tw/content.php?cn=item&tid=1188  
- https://www.sdmodel.com.tw/content.php?cn=item&tid=1080  
- https://shop.zingala.com/酷飛多軸聯盟-radiomaster  
- https://shop.zingala.com/酷飛多軸聯盟-hdzero  
- https://www.ruten.com.tw/store/skyeagle168/  
- https://www.sparknavi.com/zh/  
- https://www.sparknavi.com/zh/flight-controller/sparknavi-blue/  
- https://www.sparknavi.com/zh/contact/  
- https://www.robotlab.com.tw/zh/contact/  
- https://www.robotlab.com.tw/zh/products/blue/  
- https://openhdfpv.org/hardware/wifi-adapters/  
- https://openhd.gitbook.io/open-hd/hardware/wifi-adapters  
- https://yupitek.com/zh-tw/products/alfa/awus036ach/  
- https://www.alfa.com.tw/products/awus036ach_1  
- https://www.speedybee.com/speedybee-f405-wing-app-fixed-wing-flight-controller/  
- https://www.mateksys.com/?portfolio=f405-wing-v2  
- https://www.mateksys.com/?portfolio=f405-wing  
- https://feebee.com.tw/s/speedybee%20f405/  
- https://3dmart.com.tw/  
- https://3dmart.com.tw/products-brand/esun  
- https://www.kidendesign.com/polymaker  
- https://shop.kidendesign.com/products/polymaker-polylite-pla  
- https://www.esun3d.com/epla-lw-product/  
- https://holybro.com/products/m10-gps  
- http://www.sheyyo.com.tw/  

---

*本文件供「開源 VR FPV 3D 列印遙控飛機」專案交接採購主表使用。價格與庫存以 2026-09-24 公開頁為準，下單前請重核並遵守台灣無線電與無人機相關法規。*
