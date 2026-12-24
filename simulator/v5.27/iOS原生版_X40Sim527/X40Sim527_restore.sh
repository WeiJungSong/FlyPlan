#!/bin/bash
# X40Sim527 還原工具（2026-12-25 版）
# 把 Drive「v5.27 iOS 原生模擬器」資料夾下載的檔案放在同一個資料夾，在終端機執行：
#     cd 那個資料夾
#     bash X40Sim527_restore.sh
# 大檔不論是完整一個檔，或切成 .001、.002……都可以。會先核對 SHA-256，再組出完整專案。不會覆蓋已經存在的 X40Sim527 資料夾。
set -e
cd "$(dirname "$0")"
OUT="${1:-X40Sim527}"
if [ -e "$OUT" ]; then echo "已經有 ${OUT}，沒有動它。請先改名，或執行：bash $(basename "$0") 新名稱"; exit 1; fi
SUMS="$(cat <<'EOF'
956bf45cbbbfdbf2777668958096f87d0365e6fcbd424d4108da8f7ea4195dd4  X40Sim527_source_1_app.zip
2e36e82f5d04d9adda7fc2dbc7d5b387ec31cf67a33d0b56c402a5061ddaf84c  X40Sim527_source_2_firmware.zip
e4bc65d5ac13c806fb838a6cc09dcb57614be09c74af53faf59803bb747e0c33  X40Sim527_data_aircraft.tar.xz
3599153ca443e36d44be519a13033ea05ce2810511807bb5040f6bcc8d10bd5c  X40Sim527_data_shared.tar.xz
d3a8ec0ade00ec62e228856344d07fb966c645e854b701cf1c71848c59611477  X40Sim527_data_sanchong.tar.xz
904170062a21efd327f681de00e6eda949fa4e23202f0ee63a37dd18a2d9c5c6  X40Sim527_data_houcunyan.tar.xz
EOF
)"
emit() { # 完整檔優先，否則依序接起各分割檔
  local f; f="$(find . -type f -name "$1" | head -n 1)"
  if [ -n "$f" ]; then cat "$f"; else find . -type f -name "$1.[0-9][0-9][0-9]" | awk -F/ '{print $NF "\t" $0}' | sort -u -k1,1 | cut -f 2- | while IFS= read -r p; do cat "$p"; done; fi
}
bad=0
while read -r want name; do
  if [ -z "$(find . -type f \( -name "$name" -o -name "$name.[0-9][0-9][0-9]" \) | head -n 1)" ]; then echo "缺少：${name}"; bad=1; continue; fi
  got="$(emit "$name" | shasum -a 256 | cut -d ' ' -f 1)"
  if [ "$got" != "$want" ]; then echo "內容不符或缺分割檔，請重新下載：${name}"; bad=1; fi
done <<< "$SUMS"
if [ $bad -ne 0 ]; then echo "沒有開始還原。"; exit 1; fi
echo "檔案檢查完成，開始還原。"
mkdir -p "$OUT"
for n in X40Sim527_source_1_app.zip X40Sim527_source_2_firmware.zip; do unzip -q "$(find . -type f -name "$n" | head -n 1)" -d "$OUT"; done
for a in aircraft shared sanchong houcunyan; do emit "X40Sim527_data_$a.tar.xz" | tar -xJf - -C "$OUT"; echo "  $a 完成"; done
n="$(find "$OUT" -type f | wc -l | tr -d ' ')"
if [ "$n" != "1943" ]; then echo "檔案數是 ${n}，應該是 1943。"; exit 1; fi
echo "完成：${OUT}（${n} 個檔案）。用 Xcode 開啟 ${OUT}/X40Sim.xcodeproj，在 Signing & Capabilities 確認你的 Team。"
