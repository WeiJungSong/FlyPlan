#!/bin/bash
# X40Sim532 4.1 還原工具（2026-12-30 版）
# 把 Drive「v5.32 iOS 原生模擬器 4.1」資料夾下載的檔案放在同一個資料夾，在終端機執行：
#     cd 那個資料夾
#     bash X40Sim532_v41_restore.sh
# 大檔不論是完整一個檔，或切成 .001、.002……都可以。會先核對 SHA-256，再組出完整專案。不會覆蓋已經存在的資料夾。
set -e
cd "$(dirname "$0")"
OUT="${1:-X40Sim532_v41}"
if [ -e "$OUT" ]; then echo "已經有 ${OUT}，沒有動它。請先改名，或執行：bash $(basename "$0") 新名稱"; exit 1; fi
SUMS="$(cat <<'EOF'
2c97bbfe77344cbee27c50110427648dffe54726e2fa117f8861489907b0f61e  X40Sim532_v41_source_1_app.zip
5dd00df3d0b93794915d73249b1ad527b039baf6b69f9e57497a5537791f530e  X40Sim532_source_2_firmware.zip
19b04244ceecf92b4e12ab54fec400ec207a469a06b925cf1f7a9463f32cdaec  X40Sim532_v41_data_aircraft.tar.xz
aef65ffe56e6e6d14683f06a0b7c49af275d3decf2827186a8d6fda05d2c543e  X40Sim532_data_shared.tar.xz
4e9b540161cd1a8487bd05dbfea858b81b0dc1485a10803ddebd97b6a52478db  X40Sim532_data_sanchong.tar.xz
c71937a4611ed45ad2c832534a619ebd611ffe86746229655a318ade53dcfc60  X40Sim532_data_houcunyan.tar.xz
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
for n in X40Sim532_v41_source_1_app.zip X40Sim532_source_2_firmware.zip; do unzip -q "$(find . -type f -name "$n" | head -n 1)" -d "$OUT"; done
for a in v41_data_aircraft data_shared data_sanchong data_houcunyan; do emit "X40Sim532_$a.tar.xz" | tar -xJf - -C "$OUT"; echo "  $a 完成"; done
n="$(find "$OUT" -type f | wc -l | tr -d ' ')"
if [ "$n" != "1963" ]; then echo "檔案數是 ${n}，應該是 1963。"; exit 1; fi
echo "完成：${OUT}（${n} 個檔案）。用 Xcode 開啟 ${OUT}/X40Sim.xcodeproj，在 Signing & Capabilities 確認你的 Team。"
