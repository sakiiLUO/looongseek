# looongseek

> 基于 [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) 改造的生日礼物应用。
> 一个能陪你说话的手机 AI：有自己的人格，会记得你说过的话，也能当正常工具用。

<p align="center">
  <img src="docs/assets/readme-hero-looongseek.png" alt="looongseek" width="70%">
</p>

## 这是什么

looongseek 是一个 Android 应用（Flutter + 本机 DSH 引擎），它原本是 dsh-Go。这一份是在其基础上做的**个人改造版**：

- **换了一整套自己的形象**：应用图标、桌宠、贴纸、活动指示器、品牌字标，全部自制；上游的 DSH 品牌与吉祥物素材已移除
- **第一次打开会收到一封信**，附一段视频；信可以反复读，视频只能看一次
- **内置一个人格**：由真实聊天记录蒸馏，可全局生效，也可只在小屋里生效
- **可以当正常软件长期用**：完整的对话、工具、插件、手机操控能力都保留

## 功能

| 模块 | 说明 |
|---|---|
| 对话 | 本机跑 DSH 引擎，支持工具调用、代码执行、文件操作 |
| 人格 | 由聊天记录蒸馏；设置里可切换「全局 / 仅小屋 / 关闭」，支持对话中自我训练 |
| 生日信 | 首启一次性呈现，日期是第一次打开那天；设置 › 关于 可重读 |
| 祝福视频 | 内嵌播放，播完自动销毁 |
| 桌宠 | 自制角色，6 个姿势 + 拖拽摆动，状态随对话变化 |
| 远程 | 可连 SSH 主机或中继，手机上遥控电脑 |
| 插件 | 原生插件协议、插件市场、创意工坊 |

## 安装

从 [Releases](../../releases) 下载 `looongseek-<版本>-arm64.apk` 直接安装。

- 需要 Android 8.0（API 26）以上，arm64 设备
- 首次启动会引导配置模型密钥
- **覆盖安装请保持使用同一签名**；换了签名只能卸载重装（会清数据）

## 和上游的关系

| 项 | 说明 |
|---|---|
| 基线 | `ccch1mneyyy/dsh-Go` @ `0cf6efa` |
| 许可 | 沿用上游的 AGPL-3.0，见 [LICENSE](LICENSE) |
| 改动 | 见 [CHANGES-looongseek.md](CHANGES-looongseek.md) |
| 说明 | 见 [NOTICE-looongseek.md](NOTICE-looongseek.md) |

上游 remote 保留为 `upstream`，需要跟随时 `git fetch upstream` 再合并。

## 开发

```bash
# 环境：Flutter 3.47.7、JDK 17、Android SDK（NDK 28.2）、Git Bash
cd app
flutter pub get
flutter analyze
flutter test

# 出包（Git Bash）
./tooling/build-apk.sh --build-name 1.0.2
```

构建前需要 `runtime/out/arm64-v8a/`（引擎运行时产物）。它可以从官方 APK 里解出来，做法见 `CHANGES-looongseek.md`，不需要 Linux 机器。

文案改动走 `app/lib/l10n/parts/*.arb` + `python3 app/tool/l10n_merge.py`；
图标、桌宠、指示器、字标分别由 `tools/make_icons_v2.py`、`tools/make_pet_pack.py`、`tools/make_indicator.py`、`tools/make_brand.py` 生成。

## 致谢

- 上游 [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) 与 [DeepSeek Harness](https://github.com/deepseek-ai)
- 前端组件、字体、图标与运行时组件的来源见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)

---

本应用基于 DSH 构建，不是 DeepSeek 官方产品。
