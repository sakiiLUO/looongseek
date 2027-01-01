<div align="center">
  <img src="docs/assets/readme/icon.png" width="118" alt="looongseek icon" />
  <h1>looongseek</h1>
  <p>A personal AI assistant in your pocket — a customised Android build of <a href="https://github.com/ccch1mneyyy/dsh-Go">dsh-Go</a></p>
  <p>
    <img alt="Android 8.0+" src="https://img.shields.io/badge/Android-8.0%2B-3DDC84?logo=android&logoColor=white">
    <img alt="arm64-v8a" src="https://img.shields.io/badge/ABI-arm64--v8-4B8BBE">
    <img alt="Flutter 3.47.7" src="https://img.shields.io/badge/Flutter-3.47.7-02569B?logo=flutter&logoColor=white">
    <img alt="AGPL-3.0" src="https://img.shields.io/badge/license-AGPL--3.0-blue">
    <a href="https://github.com/sakiiLUO/looongseek/releases/latest"><img alt="latest release" src="https://img.shields.io/github/v/release/sakiiLUO/looongseek?display_name=tag&color=blue"></a>
  </p>
</div>

---

## Overview

**looongseek** is an Android app that puts the [DeepSeek Harness](https://github.com/deepseek-ai) (DSH) engine and its local toolchain into a phone: conversations, tool calls, code and shell execution, file editing, remote hosts and plugins — all running on the device.

It is a customised build of [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) (AGPL-3.0). Everything upstream does is kept; on top of that it adds its own branding and a few personal features:

- **Its own visual identity** — four icon palettes (Mist / Night / Frost / Ink), an Android 13 themed icon and notification glyph (a four-point sparkle and a dot), the `looong` desktop pet, a star sticker, activity indicators and a wordmark
- **A birthday letter and a video** — shown on first launch; the letter can be re-read, the video only plays once
- **An evolving persona** — a speaking style distilled from real chat logs, always present in the system prompt, switchable in Settings and updatable through conversation
- **Liquid Glass material system** — translucent glass, backdrop blur, specular bloom, diagonal sheen, inner rim and colour caustics; light and dark recipes with full fallbacks ([spec](docs/liquid-glass.md), Chinese)
- **All upstream capabilities** — multi-provider chat, plugins and workshop, SSH / remote, Skydive background screen and phone control, six UI languages

> **Attribution**: looongseek is adapted from [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) (AGPL-3.0) and is not affiliated with its author or upstream project.
> The upstream name has been replaced with looongseek in the app's own interface; it appears only in this file, the in-app About page (original author), and LICENSE / NOTICE / CHANGES.

## Features

| Module | What it does |
|---|---|
| Chat | DSH engine on-device: tool calls, code execution, file access, multiple sessions |
| Persona | Distilled from chat logs; Settings › Personalization switches scope (everywhere / companion room only / off); self-trains in conversation |
| Birthday letter | One-time first-launch page, dated the day it was first opened; Settings › About lets you read it again |
| Birthday video | Plays inline and is disposed once finished |
| Desktop pet | Hand-drawn character, six poses and a drag swing, reacts to conversation state |
| Phone control | Skydive background screen; accessibility / Shizuku / ADB channels; explains Shizuku failures and offers the self-connected ADB route |
| Remote & plugins | SSH / relay remote hosts, native plugin protocol, plugin market and workshop |
| Locales | 简体中文, English, Español, 日本語, 한국어, Русский |

## Preview

<p align="center">
  <img src="docs/assets/liquid-glass/light.png" width="260" alt="Liquid Glass light" />
  &nbsp;
  <img src="docs/assets/liquid-glass/dark.png" width="260" alt="Liquid Glass dark" />
  <br/>
  <sub>Liquid Glass 3.1 — light / dark materials: Glass Light · Medium · Strong (<a href="docs/liquid-glass.md">spec</a>, Chinese)</sub>
</p>

<p align="center">
  <img src="docs/assets/liquid-glass/screens-mist.png" width="820" alt="real screens: chat, settings, drawer" />
  <br/>
  <sub>Real screens: chat, settings and drawer (light / dark)</sub>
</p>

<p align="center">
  <img src="docs/assets/readme/looong.png" width="170" alt="the looong desktop pet" />
  <br/>
  <sub><b>looong</b> — six poses, reacts to the conversation, swing it by its ear</sub>
</p>

## Download and install

|  |  |
|---|---|
| Latest version | [v3.1.0](https://github.com/sakiiLUO/looongseek/releases/latest) |
| APK | [looongseek-3.1.0-arm64.apk](https://github.com/sakiiLUO/looongseek/releases/download/v3.1.0/looongseek-3.1.0-arm64.apk) (~294 MB) |
| Requirements | Android 8.0 (API 26)+, arm64-v8a |
| SHA-256 | `2f1297348a110ae9896d1e8d648e442882559d1d24900cd1d62a36fa5079e48e` |
| Signing certificate | `CN=looongseek` · SHA-256 `C2:AA:17:26:27:E7:BD:7A:05:87:CE:5C:EA:F3:8F:F3:BC:D8:4B:6A:8A:00:A6:80:CC:CF:55:5D:F1:84:E7:29` |
| Checksums | `SHA256SUMS` and `update.json` in the same release |

1. Download the APK from [Releases](https://github.com/sakiiLUO/looongseek/releases) and install it.
2. Follow the first-run setup to add a model provider's API key.
3. Start chatting.

> Overwrite-installing requires an APK signed with the **same key**; a different key means uninstalling (and losing app data).
> **In-app updates**: since 2.3.4 the updater reads `update.json` from this repository's Releases and can install new versions directly. Earlier builds should install 3.0.0 manually once.

## Build from source

### Requirements

| Component | Version |
|---|---|
| Flutter | 3.47.7 (stable) |
| JDK | 17 |
| Android SDK | platform 36, build-tools 37.0.0 |
| Android NDK | 28.2.13676358 |
| Shell | Git Bash (Windows) or macOS / Linux |

### Prepare the engine runtime

`runtime/out/arm64-v8a/` (rootfs and the proot native libraries, ~190 MB) is **not** in the repository. Pick one:

1. **Extract it from the official APK (no Linux needed)** — take dsh-Go v2.3.3's `dsh-go-2.3.3-arm64.apk`:
   - `assets/runtime/*` → `runtime/out/arm64-v8a/assets/runtime/`
   - `lib/arm64-v8a/{libproot.so,libproot-loader.so,libtalloc.so,libandroid-shmem.so}` → `runtime/out/arm64-v8a/jniLibs/arm64-v8a/`
2. **Build it** — follow upstream [docs/release.md](docs/release.md): `runtime/build-runtime.sh arm64-v8a`.

You can validate the result with `python3 tooling/check_runtime_bundle.py arm64`.

### Build and check

```bash
cd app
flutter pub get
flutter analyze
flutter test

cd ..
./tooling/build-apk.sh --no-companion --build-name 3.1.0
# output: app/build/app/outputs/flutter-apk/app-arm64-release.apk
```

- `--no-companion` skips upstream's licensed companion character pack, which this fork does not redistribute; without it the script asks for `DSH_COMPANION_PACK`.
- Windows-specific Kotlin-cache workarounds live in `app/android/gradle.properties` (`kotlin.incremental=false`, etc.); drop them on other platforms if you like.
- The change log and version history: [CHANGES-looongseek.md](CHANGES-looongseek.md) (Chinese).

### Copy and artwork

| What | Source | Generator |
|---|---|---|
| UI strings (6 locales) | `app/lib/l10n/parts/*_zh.arb`, `*_en.arb`, … | `python3 app/tool/l10n_merge.py` |
| App icons | `docs/assets/readme/icon.png` (original `logo/applogo.png`, local) | `tooling/art/make_icons_v2.py` |
| Pet looong | `app/assets/pets/looong/` | `tooling/art/make_pet_pack.py` |
| Activity indicators | `app/assets/whale/spark_*.png` + `whale.json` | `tooling/art/make_indicator.py` |
| Wordmark | `app/assets/brand/*.svg` | `tooling/art/make_brand.py` → `app/tool/make_brand_mark.py` |

Generators live in `tooling/art/` and need Python 3 with Pillow (`pip install pillow`). For example:

```bash
python tooling/art/make_icons_v2.py docs/assets/readme/icon.png app/android/app/src/main/res
python tooling/art/make_indicator.py app/assets/whale
python tooling/art/make_brand.py app/assets/brand
```

## Repository layout

```text
app/                Flutter client
  lib/ui/           screens (birthday letter, settings, phone control, companion …)
  lib/state/        state and prefs (persona scope, birthday state)
  lib/update/       update check and download
  lib/companion/    companion system (from upstream)
  android/          Android layer (Kotlin: runtime, phone control, AGENTS.md persona injection)
  assets/           icons, pet, birthday video, indicator frames, brand SVGs
packages/          dsh_client / dsh_remote / dsh_tavern Dart packages
runtime/           DSH engine patches, runtime scripts and tests (out/ not tracked)
persona/           redacted persona distillation notes and privacy policy
tooling/           build, check and release scripts
docs/              architecture, release and design docs (from upstream)
```

## Relationship to upstream

|  |  |
|---|---|
| Base | [`ccch1mneyyy/dsh-Go`](https://github.com/ccch1mneyyy/dsh-Go) · v2.3.3 · `9a2c6fe1` |
| Name use | Product name, icon, slogan and UI copy are looongseek's own; the upstream name is kept only as source attribution (AGPL-3.0 and nominative use) |
| License | **AGPL-3.0**, inherited from upstream — [LICENSE](LICENSE) |
| Changes | [CHANGES-looongseek.md](CHANGES-looongseek.md) (Chinese) |
| Notice | [NOTICE-looongseek.md](NOTICE-looongseek.md) |

- This repository is a single squashed commit; it carries no upstream commit history. `upstream` remains configured as a remote for syncing.
- Upstream updates are merged three-way: `0cf6efa` (v1.1.0) as the common base, per-file `git merge-file`, conflicts resolved as "upstream content + looongseek customisations re-applied". Details and scripts: [CHANGES-looongseek.md](CHANGES-looongseek.md).
- Main differences from upstream: branding and artwork, the birthday letter and video, persona injection and its scope setting, the Android Shell Shizuku failure guidance, and the update source (this repository).

## Known limitations

- **The pet pack still uses the old schema**: upstream 2.3.3's `hitBoxes / idlePool / tiers / roam / sleep` fields are not filled in yet, so newly added pet animations do not play (they fall back to `idle`).
- **"Companion room only" is enforced by prompt instruction**: upstream splits companion persona assembly across several call sites, so this scope is currently a sentence inside the persona block.
- Parts of `app/test/pets` (which expect the new pack geometry and animations) and font-dependent golden tests do not pass yet.

## Privacy

- Model API keys and conversations stay on the device.
- The persona is distilled from real chat logs: the **raw export is never committed**; `persona/` holds only a redacted sample and notes (phone numbers, emails, ID numbers and third-party names replaced). Rules: [persona/PRIVACY.md](persona/PRIVACY.md); script: [tooling/redact_chat.py](tooling/redact_chat.py).
- This is a public repository, and it contains **the birthday letter text** (`app/lib/ui/birthday/birthday_letter.dart`, including the recipient's name) and **the birthday video** (`app/assets/birthday/wish.mp4`). If you would rather not have them public, fork and replace those two files with placeholders.

## License

**[AGPL-3.0](LICENSE)** — inherited from upstream. Copyright in upstream code belongs to `ccch1mneyyy` and its contributors; modifications in this fork are released under the same license and documented in [CHANGES-looongseek.md](CHANGES-looongseek.md).
Third-party components, fonts and icons: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Acknowledgements

- [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) and its author `ccch1mneyyy`
- [DeepSeek Harness](https://github.com/deepseek-ai)
- All open-source components and contributors listed in the upstream docs

---

This app is built on DSH and is **not** an official DeepSeek product.
