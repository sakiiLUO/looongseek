/// Liquid Glass 设计令牌。
///
/// 参考 Apple Liquid Glass 的三件事:材质(半透明 + 折射 + 高光)、
/// 层次(浮起的面与环境光)、流体动效(弹簧与连续形变),在 Flutter + Android
/// 上落到现有的 [GlassTier] / [GlassStyle] / [AppMotion] 体系里。
///
/// 令牌与落点:
/// - 材质强度:`GlassStyle.sheen`(0 关闭) + blur sigma + saturation
/// - 光学层:[GlassSheenPainter] —— 左上高光、斜向流光、内侧反光、色散
/// - 圆角:`AppShape`(sm 12 / md 14 / lg 20 / xl 28) 保持不变,呼应连续圆角
/// - 动效:`AppMotion`(press 90ms / quick 160 / standard 240 / emphasized 340)
/// - 降级:[DshSurfaces.blurEnabled] 关闭真模糊时玻璃走不透明 fallbackFill,
///   系统「减弱动态效果」时 `MediaQuery.disableAnimations` 关掉弹簧与流光
library;

abstract final class LiquidGlassTokens {
  // ── Glass Light / Medium / Strong ─────────────────────────────────────
  /// 轻度:工具栏、次级控件(chrome 之外的细件)
  static const double blurLight = 12;
  static const double saturationLight = 1.35;
  static const double sheenLight = 0.55;

  /// 中度:卡片、胶囊、浮层
  static const double blurMedium = 24;
  static const double saturationMedium = 1.5;
  static const double sheenMedium = 0.7;

  /// 强:弹层、菜单、重点面板
  static const double blurStrong = 32;
  static const double saturationStrong = 1.55;
  static const double sheenStrong = 0.75;

  // ── 光学层 ────────────────────────────────────────────────────────────
  /// 左上镜面高光的峰值不透明度(乘以 sheen 强度)
  static const double specularPeak = 0.42;

  /// 斜向流光带的峰值
  static const double sweepPeak = 0.10;

  /// 内侧边缘反光
  static const double innerRimPeak = 0.55;

  /// 右下角色散微光
  static const double causticPeak = 0.16;

  /// 玻璃厚度感描边宽度(逻辑像素)
  static const double innerRimWidth = 1.6;

  // ── 阴影(双层:环境 + 接触) ──────────────────────────────────────────
  static const double shadowAmbientBlur = 28;
  static const double shadowContactBlur = 4;
  static const double shadowAmbientDy = 10;
  static const double shadowContactDy = 1;

  // ── 动效 ──────────────────────────────────────────────────────────────
  static const Duration press = Duration(milliseconds: 90);
  static const Duration quick = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration emphasized = Duration(milliseconds: 340);

  /// 标准弹簧:给按压缩放与弹出用,轻微回弹、不果冻。
  static const double pressScale = 0.97;
}
