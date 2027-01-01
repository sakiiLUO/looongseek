import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show ImageFilterConfig;

/// Liquid Glass 的边缘折射（镜头）层。
///
/// 参考 Kyant0 的 Backdrop（Apache-2.0）:先做 blur / vibrancy,再让背景在形状
/// 边缘附近按圆角矩形 SDF 的梯度**弯折**——越贴边弯得越多,并在圆角处把 R/G/B
/// 错开一点点（色散）。玻璃因此有"厚透镜"的边缘,而不是一块磨砂板。
///
/// - 只在 Impeller（`ui.ImageFilter.isShaderFilterSupported`）上启用;
///   测试渲染器 / 旧渲染器 / 桌面 Skia 自动退回普通模糊(`wrap` 返回 null)。
/// - `filter` 缓存按 (圆角, 边缘带, 位移, 色散) 复用;同一档材质的几十个表面
///   通常只建一个 `ui.ImageFilter` 和一份 shader。
/// - 参数按逻辑像素给出,按 dpr 换成物理像素;`u_size` 由引擎填。
class LiquidGlassLens {
  const LiquidGlassLens._();

  static const String shaderAsset = 'shaders/fx/liquid_glass.frag';

  /// 边缘多宽的一圈发生折射(逻辑 px)。
  static const double bandLogical = 24;

  /// 最贴边处背景被拉动的最大距离(逻辑 px)。
  static const double amountLogical = 15;

  /// 圆角处的色散强度:0 = 关,0.35 约等于边缘几像素的彩色边。
  static const double dispersion = 0.35;

  static ui.FragmentProgram? _program;
  static bool _requested = false;
  static final Map<String, ImageFilterConfig> _cache = <String, ImageFilterConfig>{};

  /// 当前渲染后端是否支持 `ImageFilter.shader`(Impeller)。
  static bool get supported => ui.ImageFilter.isShaderFilterSupported;

  static Future<void>? _loading;

  /// 加载片元着色器(失败静默退回普通模糊)。可 await:首帧前等它完成,玻璃一出现
  /// 就带折射,不用等后续重建。
  static Future<void> preload() {
    if (_program != null || !supported) return Future<void>.value();
    return _loading ??= ui.FragmentProgram.fromAsset(shaderAsset)
        .then<void>(
          (program) => _program = program,
          onError: (Object _) {},
        )
        .whenComplete(() => _requested = true);
  }

  /// 后台预热(不等结果)。
  static void warmUp() {
    if (_requested || _program != null || !supported) return;
    _requested = true;
    unawaited(
      ui.FragmentProgram.fromAsset(shaderAsset).then<void>(
        (program) => _program = program,
        onError: (Object _) {},
      ),
    );
  }

  /// 把折射层包在 [inner](blur + saturation)外面。未就绪 / 不支持则返回 null,
  /// 调用方沿用 [inner] 即可。
  static ImageFilterConfig? wrap({
    required ImageFilterConfig inner,
    required double radiusPx,
    required double dpr,
  }) {
    final program = _program;
    if (program == null || !supported || radiusPx <= 0 || dpr <= 0) return null;
    final height = bandLogical * dpr;
    final amount = amountLogical * dpr;
    final key = '${radiusPx.round()}|${height.round()}|${amount.round()}|${(dispersion * 100).round()}';
    final cached = _cache[key];
    if (cached != null) return cached;
    try {
      final shader = program.fragmentShader()
        ..setFloat(2, radiusPx)
        ..setFloat(3, height)
        ..setFloat(4, amount)
        ..setFloat(5, dispersion);
      final config = ImageFilterConfig.compose(
        outer: ImageFilterConfig(ui.ImageFilter.shader(shader)),
        inner: inner,
      );
      if (_cache.length >= 48) _cache.clear();
      return _cache[key] = config;
    } catch (_) {
      return null;
    }
  }

  /// 测试用:是否已经拿到 shader。
  static bool get debugReady => _program != null;
}
