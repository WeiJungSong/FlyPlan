X-40 v5.32-HDZero 工具程式（在電腦或機上的 Pi 用 Python 3 執行）

x40_v5_32_param_check.py        檢查飛控參數檔。v5.32 改了鋼線直徑與重量的檢查，其他和 v5.28 相同。
  python3 x40_v5_32_param_check.py x40_v5_32_HDZero_arduplane_baseline.param x40s27.lua x40_pi_stall_logger_v5_28.py x40_ground_telemetry_v5_28.py x40_rc_airframe_v5_32_HDZero_parametric.scad
  x40s27.lua 在 x40_v5_28_HDZero_radio.zip 的 SCRIPTS/FUNCTIONS 裡。
x40_v5_32_mass_cg.py          由實際秤重算出電池位置與泡棉長度。重量填在 x40_v5_32_HDZero_mass_budget.csv 的 weighed_g 欄。
  python3 x40_v5_32_mass_cg.py x40_v5_32_HDZero_mass_budget.csv
x40_ground_telemetry_v5_28.py   地面站的語音與圍欄警告。先執行 --selftest。
x40_pi_stall_logger_v5_28.py    機上 Pi 的失速記錄。先執行 --selftest。
