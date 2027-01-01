<div align="center">
  <img src="docs/assets/readme/icon.png" width="118" alt="looongseek icon" />
  <h1>looongseek</h1>
  <p>装进口袋里的个人 AI 助手 —— 基于 <a href="https://github.com/ccch1mneyyy/dsh-Go">dsh-Go</a> 的个人化 Android 版本</p>
  <p>
    <img alt="Android 8.0+" src="https://img.shields.io/badge/Android-8.0%2B-3DDC84?logo=android&logoColor=white">
    <img alt="arm64-v8a" src="https://img.shields.io/badge/ABI-arm64--v8-4B8BBE">
    <img alt="Flutter 3.47.7" src="https://img.shields.io/badge/Flutter-3.47.7-02569B?logo=flutter&logoColor=white">
    <img alt="AGPL-3.0" src="https://img.shields.io/badge/license-AGPL--3.0-blue">
    <a href="https://github.com/sakiiLUO/looongseek/releases/latest"><img alt="latest release" src="https://img.shields.io/github/v/release/sakiiLUO/looongseek?display_name=tag&color=blue"></a>
  </p>
</div>

---

## 简介

**looongseek** 是一个 Android 应用：它把 [DeepSeek Harness](https://github.com/deepseek-ai)（DSH）引擎、模型接入和本机工具链装进手机——对话、调用工具、执行代码与命令、操作文件、连接远程主机、安装插件，都在本机完成。

项目基于 [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go)（AGPL-3.0）改造，**沿用它的全部能力**，并在上面做了一套自己的品牌与个人化功能：

- **自有视觉** — 应用图标四套配色（Mist / Night / Frost / Ink）、Android 13 主题图标与通知小图标（四角星 + 点）、桌宠 `looong`、求 Star 贴纸、活动指示器、品牌字标
- **生日信与视频** — 首次启动呈现一封手写信；信可重读，视频只播一次
- **可演化的人格** — 由真实聊天记录蒸馏出的说话风格，常驻系统提示；可在设置里切换作用域，并能在对话中持续补充新习惯
- **Liquid Glass 材质系统** — 半透明玻璃 + 背景模糊 + 镜面高光 / 斜向流光 / 内侧反光 / 色散微光;深浅两套配方与完整降级([规范](docs/liquid-glass.md))
- **完整的上游能力** — 多模型对话、插件与创意工坊、SSH / 远程、Skydive 后台屏与手机操控、六语界面

> **改编声明**：looongseek 改编自 [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go)（AGPL-3.0），与原作者及上游项目没有隶属关系。
> 应用界面中的上游名称已换成 looongseek；上游名称仅出现在本文件、应用内「关于」（原作者）、LICENSE / NOTICE / CHANGES 等署名与许可证文本中。

## 特性

| 模块 | 说明 |
|---|---|
| 对话 | 本机运行 DSH 引擎，支持工具调用、代码执行、文件读写、多会话 |
| 人格 | 由聊天记录蒸馏；设置 › 个性化 可切换「每段对话都生效 / 只在伙伴小屋 / 关闭」，支持对话中自我训练 |
| 生日信 | 首次启动一次性呈现；日期是第一次打开那天；设置 › 关于 可重读 |
| 祝福视频 | 内嵌播放，播完自动销毁，不重复消耗 |
| 桌宠 | 自制角色，6 个姿势 + 拖拽摆动，随对话状态变化 |
| 手机操控 | Skydive 后台屏、无障碍 / Shizuku / ADB 通道；Shizuku 起不来时会说明原因并给出自连 ADB 的出路 |
| 远程与插件 | SSH / 中继远程、原生插件协议、插件市场、创意工坊 |
| 多语言 | 简体中文、English、Español、日本語、한국어、Русский |

## 预览

<p align="center">
  <img src="docs/assets/liquid-glass/light.png" width="260" alt="Liquid Glass 浅色" />
  &nbsp;
  <img src="docs/assets/liquid-glass/dark.png" width="260" alt="Liquid Glass 深色" />
  <br/>
  <sub>Liquid Glass 3.1 —— 浅色 / 深色材质：Glass Light · Medium · Strong（<a href="docs/liquid-glass.md">设计规范</a>）</sub>
</p>

<p align="center">
  <img src="docs/assets/liquid-glass/screens-mist.png" width="820" alt="聊天 / 设置 / 抽屉 的真实渲染" />
  <br/>
  <sub>真实界面渲染：聊天、设置、抽屉（浅色 / 深色）</sub>
</p>

<p align="center">
  <img src="docs/assets/readme/looong.png" width="170" alt="桌宠 looong" />
  <br/>
  <sub>桌宠 <b>looong</b> —— 6 个姿势，随对话状态切换，可以拖着晃</sub>
</p>

## 下载与安装

|  |  |
|---|---|
| 最新版本 | [v3.1.0](https://github.com/sakiiLUO/looongseek/releases/latest) |
| 安装包 | [looongseek-3.1.0-arm64.apk](https://github.com/sakiiLUO/looongseek/releases/download/v3.1.0/looongseek-3.1.0-arm64.apk)（约 294 MB） |
| 系统要求 | Android 8.0（API 26）及以上，arm64-v8a |
| SHA-256 | `2f1297348a110ae9896d1e8d648e442882559d1d24900cd1d62a36fa5079e48e` |
| 签名证书 | `CN=looongseek` · SHA-256 `C2:AA:17:26:27:E7:BD:7A:05:87:CE:5C:EA:F3:8F:F3:BC:D8:4B:6A:8A:00:A6:80:CC:CF:55:5D:F1:84:E7:29` |
| 校验文件 | 同一 Release 内的 `SHA256SUMS` 与 `update.json` |

1. 从 [Releases](https://github.com/sakiiLUO/looongseek/releases) 下载 APK 安装。
2. 首次启动按引导配置模型服务的 API Key。
3. 开始对话。

> 覆盖安装请使用**同一签名**的安装包；更换签名只能卸载重装，会清掉应用数据。
> **应用内更新**：从 2.3.4 起，「检查更新」读取本仓库 Releases 的 `update.json`，可以直接下载新版本（同一签名可覆盖安装）。更早的版本请手动下载 APK 覆盖安装一次。

## 从源码构建

### 环境

| 组件 | 版本 |
|---|---|
| Flutter | 3.47.7（stable） |
| JDK | 17 |
| Android SDK | platform 36、build-tools 37.0.0 |
| Android NDK | 28.2.13676358 |
| Shell | Git Bash（Windows）或 macOS / Linux |

### 准备引擎运行时

`runtime/out/arm64-v8a/`（rootfs 与 proot 等原生库，约 190 MB）**不入库**，构建前需要自己准备，二选一：

1. **从官方 APK 提取（免 Linux）** — 取 dsh-Go v2.3.3 的 `dsh-go-2.3.3-arm64.apk`：
   - `assets/runtime/*` → `runtime/out/arm64-v8a/assets/runtime/`
   - `lib/arm64-v8a/{libproot.so,libproot-loader.so,libtalloc.so,libandroid-shmem.so}` → `runtime/out/arm64-v8a/jniLibs/arm64-v8a/`
2. **自行构建** — 按上游 [docs/release.md](docs/release.md) 运行 `runtime/build-runtime.sh arm64-v8a`。

准备完可先用 `python3 tooling/check_runtime_bundle.py arm64` 校验。

### 构建与检查

```bash
cd app
flutter pub get
flutter analyze
flutter test

cd ..
./tooling/build-apk.sh --no-companion --build-name 3.1.0
# 产物：app/build/app/outputs/flutter-apk/app-arm64-release.apk
```

- `--no-companion`：不打包上游的伴侣角色包（本 fork 未分发该素材）；不加该参数时脚本会要求提供 `DSH_COMPANION_PACK`。
- Windows 上的 Kotlin 增量缓存兼容项写在 `app/android/gradle.properties`（`kotlin.incremental=false` 等），其他平台可按需删掉。
- 详细的改动说明与版本线见 [CHANGES-looongseek.md](CHANGES-looongseek.md)。

### 文案与素材

| 内容 | 来源 | 生成方式 |
|---|---|---|
| 界面文案（6 语） | `app/lib/l10n/parts/*_zh.arb`、`*_en.arb` 等 | `python3 app/tool/l10n_merge.py` |
| 应用图标 | `docs/assets/readme/icon.png`（原图 `logo/applogo.png`，本地） | `tooling/art/make_icons_v2.py` |
| 桌宠 looong | `app/assets/pets/looong/` | `tooling/art/make_pet_pack.py` |
| 活动指示器 | `app/assets/whale/spark_*.png` + `whale.json` | `tooling/art/make_indicator.py` |
| 品牌字标 | `app/assets/brand/*.svg` | `tooling/art/make_brand.py` → `app/tool/make_brand_mark.py` |

生成脚本在 `tooling/art/`，需要 Python 3 与 Pillow（`pip install pillow`）。例如：

```bash
python tooling/art/make_icons_v2.py docs/assets/readme/icon.png app/android/app/src/main/res
python tooling/art/make_indicator.py app/assets/whale
python tooling/art/make_brand.py app/assets/brand
```

## 目录结构

```text
app/                Flutter 客户端
  lib/ui/           界面（生日信、设置、手机操控、伴侣…）
  lib/state/        状态与设置（人格作用域、生日状态）
  lib/update/       更新检查与下载
  lib/companion/    伴侣系统（来自上游）
  android/          Android 原生层（Kotlin：运行时、手机操控、AGENTS.md 人格注入）
  assets/           图标、桌宠、生日信视频、指示器帧、品牌 SVG
packages/          dsh_client / dsh_remote / dsh_tavern 等 Dart 包
runtime/           DSH 引擎补丁、运行时脚本与测试（out/ 不入库）
persona/           人格蒸馏记录（脱敏）与隐私说明
tooling/           构建、校验、发布脚本
docs/              架构、发布、设计文档（沿用上游）
```

## 与上游的关系

| 项 | 说明 |
|---|---|
| 基线 | [`ccch1mneyyy/dsh-Go`](https://github.com/ccch1mneyyy/dsh-Go) · v2.3.3 · `9a2c6fe1` |
| 名称使用 | 产品名、图标、标语与界面文案均为 looongseek 自有；上游名称仅作来源署名（依据 AGPL-3.0 及商标的指示性使用） |
| 许可证 | 沿用上游 **AGPL-3.0**，见 [LICENSE](LICENSE) |
| 改动记录 | [CHANGES-looongseek.md](CHANGES-looongseek.md) |
| 声明 | [NOTICE-looongseek.md](NOTICE-looongseek.md) |

- 本仓库的提交历史是一条压缩提交（squash），不包含上游的提交历史；上游 remote 保留为 `upstream`。
- 上游更新以「三方合并」方式合入：以 `0cf6efa`（v1.1.0）为共同基线，逐文件 `git merge-file`，冲突按「上游新内容 + 重新贴回 looongseek 定制」处理，步骤与脚本见 [CHANGES-looongseek.md](CHANGES-looongseek.md)。
- 与上游的主要差异：品牌与素材、生日信与视频、人格注入与作用域设置、Android Shell 的 Shizuku 失败提示、应用内更新源（指向本仓库）。

## 已知限制

- **桌宠 pack 仍是旧结构**：上游 2.3.3 新增的 `hitBoxes / idlePool / tiers / roam / sleep` 等字段尚未补齐，新增的桌宠动作不会出现（回退到 `idle`）。
- **「只在伙伴小屋生效」是提示层约束**：上游把伴侣人格拆到了多处调用，这一作用域仍通过人格段落里的一句说明来实现。
- `app/test/pets` 中依赖新 pack 几何与动作的用例、以及本机缺少字体的 golden 用例尚未全部通过。

## 隐私

- 模型 API Key 与对话数据保存在本机。
- 人格来自真实聊天记录：**原始导出不入库**，`persona/` 下只有脱敏后的抽样与说明（手机号、邮箱、证件号、第三人姓名均已替换），规则见 [persona/PRIVACY.md](persona/PRIVACY.md)，脚本见 [tooling/redact_chat.py](tooling/redact_chat.py)。
- 本仓库为公开仓库，其中包含**生日信正文**（`app/lib/ui/birthday/birthday_letter.dart`，含收件人姓名）与**祝福视频**（`app/assets/birthday/wish.mp4`）。若你不希望这些内容公开，请 fork 后替换为占位内容，或直接把改动移出公开仓库。

## 许可证

本项目沿用上游的 **[AGPL-3.0](LICENSE)** 许可证。上游版权归 `ccch1mneyyy` 及 contributors 所有；本 fork 的修改同样以 AGPL-3.0 发布，修改说明见 [CHANGES-looongseek.md](CHANGES-looongseek.md)。
第三方组件、字体与图标来源见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 致谢

- [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) 与作者 `ccch1mneyyy`
- [DeepSeek Harness](https://github.com/deepseek-ai)
- 上游文档中列出的所有开源组件与贡献者

---

本应用基于 DSH 构建，**不是 DeepSeek 官方产品**。
