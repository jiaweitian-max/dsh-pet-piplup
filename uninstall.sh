#!/usr/bin/env bash
# Piplup · dsh-pet 宠物包卸载脚本（仅删除本包文件，不影响其它宠物）
set -euo pipefail

if [ -n "${DSH_HOME:-}" ]; then
  TARGET_DIR="$DSH_HOME/dsh-pet/pet"
else
  TARGET_DIR="$HOME/.dsh/dsh-pet/pet"
fi

YES=0
while [ $# -gt 0 ]; do
  case "$1" in
    --pet-dir)
      [ $# -ge 2 ] || { echo "错误：--pet-dir 需要一个路径参数" >&2; exit 2; }
      TARGET_DIR="$2"; shift 2 ;;
    -y|--yes) YES=1; shift ;;
    *) echo "未知参数：$1" >&2; exit 2 ;;
  esac
done

echo "将从 $TARGET_DIR 删除本包专属文件："
echo "  - Piplup-config.jsonc / Piplup-avatar.png / Piplup-character.png"
echo "  - Piplup-animation/"
echo "（.bak 备份与其它宠物文件保留）"

if [ "$YES" -ne 1 ]; then
  printf "确认卸载请输入 yes: "
  read -r ans
  [ "$ans" = "yes" ] || { echo "已取消。"; exit 0; }
fi

rm -f "$TARGET_DIR/Piplup-config.jsonc" "$TARGET_DIR/Piplup-avatar.png" "$TARGET_DIR/Piplup-character.png"
if [ -d "$TARGET_DIR/Piplup-animation" ]; then
  rm -rf "$TARGET_DIR/Piplup-animation"
fi
echo "✅ 卸载完成。在桌宠上右键 →「重载配置」即可刷新。"
