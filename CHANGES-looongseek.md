# looongseek 改造记录

> 基于 `ccch1mneyyy/dsh-Go`（AGPL-3.0）。本文件记录相对上游的全部改动，方便日后跟上游合并、也方便交代"改了什么"。

## 版本线

| 版本 | 内容 |
|---|---|
| 0.1.0 | 首次成功构建（原样，验证工具链） |
| 0.1.1 | 改名 `looongseek`：applicationId `app.looongseek`、label、`AppInfo.name/wordmark`、l10n 155 处文案；生成 release keystore |
| 0.2.0 | 首启生日信页面（一次性、`birthday_reveal_seen_v1`） |
| 0.3.0 | 新图标（60 张位图）+ 生日信全文替换 + 日期记忆 |
| 0.4.0 | 四套配色图标（Mist/Night/Frost/Ink）+ 单色主题图标 + 通知字标 + 生日信多语言表 |
| 0.4.1 | 图标圆角透明区填充（避免启动器出现白角） |
| 0.5.0 | 桌宠换成 `looong`（6 姿势 + 2 别名），删除原作者两套桌宠 |
| 0.6.0 | 求 Star 贴纸、活动指示器（四角星四档）、品牌字标全部换成自有素材 |

## 代码改动清单（相对上游）

### 品牌与标识
- `app/lib/state/app_info.dart`：`name` / `wordmark` → `looongseek`
- `app/android/app/src/main/AndroidManifest.xml`：`android:label` → `looongseek`
- `app/android/app/build.gradle.kts`：`applicationId` → `app.looongseek`（`namespace` 保持原值，避免重排 Kotlin 包路径）
- `app/lib/l10n/parts/*.arb`：50 个文件、159 处 "DSH Go" → "looongseek"，经 `tool/l10n_merge.py` 重新生成

### 生日惊喜
- 新增 `app/lib/state/birthday_state.dart`：一次性标记 + 首次打开日期（`birthday_opened_on_v1`）+ `replay()`
- 新增 `app/lib/ui/birthday/birthday_reveal_page.dart`：Gate + 信页（签名、日期、两个出口）
- 新增 `app/lib/ui/birthday/birthday_letter.dart`：信件语言表（zh / en，缺语言回退 en）
- 新增 `app/lib/l10n/parts/birthday_{zh,en}.arb`：按钮与提示文案
- 改 `app/lib/ui/shell/root_gate.dart`：首页外包一层 `BirthdayRevealGate`
- 新增 `app/test/birthday/birthday_reveal_test.dart`：手机尺寸不溢出、按钮只交还一次

### 桌宠
- 新增 `app/assets/pets/looong/`（8 张 PNG + pack.json）
- 删除 `app/assets/pets/whale-girl/`、`app/assets/pets/deepy-whale/`
- `app/pubspec.yaml`：宠物资源目录改为 `assets/pets/looong/`
- `app/lib/pets/pet_prefs.dart`：`builtInPets` / `defaultPetId` → `looong`
- `app/lib/ui/pets/pet_picker.dart`：名字表改为 `looong`
- `app/lib/ui/companion/companion_chrome.dart`：`petPackProvider('looong')`
- 测试：各处硬编码的 `deepy-whale` / `whale-girl` 改为 `looong`；`pet_pack_test` 的旧宠物断言换成新包的断言；`pet_pixel_test` 只保留整像素不变量

### 图标
- `app/android/.../res/mipmap-*/`：12 张位图 × 5 密度，全部由 `logo/applogo.png` 生成（`tools/make_icons_v2.py`）
- 四套配色：Mist 原色 / Night 压暗偏蓝 / Frost 提亮偏冷 / Ink 全灰
- `drawable/ic_launcher_monochrome.xml`、`drawable/ic_stat_dsh.xml`：改为位图引用（`drawable-nodpi/ic_launcher_mono.png`、`ic_stat_logo.png`）
- 8 个 `mipmap-anydpi-v26/*.xml`：重新挂上 `<monochrome>` 图层

