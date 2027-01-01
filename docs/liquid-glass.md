# Liquid Glass 设计系统（looongseek 3.0）

参考 Apple 的 Liquid Glass 语言，在 Flutter + Android 现有的材质 / 动效体系上做的一层系统化升级。
它不是一套平行于旧代码的新控件，而是把 **玻璃材质、光学层、对话框、弹层、输入条与主题令牌** 统一到一套
参数上——173 处 `GlassSurface`、239 处 `showAppSheet` 与 140 处 `AlertDialog` 自动获得新观感。

> 代码：`app/lib/ui/theme/liquid_glass.dart`（令牌）、`app/lib/ui/theme/glass.dart`（`GlassSheenPainter` 与 `GlassSurface`）、
> `app/lib/themes/surfaces.dart`（材质配方）、`app/lib/ui/theme/app_theme.dart`（对话框 / 菜单 / 底部弹层）。

## 1. 三条材质层级

| 层级 | 令牌 | 真实模糊 σ | 透色饱和度 | 光学层强度 | 用在哪 |
|---|---|---|---|---|---|
| Glass Light | `LiquidGlassTokens.blurLight` | 12 | 1.35 | 0.55 | 工具栏、次级控件 |
| Glass Medium | `blurMedium` | 24 | 1.50 | 0.70 | 卡片、胶囊、输入条 |
| Glass Strong | `blurStrong` | 30–32 | 1.55 | 0.45–0.75 | 弹层、菜单、对话框 |

映射到现有 `GlassTier`：

- `chrome`（顶栏胶囊、圆钮、输入条、底栏）→ Medium / Strong，24px 模糊，`sheen 0.9`（浅）· `0.55`（深）
- `sheet`（底部弹层、侧栏、快速面板）→ Strong，30–32px 模糊，`sheen 0.75` · `0.45`
- `card`（设置卡、审批卡、工具组）→ Medium 的填充 + 轻光学层，**不真模糊**（背景是静态渐变，上模糊只烧 GPU）
- `pill`（思考胶囊、模型胶囊、chip）→ Light，`sheen 0.6` · `0.35`

**不是所有东西都玻璃**：页面背景仍是渐变 + 两团环境光；文字、代码块、图片、输入正文保持实色，只有"浮在内容上"或"分组容器"才用玻璃。

## 2. 光学层（`GlassSheenPainter`）

在填充之上、内容之下叠四层很轻的渐变，全部用同一形状路径裁剪，**不创建 `saveLayer`**：

1. **左上镜面高光** — 从左上角打下来的径向光斑（峰值不透明度 0.42 × strength）
2. **斜向流光带** — 左上→右下的一道光带 + 一道环境色（峰值 0.10）
3. **内侧边缘反光** — 1.6px 渐变描边，顶部亮、底部带主色；读作玻璃的厚度
4. **右下角色散微光** — 主色的径向渗光（峰值 0.16），让玻璃带一点环境色而不是纯白膜

强度由 `GlassStyle.sheen` 决定（0 = 关闭，纸张 / 描边 / 扁平主题保持不动），
主色取自 `DshSurfaces.accent`，**浅色更亮、深色更克制**（0.9 vs 0.55），深色不是浅色的反相。

## 3. 深浅两套材质（`DshSurfaces.light` / `.dark`）

|  | 浅色（晨雾） | 深色（深墨蓝） |
|---|---|---|
| chrome 填充 | 主色 5% 调过的白 · 58% | 主色 10% 调过的烟灰 · 62% |
| chrome 边缘高光 | 白 95% | 白 22%（更明显的冰边） |
| sheet 填充 | 白 · 80% / 模糊 30 | 烟灰 · 84% / 模糊 32 |
| card 填充 | 白 · 54% + 轻投影 | 白 7% + 深投影 |
| 阴影 | 环境 28px + 接触 4px（墨 10% / 5%） | 环境 28px + 接触 4px（黑 42% / 28%） |
| 文字对比度 | 正文用 `DshColors` 的墨色，玻璃只做背景 | 正文用亮字；玻璃降低亮度不压对比度 |

透明度的可读性下限：填充分数 ≥ 0.54；`fallbackFill` 始终 ≥ 0.96，模糊不可用时观感是"磨砂纸"，不会透字。

## 4. 色彩、圆角、间距、字体

- 配色沿用现有 `AppAccent`（雾蓝 / 黛青 / 暮紫 / 松石 / 琥珀 / 石墨）+ 用户自定义色；本层只做玻璃的色散与环境光，不新增色板。
- 圆角沿用 `AppShape` 连续圆角五档：`xs 6 / sm 10 / md 14 / lg 20 / xl 28` + 胶囊；
  玻璃材质默认 `chrome/sheet = xl 28`、`card = lg 20`、`pill = 胶囊`。
- 间距沿用 `AppSpace`（4 的倍数；页面留白 16；卡片内边距 14–16）。
- 字体沿用 `AppType` / `ThemePack` 字体映射，不强制换字体。
- 视觉层次：环境光（背景）→ 半透明卡片 → 真模糊的 chrome/sheet → 内容。

## 5. 动效（沿用并统一到 `AppMotion`）

| 场景 | 参数 |
|---|---|
| 按压 | `Pressable` 缩放 0.97（`AppMotion.press` 90ms），松开走弹簧恢复 |
| 弹层进入/退出 | `AppMotion.sheetIn` 380ms / `sheetOut` 260ms，`sheetRise/sheetFall` |
| 对话框 | 缩放 0.9 → 1 + 淡入（`AppMotion.popCurve`，灵动档带一点回弹） |
| 页面转场 | `AppPageTransitionsBuilder`（iOS 式水平推入 + 跟手返回） |
| 主题切换 | `MaterialApp.themeAnimationStyle` 整页淡入 |

