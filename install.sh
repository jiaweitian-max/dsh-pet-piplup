#!/usr/bin/env bash
# Piplup · dsh-pet 宠物包一键安装脚本（macOS / Linux）
# 只复制本包文件到 ~/.dsh/dsh-pet/pet/，不修改 dsh-pet 引擎代码、不改动其它宠物的配置。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PET_SRC="$SCRIPT_DIR/pet"

if [ -n "${DSH_HOME:-}" ]; then
  DEFAULT_TARGET="$DSH_HOME/dsh-pet/pet"
else
  DEFAULT_TARGET="$HOME/.dsh/dsh-pet/pet"
fi

TARGET_DIR="$DEFAULT_TARGET"
FORCE=0
DRY_RUN=0

usage() {
  cat <<'EOF'
用法: ./install.sh [选项]

选项:
  --pet-dir <路径>  指定目标 pet 目录（默认 ~/.dsh/dsh-pet/pet 或 $DSH_HOME/dsh-pet/pet）
  --force           若已存在同名包则覆盖（覆盖前自动把旧 Piplup-config.jsonc 备份为带时间戳的 .bak）
  --dry-run         只预检文件与路径，不实际写入
  -h, --help        显示本帮助
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --pet-dir)
      [ $# -ge 2 ] || { echo "错误：--pet-dir 需要一个路径参数" >&2; exit 2; }
      TARGET_DIR="$2"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "错误：未知参数 $1" >&2; usage >&2; exit 2 ;;
  esac
done

for f in "Piplup-config.jsonc" "Piplup-avatar.png" "Piplup-character.png"; do
  if [ ! -f "$PET_SRC/$f" ]; then
    echo "错误：缺少文件 $PET_SRC/$f" >&2
    exit 1
  fi
done
if [ ! -d "$PET_SRC/Piplup-animation" ]; then
  echo "错误：缺少动画目录 $PET_SRC/Piplup-animation" >&2
  exit 1
fi
COUNT="$(find "$PET_SRC/Piplup-animation" -maxdepth 1 -type f -name '*.webm' | wc -l | tr -d ' ')"
if [ "$COUNT" -ne 10 ]; then
  echo "错误：期望 10 个 .webm 动画，实际找到 $COUNT 个" >&2
  exit 1
fi

echo "源目录：   $PET_SRC"
echo "目标目录： $TARGET_DIR"
echo "动画数量： $COUNT 个 WebM（透明通道）"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "[dry-run] 预检通过，未写入任何文件。"
  exit 0
fi

mkdir -p "$TARGET_DIR"

if [ -f "$TARGET_DIR/Piplup-config.jsonc" ]; then
  if [ "$FORCE" -ne 1 ]; then
    echo "错误：目标目录已存在 Piplup-config.jsonc。" >&2
    echo "如需覆盖更新，请加 --force 重新运行（旧配置会自动备份）。" >&2
    exit 1
  fi
  TS="$(date +%Y%m%d-%H%M%S)"
  cp "$TARGET_DIR/Piplup-config.jsonc" "$TARGET_DIR/Piplup-config.jsonc.bak.$TS"
  echo "已备份旧配置：Piplup-config.jsonc.bak.$TS"
fi

cp "$PET_SRC/Piplup-config.jsonc" "$TARGET_DIR/Piplup-config.jsonc"
cp "$PET_SRC/Piplup-avatar.png" "$TARGET_DIR/Piplup-avatar.png"
cp "$PET_SRC/Piplup-character.png" "$TARGET_DIR/Piplup-character.png"
mkdir -p "$TARGET_DIR/Piplup-animation"
cp "$PET_SRC/Piplup-animation/"*.webm "$TARGET_DIR/Piplup-animation/"

cat <<'EOF'

✅ Piplup 宠物包安装完成！

接下来两步即可启用：
  1. 在现有桌宠上右键 →「重载配置」（或禁用再启用 dsh-pet 插件）。
  2. 打开 设置 → 桌宠配置 → 顶部「种类」切换到「Piplup (1)」，确认「显示位置」为「仅桌面」并点「保存」。
     · 如果桌面上同时出现了其他宠物，把对应种类里的「显示位置」改成「都不显示」并保存即可（不会删除配置）。
EOF
