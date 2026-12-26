#!/usr/bin/env bash
# prism 全量迁移的残留统计（每批验收用）。
# 用法： bash tools/prism_audit.sh [目录，默认 lib]
# 只看「页面层」还剩多少 Material 痕迹，不必追求归零到 0 个 import：
# 允许 material_ui 只作路由/主题/工具类兜底。
ROOT="${1:-lib}"
printf '%-34s %8s %8s %8s %8s %8s\n' dir mat_files ListTile Scaffold AppBar Switch
for d in "$ROOT"/pages/*/ "$ROOT"/common/ "$ROOT"/plugin/; do
  [ -d "$d" ] || continue
  mat=$(grep -rl 'package:material_ui/material_ui.dart' "$d" 2>/dev/null | wc -l | tr -d ' ')
  lt=$(grep -rhoE '(^|[^.A-Za-z])ListTile\(' "$d" 2>/dev/null | wc -l | tr -d ' ')
  sc=$(grep -rhoE '(^|[^.A-Za-z])Scaffold\(' "$d" 2>/dev/null | wc -l | tr -d ' ')
  ab=$(grep -rhoE '(^|[^.A-Za-z])AppBar\(' "$d" 2>/dev/null | wc -l | tr -d ' ')
  sw=$(grep -rhoE '(^|[^.A-Za-z])Switch\(' "$d" 2>/dev/null | wc -l | tr -d ' ')
  if [ "$mat" != "0" ] || [ "$lt" != "0" ]; then
    printf '%-34s %8s %8s %8s %8s %8s\n' "$d" "$mat" "$lt" "$sc" "$ab" "$sw"
  fi
done
echo '--- 合计 ---'
echo "material_ui 文件: $(grep -rl 'package:material_ui/material_ui.dart' "$ROOT" 2>/dev/null | wc -l)"
echo "ListTile(: $(grep -rhoE '(^|[^.A-Za-z])ListTile\(' "$ROOT" 2>/dev/null | wc -l)"
echo "Switch(: $(grep -rhoE '(^|[^.A-Za-z])Switch\(' "$ROOT" 2>/dev/null | wc -l)"
echo "Slider(: $(grep -rhoE '(^|[^.A-Za-z])Slider\(' "$ROOT" 2>/dev/null | wc -l)"