### 其他素材
- `app/assets/star/star_looong.webp` 替换 `star_whale.webp`；`star_prompt_dialog.dart` 的 `asset` 常量同步
- `app/assets/whale/spark_1..4.png` + `whale.json` 替换鲸鱼尾巴；指示器代码无需改动（读 manifest）
- `app/assets/brand/*.svg` 换成四角星字标；`app/tool/make_brand_mark.py` 生成的 `brand_glyph.g.dart` 重新生成；生成器加了 `ignore_for_file` 头

## 工具链（本机）

- Flutter **3.47.7**（与 CI 一致；3.50 会让 analyze 报 1463 条 material.dart 弃用）
- JDK 17 便携版；Android SDK 在 `F:\android-sdk`；NDK 28.2.13676358
- `F:\gradle-home` 作 Gradle 缓存，不占 C 盘
- 运行时产物从官方 APK 解出（`runtime/out/arm64-v8a`），**免 Linux**：`check_runtime_bundle.py` 校验通过
- `app/android/gradle.properties` 追加 `kotlin.incremental=false` + `in-process`（Windows 上 Kotlin 增量缓存会崩）

## 已知问题

1. 三条 golden/UI 测试在本机红：`pet_golden_test` 两条气泡 golden、`overlay_settings_tile_test` 的 refused 流程。根因是测试要 Linux 上的 Noto CJK 字体（这里用微软雅黑顶替），与改动无关。
2. 桌宠 `drag`（被拎起）那张偏向"站着惊讶"，动态一般，可单独重跑。
3. 生日信页尾那句"设置 › 关于 里还能看"已删；`replay()` 已就绪，但还没有设置入口。

## 隐私

- 人格由真实聊天记录蒸馏；原始导出不进仓库，进仓库的只有 persona/ 下脱敏后的文件。
- 脱敏规则见 persona/PRIVACY.md，脚本在 	ooling/redact_chat.py。


## 2.3.3 上游同步（2026-12-27）

把上游从 `v1.1.0`（0cf6efa）跟到 `v2.3.3`（9a2c6fe1），横跨 1.2 → 2.3.3 共 30+ 个版本、9000+ 个文件改动。

做法（因为本仓库历史是压缩成一条提交的）：
- 拉上游浅克隆 `upstream/main` 当新基线
- 用 `0cf6efa → fb570ff` 的差量做三方合并（`tools/merge_upstream.py` 逐文件 `git merge-file`）
- 冲突里 50 个是 l10n 品牌替换：取上游版本，重新把 `DSH Go` 换成 `looongseek`（全语种 210 个 part）
- 其余冲突取上游版本后，把本 fork 的定制重贴上去（`tools/apply_v2_rest.py`）：
  应用名、包名、桌宠、生日信入口、人格作用域、Android Shell 的 Shizuku 修复、gradle 本机配置
- 上游新增 4 个语种（es/ja/ko/ru），生日信 / 人格作用域 / shell 修复的文案补齐 6 语
- 移除上游新增的 `pink-fish` 桌宠，仍只带 `looong`

上游侧的改动（这一版之后自动带上）：新伴侣系统（角色包/小屋/记忆）、Skydive 后台屏、
更多远程/语音/插件能力、DSH 引擎 r17（0.3.0-rc.2）、新运行时（rootfs 192MB）等。

已知未跟上的：
- 桌宠 pack 还是旧 schema（缺 hitBoxes/idlePool/tiers 等新字段，运行时有默认值，但上游新加的
  桌宠动作不会出现；`test/pets` 里依赖新 pack 几何/动作的用例会失败）
- 「只在伙伴小屋生效」在 2.3.3 里改为**提示层作用域**（人格仍写进 AGENTS.md，附「只在小屋闲聊使用」
  指令），因为上游把伴侣人格拆到了 7 处调用

## 2.3.5–2.3.7 品牌清理（2027-01-01）


把产品层面残留的上游名称与标识换成 looongseek，同时保留 AGPL 要求的署名。

