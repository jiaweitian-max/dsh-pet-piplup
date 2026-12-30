# 波加曼 Piplup · dsh-pet 宠物包

![dsh-pet](https://img.shields.io/badge/dsh--pet-0.4.14%2B-1f6feb)
![动画](https://img.shields.io/badge/%E5%8A%A8%E7%94%BB-10%20%E6%94%AF%20WebM-ffcb05)
![透明通道](https://img.shields.io/badge/%E9%80%9A%E9%81%93-VP9%20Alpha-4ea3ff)
![平台](https://img.shields.io/badge/%E5%B9%B3%E5%8F%B0-Windows%20%7C%20macOS%20%7C%20Linux-2da44e)
![脚本协议](https://img.shields.io/badge/%E8%84%9A%E6%9C%AC-MIT-blue)

<p align="center">
  <img src="preview/cover.png" width="100%" alt="波加曼 Piplup 动作预览横幅">
</p>

给开源透明桌宠 **[PC2005-cloud/dsh-pet](https://github.com/PC2005-cloud/dsh-pet)** 制作的**波加曼（Piplup）** 角色宠物包。包含 10 支作者自制的透明通道 WebM 动画，与插件的工作状态机（`workStatus`）、拖拽交互和空闲随机链绑定。**纯配置文件 + 素材包，不修改引擎任何代码**，解压安装即可在设置页切换选用。

<p align="center">
  <a href="https://github.com/jerrytian98-max/dsh-pet-piplup/releases/latest"><b>⬇️ 下载最新版 Release</b></a> ·
  <a href="#install">快速安装</a> ·
  <a href="#mapping">状态映射</a> ·
  <a href="#customize">个性化</a> ·
  <a href="#faq">常见问题</a> ·
  <a href="NOTICE.md">版权与致谢</a>
</p>

---

## 📦 规格一览

| 项目 | 说明 |
| :--- | :--- |
| 角色形象 | 宝可梦 · 波加曼（Piplup）——非官方自制动作整理 |
| 动画规模 | **10 支**透明动画：9 个场景状态/事件动作 + 1 个空闲随机小动作池（含 2 支小动作） |
| 素材格式 | VP9-alpha `.webm`（带 `alpha_mode: 1` 透明通道、无音轨），**原片逐字节收录、未二次重编码** |
| 画布尺寸 | 保留作者原片画布（多数为 `266×200`，呼吸与鞠躬为 `200×200`，特写 `ahem` 为 `498×498`，思考为 `356×200`） |
| 兼容版本 | 在 **`dsh-pet 0.4.14`** 上实测通过；遵循 `pet/<名>-config.jsonc` + `pet/<名>-animation/` 文件宠物包规范 |
| 支持平台 | Windows / macOS / Linux（与 `dsh-pet` 一致） |
| 运行行为 | 默认开启工作状态联动（`workStatusEnabled: true`）；默认关闭自动碎碎念、余额轮询；不自动走动或转身；不进睡眠锁死 |

---

## 🎬 动作预览与状态绑定

<a id="mapping"></a>

以下 GIF 全部直接从本包 WebM 用 `libvpx-vp9` 解码生成，所见即所得：

<table>
  <tr>
    <td align="center"><img src="preview/states/breath.gif" width="220" alt="breath"><br><b>breath</b> · 待机呼吸<br><sub><code>animations.idle</code>（默认状态）</sub></td>
    <td align="center"><img src="preview/states/thinking.gif" width="220" alt="thinking"><br><b>thinking</b> · 思考<br><sub><code>workStatus</code> → <code>thinking</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="preview/states/working.gif" width="220" alt="working"><br><b>working</b> · 电脑桌前工作<br><sub><code>workStatus</code> → <code>working</code></sub></td>
    <td align="center"><img src="preview/states/tidy.gif" width="220" alt="tidy"><br><b>tidy</b> · 整理结果<br><sub><code>workStatus</code> → <code>result</code></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="preview/states/thankyou.gif" width="220" alt="thank you"><br><b>thank you</b> · 鞠躬行礼<br><sub><code>workStatus</code> → <code>waiting</code>（等待确认）</sub></td>
    <td align="center"><img src="preview/states/ahem.gif" width="220" alt="ahem"><br><b>ahem</b> · 咳嗽卖萌<br><sub><code>workStatus</code> → <code>success</code>（完成）</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="preview/states/error.gif" width="220" alt="error"><br><b>error</b> · 出错眩晕<br><sub><code>workStatus</code> → <code>error</code></sub></td>
    <td align="center"><img src="preview/states/drag.gif" width="220" alt="drag"><br><b>drag</b> · 拖拽互动<br><sub><code>animations.drag</code>（拖拽触发）</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="preview/states/doze.gif" width="220" alt="doze"><br><b>doze</b> · 打盹小动作<br><sub><code>categories.小动作</code>（随机池 1）</sub></td>
    <td align="center"><img src="preview/states/sleep.gif" width="220" alt="sleep"><br><b>sleep</b> · 趴睡小动作<br><sub><code>categories.小动作</code>（随机池 2）</sub></td>
  </tr>
</table>

### 完整映射表

| 插件状态 / 场景 | 配置字段 | 绑定动画 | 触发表现 |
| :--- | :--- | :--- | :--- |
| **默认待机（无事发生）** | `animations.idle` | `piplup-breath` | 呼吸待机。空闲链每次抽选有 **99%** 概率继续播它 |
| **随机小动作** | `animations.categories` → `小动作` | `piplup-doze`、`piplup-sleep` | 每次抽选有 **1%** 概率进入小动作池（两支各约 0.5%），播一遍后回到待机随机链；**不会进入插件的睡眠状态锁** |
| **思考** `thinking` | `events.workStatus[0]` | `piplup-thinking` | 模型思考阶段循环播放，离开该状态自动切走 |
| **工作** `working` | `events.workStatus[1]` | `piplup-working` | 工具执行 / 敲电脑阶段循环播放 |
| **整理结果** `result` | `events.workStatus[2]` | `piplup-tidy` | 结果整理阶段循环播放（配气泡文案「整理一下波～」） |
| **等待确认** `waiting` | `events.workStatus[3]` | `piplup-thankyou`（`thank you`） | 等待确认阶段循环鞠躬（配气泡文案「等你确认波～」） |
| **任务成功** `success` | `events.workStatus[4]` | `piplup-ahem` | 成功时播放一遍 `Ahem!` 特写，随后回到待机随机链 |
| **任务出错** `error` | `events.workStatus[5]` | `piplup-error` | 出错时播放一遍，随后回到待机随机链 |
| **鼠标拖拽** | `animations.drag` | `piplup-drag` | 按住宠物拖动超过阈值时播放；`fixedEnabled: true` 不会禁用拖拽 |

> [!NOTE]
> **为什么 `events.balance` 和 `events.whisper` 里填的是其他动作名？**
> 在 `dsh-pet 0.4.14` 中，`animations.events` 下的**每个数组都必须非空**，否则整份 `animations` 会被判为非法并回退默认配置。由于本包默认关闭了余额与自动碎碎念（`balanceEnabled: false`、`whisperEnabled: false`），这两个池子平时不会触发；这里填入真实存在的动作名只是为了满足非空校验。同时特意**不把 `piplup-breath` 放进 `events`**——一旦放进 `events`，待机呼吸就会被 `isEventAnim()` 识别为事件动画，播完后跳过随机小动作链，`doze` / `sleep` 就抽不到了。同理 `piplup-doze` / `piplup-sleep` 只放在 `categories` 中，保证播完干净地回到随机链。
>
> **未配置的项**：素材中没有独立的点击回应（`clicks`）与入睡/唤醒三段（`sleep`），因此未做硬凑绑定（单击宠物仍有挤压反馈和音效；`categories` 和 `workStatus` 里的动作可在右键「动作」菜单中手动点播）。

---

<a id="install"></a>

## 🚀 快速安装

**前置要求**：已安装 [PC2005-cloud/dsh-pet](https://github.com/PC2005-cloud/dsh-pet)（DeepSeek Harness 插件市场搜索 `dsh-pet` 安装，或 `dsh plugin add dsh-pet`）。

### 方式一：下载 Release 一键安装（推荐）

1. 到 **[Releases 页面](https://github.com/jerrytian98-max/dsh-pet-piplup/releases/latest)** 下载 `dsh-pet-piplup-v1.0.0.zip` 并**完整解压**（不要直接在压缩软件预览里双击脚本）。
2. 运行对应平台的安装脚本：

**Windows（PowerShell）：**
```powershell
# 在解压目录打开 PowerShell 运行；若系统限制脚本执行，加 -ExecutionPolicy Bypass 单次放行：
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1

# 预检模式（只看路径与文件完整性，不写入）：
.\install.ps1 -DryRun

# 覆盖已安装过的旧版本（会自动备份旧 Piplup-config.jsonc 为 .bak）：
.\install.ps1 -Force
```

**macOS / Linux（终端）：**
```bash
chmod +x install.sh
./install.sh

# 预检模式：./install.sh --dry-run
# 覆盖旧版并自动备份：./install.sh --force
```

### 方式二：git clone 后安装

```bash
git clone https://github.com/jerrytian98-max/dsh-pet-piplup.git
cd dsh-pet-piplup
# Windows 用 install.ps1；macOS / Linux 运行：
chmod +x install.sh && ./install.sh
```

### 方式三：纯手动复制（通用，零脚本）

把本仓库 **`pet/` 目录里的 4 项内容**直接复制到 `dsh-pet` 的 `pet/` 目录：

- `Piplup-config.jsonc`
- `Piplup-avatar.png`
- `Piplup-character.png`
- `Piplup-animation/`（内含 10 个 `.webm`）

| 系统 | 目标目录 |
| :--- | :--- |
| Windows | `%USERPROFILE%\.dsh\dsh-pet\pet\`（例如 `C:\Users\<你>\.dsh\dsh-pet\pet\`） |
| macOS | `~/.dsh/dsh-pet/pet/`（即 `/Users/<你>/.dsh/dsh-pet/pet/`） |
| Linux | `~/.dsh/dsh-pet/pet/` |
| 自定义 `DSH_HOME` | `$DSH_HOME/dsh-pet/pet/` |

复制完成后的目录结构应该是这样（注意：`Piplup-config.jsonc` 必须**直接**位于 `pet/` 下，不能再多套一层文件夹）：

```text
~/.dsh/dsh-pet/pet/
├── Piplup-config.jsonc
├── Piplup-avatar.png
├── Piplup-character.png
├── Piplup-animation/
│   ├── piplup-breath.webm
│   ├── piplup-thinking.webm
│   ├── piplup-working.webm
│   ├── piplup-tidy.webm
│   ├── piplup-thankyou.webm
│   ├── piplup-ahem.webm
│   ├── piplup-error.webm
│   ├── piplup-doze.webm
│   ├── piplup-sleep.webm
│   └── piplup-drag.webm
└── ...（你原有的其它宠物文件原样保留，不受影响）
```

---

## 🐾 启用与切换

1. **让插件扫描到新包**：在桌面上现有宠物身上**右键 →「重载配置」**（会重启桌面悬浮窗加载最新配置，不需要重启整个 DSH）；或者把 `dsh-pet` 插件禁用再启用。
2. **打开设置选择它**：打开 **设置 → 桌宠配置** → 顶部「种类」里会出现 **`Piplup (1)`**（或在「显示位置」下拉确认本包当前为 **仅桌面**）→ 点击 **保存**。
3. **如果同时出现了多只宠物**（例如默认女仆或别的宠物包也在桌面）：
   - 到「种类」里选中另一个种类（如 `内置 (1)`），把它的 **显示位置** 设为 **都不显示（`none`）**，点 **保存** 即可。
   - 之后想换回去时，把它的显示位置改回 **仅桌面** 并保存即可，配置不会丢失。
   - 每只宠物也可以独立设置大小（默认 `200` px）、角落位置与偏移。

---

<a id="customize"></a>

## ⚙️ 个性化配置

所有配置都在 `~/.dsh/dsh-pet/pet/Piplup-config.jsonc` 里，改完后在桌宠上**右键 →「重载配置」**即可生效：

| 想改什么 | 字段与说明 |
| :--- | :--- |
| 调整大小 / 位置 | `pets[0].size`（默认 200）、`pets[0].position.corner`（`top-left` / `top-right` / `bottom-left` / `bottom-right`）、`marginX` / `marginY` |
| 调整随机小动作频率 | 改 `animationWeights.idle`：`99` = **1% 概率**抽小动作（默认）；`95` = **5%**；`90` = **10%**；`100` = **100% 呼吸待机、完全无随机小动作**。`turn` 与 `move` 保持 `0` 即可防止自主走动 |
| 更换状态绑定动作 | 编辑 `animations.events.workStatus` 的 6 个槽位，顺序固定为 `[thinking, working, result, waiting, success, error]`；可以填单个字符串，或填字符串数组让该状态随机轮换多支动作 |
| 修改气泡文案 | `workStatusTexts` 对应上述 6 个档位的随机文案组，也可把 `workStatusEnabled` 设为 `false` 关闭整个工作状态联动 |
| 开启碎碎念 / 人设 | `pets[0].whisperEnabled` 改为 `true`，并在 `whisperPrompt` 里写你喜欢的人设（开启后 `events.whisper` 里的动作会在说话气泡出现时联动播放） |
| 开启余额动画 | `pets[0].balanceEnabled` 改为 `true`。注意 `events.balance` 为 **6 个档位**（按余额百分比 0–20% … 100% 映射），本包已预填 6 个槽位，可按喜好替换对应动画名 |

---

## ✅ 完整性自检与卸载

### 离线自检

本仓库自带零依赖自检脚本（只需 Python 3 标准库），验证配置合法性、WebM 文件头与透明通道标记、引用动画名与文件一一对应：

```bash
python3 tools/verify_pack.py
```

### 卸载

- **Windows**：在解压目录运行 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1`
- **macOS / Linux**：运行 `./uninstall.sh`
- **手动卸载**：只删除 `pet/` 下的 `Piplup-config.jsonc`、`Piplup-avatar.png`、`Piplup-character.png` 和整个 `Piplup-animation/` 目录，然后右键宠物 →「重载配置」。

卸载脚本只清理本包专属命名空间的文件（`.bak` 备份会保留），不会删除其它宠物的任何配置或动画。

---

## 📁 目录结构

```text
dsh-pet-piplup/
├── README.md                     # 项目说明与状态映射文档
├── LICENSE                       # 脚本与配置说明 MIT 协议（含素材版权范围说明）
├── NOTICE.md                     # 角色 IP 归属、非官方同人声明与致谢
├── install.sh / install.ps1      # macOS·Linux / Windows 一键安装（含预检与覆盖备份）
├── uninstall.sh / uninstall.ps1  # 安全卸载脚本（只删本包文件）
├── tools/
│   └── verify_pack.py            # 离线完整性自检脚本（纯标准库）
├── preview/                      # README 展示素材（封面横幅 + 10 张 WebM 直转动图 GIF）
│   ├── cover.png               # 封面横幅
│   └── states/                 # 10 张状态动图 GIF（breath / thinking / working / tidy / thankyou / ahem / error / doze / sleep / drag）
└── pet/                          # 标准 dsh-pet Pet Pack 目录（可直接复制）
    ├── Piplup-config.jsonc       # 宠物配置：状态映射、小动作池、权重与气泡文案
    ├── Piplup-avatar.png         # 设置页与对话列表头像
    ├── Piplup-character.png      # 角色立绘
    └── Piplup-animation/         # 10 支透明通道 VP9 WebM 原片
```

---

<a id="faq"></a>

## ❓ 常见问题

**Q1：装完后在「桌宠配置」的「种类」里看不到 `Piplup (1)`？**
- 先确认文件路径是 `~/.dsh/dsh-pet/pet/Piplup-config.jsonc` 和 `~/.dsh/dsh-pet/pet/Piplup-animation/*.webm`（不是 `pet/Piplup-桌宠包/Piplup-config.jsonc` 这种多套了一层的结构）。
- 在现有桌宠上**右键 →「重载配置」**（或重启 DSH），再重新打开一次「设置 → 桌宠配置」窗口刷新列表。
- 运行 `python3 tools/verify_pack.py` 检查包文件是否齐全。

**Q2：右键「重载配置」后动画没变化？**
- 确认当前桌面显示的确实是 `Piplup` 种类：在「设置 → 桌宠配置 → 种类」切到 `Piplup (1)`，检查它的「显示位置」是不是 **仅桌面**（若是 **都不显示**，桌面上就不会显示它）。

**Q3：为什么 `ahem`（成功）出现时画面感觉比呼吸待机大？**
- `piplup-ahem.webm` 本身是一支 `498×498` 的特写镜头素材（带 `Ahem!` 字样），而待机 `piplup-breath` 是 `200×200` 画布。为了保留作者原片每一像素与透明边缘，本包没有强行重编码缩放，画面尺寸变化属于原片镜头语言设计。如果你希望所有状态在屏幕上的像素尺寸严格一致，可以自行用 `ffmpeg -c:v libvpx-vp9 -auto-alt-ref 0 -pix_fmt yuva420p` 做统一缩放重编码。

**Q4：会把原版「蓝色大肥鱼」女仆删掉吗？**
- 完全不会。本包使用独立命名空间 `Piplup-*` 存放在 `pet/` 子目录里，与插件内置 `main` 配置、其它宠物包完全隔离。两者可同时多开，也可随时通过「显示位置」切换。

---

## 📄 版权与致谢

- **角色形象**：波加曼（Piplup）及《宝可梦》（Pokémon）相关角色与名称的知识产权归 **Nintendo、Creatures Inc.、GAME FREAK inc.、The Pokémon Company（宝可梦公司）** 所有。本仓库为**非官方同人作品**，仅供个人桌面宠物娱乐与学习交流，**请勿商用**。
- **动画素材**：由 [@jerrytian98-max](https://github.com/jerrytian98-max) 制作并整理的 10 段透明通道 WebM。
- **桌宠引擎**：运行引擎与 Pet Pack 配置规范来自开源项目 **[PC2005-cloud/dsh-pet](https://github.com/PC2005-cloud/dsh-pet)**（MIT License）。
- **代码与脚本许可**：仓库内的安装/卸载与校验脚本采用 MIT 协议；动画与图像素材受上述角色版权约束，详见 [NOTICE.md](NOTICE.md)。
