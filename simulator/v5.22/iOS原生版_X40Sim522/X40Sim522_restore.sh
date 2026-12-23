#!/bin/bash
# X40Sim522 還原工具（2026-12-23 版）
# 把 Drive「模擬器」資料夾下載的檔案放在同一個資料夾，在終端機執行：
#     cd 那個資料夾
#     bash X40Sim522_restore.sh
# 它會檢查每個檔案的 SHA-256，再組出完整的 X40Sim522 專案。不會覆蓋已經存在的 X40Sim522 資料夾。
set -e
cd "$(dirname "$0")"
OUT="${1:-X40Sim522}"
if [ -e "$OUT" ]; then echo "已經有 ${OUT}，沒有動它。請先改名，或執行：bash $(basename "$0") 新名稱"; exit 1; fi
SUMS="$(cat <<'EOF'
d48647eb8f1072365120a097f4fddda58499433c3ccb6e5e609bfc6a9001c4ad  X40Sim522_source_1_app.zip
66e661df1ff213d18ea1d7fdace90f32ced9067bc66fbd74cbc4c1f49cff907b  X40Sim522_source_2_firmware.zip
131bada296ea6fb6966158e76e1e07e67e3f3e19d21ad58214de250a3c29095b  X40Sim522_data_houcunyan.tar.xz.001
578efed5e468c6246a930ac1e74ae4d8f671c55251106f9ea72eda47ecb9e581  X40Sim522_data_houcunyan.tar.xz.002
48290e225aae2ea7eb969f2ce528b915bbb7cacf17bae632dd1f52136b9cf731  X40Sim522_data_houcunyan.tar.xz.003
f189b05f9065b743e2c0941b239ab45e2213a9903a8207c19652ab964a6fd25f  X40Sim522_data_houcunyan.tar.xz.004
31b8816c3c7125ec19d58b59fad15aec67c3135bac37dc146a961b5cffbb0857  X40Sim522_data_houcunyan.tar.xz.005
b989fa43d3e36030927f8d787ed1e048f8adebeea35475d8b8d2a983cd378369  X40Sim522_data_houcunyan.tar.xz.006
c785e1d976923a62b80777a816251e267aab168c65d7cf7474ed88d9e56d8c90  X40Sim522_data_houcunyan.tar.xz.007
5b9a5a82fc5d81d1e9c26c6a6b291753d2d476fc41c1f7eb80cdfd64a3e069a8  X40Sim522_data_houcunyan.tar.xz.008
3e46f5942cde1b6f3854134ea6aed40b1918506af91c71e6d947e0096e0e04f8  X40Sim522_data_sanchong.tar.xz.001
6a536b0ae037bd940e0f79655603784f85edfa4b46e8888c92e0e09700c36d6e  X40Sim522_data_sanchong.tar.xz.002
72587260bd444402787b0e576aa3b907e647a9592ff5cc715a63e389bd065145  X40Sim522_data_sanchong.tar.xz.003
5506e290889363ac9a6d8e4fa4fd6c11a28bf04dd4d1a0724930e838d8325eb2  X40Sim522_data_sanchong.tar.xz.004
d8e11fc9eb71cc422e6713959255f9d45828de51c94ca75ec9c5becd09387131  X40Sim522_data_sanchong.tar.xz.005
6bb59bbf4c7afa0ed1abc2086715d2cd0935cd8f9e92651599b78c03ba0d65ad  X40Sim522_data_sanchong.tar.xz.006
9f6435bed508077c7a75434b011bba4b099a152c5470da0630c390267bf1b19b  X40Sim522_data_sanchong.tar.xz.007
07eb75a47db5f5a80733f669292e54d51781b91a895f0f956eb0c21e9471647a  X40Sim522_data_sanchong.tar.xz.008
4998fe681356beb415d0d691a55da0998db49878a62661bb5f0c3340d073c014  X40Sim522_data_shared.tar.xz.001
87cbd3e69c312ae2b30fc9f769a325ff8824bcefe9710f158404c80a90101ee1  X40Sim522_data_shared.tar.xz.002
224776c0e0dbe786f80c3349131bfcdd997fbdeff1fb55ef2de11e59cce53950  X40Sim522_data_shared.tar.xz.003
6038e91715cee675bc4e14af791b1bd48c04d38fcd85243fd0fcde78b1f803d6  X40Sim522_data_shared.tar.xz.004
0405aad462136cb4637e997095623953b07fa409a48c2201b7c92a78d61e8581  X40Sim522_data_shared.tar.xz.005
29f5f46d92a5ce71751d3769f79430dc6d85440ad4813d2e1d61e76e196cbb5b  X40Sim522_data_shared.tar.xz.006
71acc4b2b6dc79a0fea29e3da5ae91d4463977e95538f864c865aeace4f27120  X40Sim522_data_shared.tar.xz.007
EOF
)"
bad=0
while read -r want name; do
  f="$(find . -type f -name "$name" | head -n 1)"
  if [ -z "$f" ]; then echo "缺少：${name}"; bad=1; continue; fi
  got="$(shasum -a 256 "$f" | cut -d ' ' -f 1)"
  if [ "$got" != "$want" ]; then echo "內容不符，請重新下載：${name}"; bad=1; fi
done <<< "$SUMS"
if [ $bad -ne 0 ]; then echo "沒有開始還原。"; exit 1; fi
echo "檔案檢查完成，開始還原。"
mkdir -p "$OUT"
for n in X40Sim522_source_1_app.zip X40Sim522_source_2_firmware.zip; do
  unzip -q "$(find . -type f -name "$n" | head -n 1)" -d "$OUT"
done
for a in shared sanchong houcunyan; do
  while read -r want name; do
    case "$name" in X40Sim522_data_$a.tar.xz.*) cat "$(find . -type f -name "$name" | head -n 1)";; esac
  done <<< "$SUMS" | tar -xJf - -C "$OUT"
  echo "  $a 完成"
done
n="$(find "$OUT" -type f | wc -l | tr -d ' ')"
if [ "$n" != "1866" ]; then echo "檔案數是 ${n}，應該是 1866。"; exit 1; fi
echo "完成：${OUT}（${n} 個檔案）。用 Xcode 開啟 ${OUT}/X40Sim.xcodeproj，在 Signing & Capabilities 選你的 Team。"