- `app/lib/l10n/parts/*.arb`（6 语）：`DSH Go` / `DSH-Go` / `dsh-Go` / `dsh-go` → `looongseek`（50 处）；标语换成 looongseek 自己的；`hubAboutAuthor` 改为「原作者（dsh-Go）」
- `app/android/app/src/main/res/values*/`：37 个 XML 文件里的应用名、通知/无障碍/确认弹窗标题 → looongseek
- `app/android/app/src/main/kotlin`：`APP_NAME`、下载目录 `SUBDIR`、相册 `ALBUM`、通知与提示文案（33 个文件）
- `app/lib`：Dart 硬编码文案（诊断标题、桌面托盘名、相册/下载目录名、Skydive 文案等，154 个文件）
- 分享页 `site/share/` 的 Viewer 文案与下载链接 → looongseek 仓库；重新生成 `replay_viewer.g.dart`
- `app/assets/agents/dsh.png`（上游的鲸鱼 logo）→ 换成 looongseek 图标
- 未改动的内部标识：`dshgo://` scheme、`/dsh-go/v1/...` 协议路径、preset id、Kotlin/Dart 包名、`$DSH_HOME` 等运行目录
- 未改动的上游功能/服务名：DSH（引擎）、DSH Remote（上游远程服务）、插件市场等
- 保留的署名：关于页「原作者（dsh-Go）」+ 作者链接、README、NOTICE-looongseek.md、LICENSE、CHANGES
### 2.3.6 / 2.3.7 补漏

- `packages/dsh_remote` 配对错误文案 "not a DSH Go pairing code" → looongseek
- 内置技能文档 `docs/guide/`（28 个文件）与随包下发的 `app/assets/skills/`（guide / support / pet-theme）：显示名改为 looongseek，`guide_sync.py` 重新生成并通过 `--check`
- `app/assets/tavern/sample_innkeeper.json` 的 creator / creator_notes 改名
- `app/assets/whale_island/index.html` 里的显示名 → looongseek
- 2.3.6 与 2.3.7 除上述文案外与 2.3.5 一致
## 3.0.0 Liquid Glass 视觉重构（2027-01-01）

详见 `docs/liquid-glass.md`。改的是材质与主题,不改业务逻辑与功能。

- `themes/surfaces.dart`:`GlassStyle` 新增 `sheen`(光学层强度);`DshSurfaces.light/dark` 重写为 Liquid Glass 配方
  (chrome 模糊 24 / 透色 1.5 / 双层投影;sheet 模糊 30–32;card、pill 带轻光学层;深色单独设计)
- `ui/theme/liquid_glass.dart`(新):`LiquidGlassTokens` 设计令牌(材质/光学/阴影/动效)
- `ui/theme/glass.dart`(新):`GlassSheenPainter` —— 左上镜面高光、斜向流光、内侧反光、右下色散;`GlassSurface` 在 sheen>0 时自动叠加
- `ui/theme/app_theme.dart`:对话框(Glass Strong 半透明 + 抬升投影)、弹出菜单、菜单、底部弹层的材质令牌
- `test/theme/liquid_glass_test.dart`(新):材质带 sheen、模糊关闭时 fallback 不透明、GlassSurface 挂上光学层
- 覆盖范围:173 处 `GlassSurface`、239 处 `showAppSheet`、140 处 `AlertDialog` 自动沿用统一材质

## 3.1.0 更明显的 Liquid Glass（2027-01-01）

用户反馈"玻璃效果不明显"，参照 Kyant0/AndroidLiquidGlass（Backdrop）重调材质并加边缘折射:

- `themes/surfaces.dart`:填充更通透（0.38–0.60）、模糊 28/36、饱和度 1.65–1.7、环境光更强
- `ui/theme/glass.dart`:光学层峰值提高、新增 14px 厚玻璃边带；深色加色叠光、浅色 src-over
- `ui/theme/liquid_glass_lens.dart` + `shaders/fx/liquid_glass.frag`（新）:圆角 SDF 边缘折射 + 色散，`ImageFilter.shader`（Impeller），不支持时自动降级
- `ui/theme/liquid_glass.dart`:token 更新；`backdrop.dart`:warmUp；`pubspec.yaml`:注册 shader
- 测试:更新 glow 断言、新增 lens 降级测试