**减少动态效果**：系统 `disableAnimations` 或应用内「减少动态效果」时——
按压不缩放、路由零时长、弹层瞬时；`AppMotion.fluid` 的弹簧档关闭。
**减弱透明度 / 高对比度**：`DshSurfaces.blurEnabled == false` 时所有玻璃走 `fallbackFill`，
不创建 `BackdropFilter`，`GlassSurface` 仍保留 `GlassSheenPainter` 的光学层（纯渐变，开销极小）。

## 6. 组件映射（升级现有，不造重复轮子）

| Liquid Glass 角色 | 现有组件 | 本次变化 |
|---|---|---|
| Container / Card | `GlassSurface(tier: card)`、`SheetGroup`、`SettingsSection` | 光学层 + 新材质配方 + 轻投影 |
| Toolbar / Chrome | `AppPage` 顶栏、`GlassIconButton`、`chat_header` | 同上（chrome 档） |
| Bottom Sheet | `showAppSheet` → `SlidingGlass(tier: sheet)`、`QuickPanel`、`SessionsDrawer` | 更强模糊 / 边缘高光 |
| Dialog | `showAppDialog` + `AlertDialog`（`dialogTheme`） | Glass Strong 半透明面 + 抬起的投影 + 圆角 28 |
| Menu | `popupMenuTheme` / `menuTheme` | 玻璃填充 + 圆角 20 + 抬升 8 |
| Text Field | `inputDecorationTheme`、`composer` | 沿用圆角 14 玻璃填充；composer 走 chrome 材质 |
| 光标/指示 | `AppInkGlow` / `Pressable` | 沿用 |

## 7. Android 适配与性能

- **模糊**：`BackdropFilter`（Impeller/Skia GPU）；Android 12+ 走系统级高斯，低版本由 Flutter 渲染器做 GPU 采样。
  只对 `chrome` / `sheet` 开真模糊（同屏 ≤ 3 个），互不重叠的顶栏件可进同一 `BackdropGroup` 共享一次采样。
- **降级**：`blurEnabled=false`（设置「减少透明效果」/ 高对比度 / 性能档）或 `uiTraceNoBlur` 时只用 `fallbackFill`，不会黑屏、不会丢内容。
- **光学层**：4 次渐变填充、无离屏层、无实时渲染；`RepaintBoundary` 放在页面背景，滚动不重绘背景。
- **动效**：只用 `Transform`/`Opacity`/现有弹簧；没有为每个玻璃件建 `AnimationController`；
  长列表项（`pill`）不带模糊。
- **系统界面**：状态栏 / 导航栏透明（edge-to-edge，`dshSystemOverlay`），内容避让安全区与键盘；深浅系统栏图标随主题。
- **设备**：布局用约束 + `WindowClass` 自适应（手机 / 横屏 / 平板）；无固定分辨率假设。

## 8. 验证

- `flutter analyze`：0 issue
- `test/theme/liquid_glass_test.dart`：三层材质带 sheen；blur 关闭时 fallback 不透明；`GlassSurface` 真的挂上了 `GlassSheenPainter`
- APK：`3.0.0`（同签名覆盖安装）


## 3.1 改进:让玻璃更明显（2027-01-01）

3.0 的玻璃偏保守（填充 0.54–0.80、高光弱），实机看上去接近磨砂卡。3.1 参照
[Kyant0/AndroidLiquidGlass（Backdrop, Apache-2.0）](https://github.com/Kyant0/AndroidLiquidGlass) 重调:

**更通透 + 更强模糊**
- 填充透明度降到 0.38–0.60（chrome 0.40/0.45、sheet 0.60/0.62、card 0.44/0.075、pill 0.38/0.08；浅/深）
- 模糊 sigma:chrome 28、sheet 36（3.0 是 24 / 30–32）；透色饱和度 1.65–1.7（浅）/ 1.45–1.5（深）
- 环境光晕 0.56 / 0.48（浅）、0.40 / 0.32（深），玻璃后面的颜色更足，折射/透色才看得见

**更强的光学层**（`GlassSheenPainter`）
- 镜面高光峰值 0.42 → 0.62；斜向流光 0.10 → 0.16；内侧反光 0.55 → 0.90；色散微光 0.16 → 0.26
- 新增 **厚玻璃边带**:14px 宽的内侧渐变描边（上亮下带色），像玻璃的切面，不再只是 1px 细线
- **加色叠光只用于深色**（`BlendMode.plus`）；浅色用 src-over + 0.62 增益，避免把浅色玻璃洗成纯白

**新:边缘折射镜头（`LiquidGlassLens` + `shaders/fx/liquid_glass.frag`）**
- 用 `ui.ImageFilter.shader`（Impeller）包在 blur/vibrancy **外面**:靠近圆角边 24px 的玻璃按圆角矩形 SDF 梯度弯折背景采样，贴边位移最大 15px；圆角处再对 R/G/B 做 ±0.35 的色散 → 真·透镜边缘
- 参数按 dpr 换算物理像素；`u_size`、`u_texture` 由引擎填；按（半径/带宽/位移/色散）缓存 filter 与 shader，几十个玻璃面通常只建一份
- 仅 Impeller 生效（`ImageFilter.isShaderFilterSupported`）；flutter test / 旧渲染器 / 桌面 Skia 自动退回普通模糊，不会异常
- 首帧前由 `AppBackdrop.initState` 调 `LiquidGlassLens.warmUp()` 预载；加载失败静默降级

**兼容与降级不变**:关闭模糊/高对比度/减少动态仍然走 fallbackFill 与静态光学层；纯渐变，无离屏层。
