#!/usr/bin/env python3
"""离线校验 Piplup 宠物包完整性（仅使用 Python 标准库，无需第三方依赖）。"""
from __future__ import annotations

import json
import sys
from pathlib import Path


def check_animations_valid(a: dict) -> list[str]:
    errs: list[str] = []
    if not isinstance(a, dict):
        return ["animations 必须是对象"]
    for key in ("idle", "turn", "drag", "clicks"):
        if not isinstance(a.get(key), list):
            errs.append(f"animations.{key} 必须是数组")
    moves = a.get("moves")
    if not isinstance(moves, dict) or not isinstance(moves.get("default"), dict) or not isinstance(moves.get("actions"), list):
        errs.append("animations.moves 结构不完整（需要 default 对象与 actions 数组）")
    if not isinstance(a.get("categories"), list):
        errs.append("animations.categories 必须是数组")
    ev = a.get("events")
    if not isinstance(ev, dict) or not ev:
        errs.append("animations.events 必须是非空对象")
    else:
        for name, pool in ev.items():
            if not isinstance(pool, list) or len(pool) == 0:
                errs.append(f"animations.events.{name} 必须是非空数组（dsh-pet 校验要求）")
        if not isinstance(ev.get("balance"), list) or not ev["balance"]:
            errs.append("events.balance 不能为空")
    if "sleep" in a and (not isinstance(a["sleep"], list) or not a["sleep"]):
        errs.append("animations.sleep 写了就必须是非空数组")
    return errs


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    pet_dir = root / "pet"
    cfg_path = pet_dir / "Piplup-config.jsonc"
    errs: list[str] = []

    try:
        cfg = json.loads(cfg_path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"[FAIL] 配置文件解析失败：{exc}")
        return 1

    anims = cfg.get("animations", {})
    errs.extend(check_animations_valid(anims))
    ws = anims.get("categories") or []
    for i, cat in enumerate(ws):
        if not isinstance(cat.get("actions"), list) or not cat["actions"]:
            errs.append(f"categories[{i}] 的 actions 不能为空")

    names: set[str] = set()
    for k in ("idle", "turn", "drag", "clicks", "impacts"):
        names.update(anims.get(k) or [])
    for m in (anims.get("moves") or {}).get("actions") or []:
        names.add(m["name"] if isinstance(m, dict) else m)
    for cat in anims.get("categories") or []:
        names.update(cat.get("actions") or [])
    for pool in (anims.get("events") or {}).values():
        for slot in pool:
            if isinstance(slot, str):
                names.add(slot)
            elif isinstance(slot, list):
                names.update(slot)
    for s in anims.get("sleep") or []:
        for seg in ("start", "loop", "end"):
            names.update(s.get(seg) or [])

    anim_dir = pet_dir / "Piplup-animation"
    webms = sorted(p for p in anim_dir.glob("*.webm") if p.is_file()) if anim_dir.is_dir() else []
    stems = {p.stem for p in webms}

    missing = sorted(names - stems)
    if missing:
        errs.append(f"配置引用了不存在的动画文件：{missing}")
    unreferenced = sorted(stems - names)
    if unreferenced:
        errs.append(f"存在未被配置引用的 WebM 文件：{unreferenced}")

    for p in webms:
        data = p.read_bytes()
        if len(data) < 1024 or data[:4] != b"\x1a\x45\xdf\xa3":
            errs.append(f"{p.name} 不是有效的 WebM/EBML 文件")
        # WebM/Matroska EBML AlphaMode 元素 ID 为 0x53C0（字节 53 C0），取值 1 表示含 Alpha 层
        tag = data.find(b"\x53\xc0")
        if tag < 0 or tag + 4 > len(data) or data[tag + 3] != 1:
            errs.append(f"{p.name} 缺少 AlphaMode=1 的 EBML 标记（透明通道）")

    for extra in ("Piplup-avatar.png", "Piplup-character.png"):
        p = pet_dir / extra
        if not p.is_file() or not p.read_bytes().startswith(b"\x89PNG\r\n\x1a\n"):
            errs.append(f"{extra} 缺失或不是有效 PNG")

    if errs:
        print("❌ 校验未通过：")
        for e in errs:
            print(f"  - {e}")
        return 1

    print(f"✅ 校验通过：{len(webms)} 个透明 WebM，{len(names)} 个动画名全部被正确引用且零冗余。")
    print(f"   workStatus 六档映射：{anims['events']['workStatus']}")
    print(f"   待机：{anims['idle']}；小动作分类：{[c['actions'] for c in ws]}；权重：{cfg.get('animationWeights')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
