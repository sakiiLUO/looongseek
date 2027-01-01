// Renders a review sheet for the Liquid Glass materials. Not a test of behaviour:
// skipped unless asked, then writes `showcase-light.png` / `showcase-dark.png`:
//
//   DSH_LG_SHOWCASE=<out dir> flutter test test/theme/liquid_glass_showcase_test.dart
//
// Uses the real theme (buildLightTheme / buildDarkTheme), the real GlassSurface
// widget (BackdropFilter, sheen layer, fallback) and the app's AppBackdrop.

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dsh_app/ui/shell/brand_mark.dart';
import 'package:dsh_app/ui/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

final _out = Platform.environment['DSH_LG_SHOWCASE'];

Widget _blob(Color color, double size) => SizedBox(
  width: size,
  height: size,
  child: DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0.0)]),
    ),
  ),
);

Widget _sectionLabel(String text) => Padding(
  padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
  child: Text(
    text,
    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
  ),
);

Widget _tierRow({
  required GlassTier tier,
  required String title,
  required String subtitle,
  required String tag,
  bool stadium = false,
  double? radius,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: GlassSurface(
    tier: tier,
    stadium: stadium,
    borderRadius: radius == null ? null : BorderRadius.circular(radius),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        Text(tag, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.6)),
      ],
    ),
  ),
);

Widget _showcase(Brightness brightness) {
  final theme = withTestFonts(brightness == Brightness.dark ? buildDarkTheme() : buildLightTheme());
  final onSurface = theme.colorScheme.onSurface;
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    home: Builder(
      builder: (context) => Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: Stack(
          children: [
            const Positioned.fill(child: AppBackdrop(child: SizedBox.expand())),
            Positioned(left: -70, top: 90, child: _blob(const Color(0xFF7FB3FF), 280)),
            Positioned(right: -90, top: 380, child: _blob(const Color(0xFFB79CFF), 300)),
            Positioned(left: 30, bottom: -110, child: _blob(const Color(0xFF7FF0E0), 280)),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const BrandMark(size: 20),
                        const SizedBox(width: 8),
                        Text('looongseek', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: onSurface)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Liquid Glass', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, height: 1.1, color: onSurface)),
                    const SizedBox(height: 4),
                    Text(
                      '3.0 材质系统 · ${brightness == Brightness.dark ? '深色' : '浅色'}',
                      style: TextStyle(fontSize: 13, color: onSurface.withValues(alpha: 0.7)),
                    ),
                    _sectionLabel('材质分级 · TIERS'),
                    _tierRow(tier: GlassTier.pill, stadium: true, title: 'Glass Light', subtitle: '工具栏 · 次级控件', tag: 'σ 12'),
                    _tierRow(tier: GlassTier.card, radius: 20, title: 'Glass Medium', subtitle: '卡片 · 分组容器 · 带轻光学层', tag: 'σ 24'),
                    _tierRow(tier: GlassTier.sheet, radius: 28, title: 'Glass Strong', subtitle: '弹层 · 菜单 · 重点面板', tag: 'σ 30–32'),
                    _sectionLabel('按钮与胶囊 · CONTROLS'),
                    Row(
                      children: [
                        FilledButton(onPressed: () {}, child: const Text('主按钮')),
                        const SizedBox(width: 8),
                        OutlinedButton(onPressed: () {}, child: const Text('次按钮')),
                        const Spacer(),
                        const GlassSurface(
                          tier: GlassTier.pill,
                          stadium: true,
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          child: Text('胶囊 chip', style: TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                    _sectionLabel('输入条 · COMPOSER'),
                    GlassSurface(
                      tier: GlassTier.chrome,
                      borderRadius: const BorderRadius.all(Radius.circular(28)),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Row(
                        children: [
                          const SizedBox(width: 6),
                          Icon(Icons.add, size: 22, color: onSurface.withValues(alpha: 0.7)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('给 looongseek 发消息…', style: TextStyle(fontSize: 15, color: onSurface.withValues(alpha: 0.55))),
                          ),
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: theme.colorScheme.primary),
                            child: Icon(Icons.arrow_upward_rounded, size: 18, color: theme.colorScheme.onPrimary),
                          ),
                        ],
                      ),
                    ),
                    _sectionLabel('弹层 · DIALOG (Glass Strong)'),
                    GlassSurface(
                      tier: GlassTier.sheet,
                      borderRadius: const BorderRadius.all(Radius.circular(28)),
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('允许运行这条命令？', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: onSurface)),
                          const SizedBox(height: 6),
                          Text('flutter test test/auth', style: TextStyle(fontSize: 13, color: onSurface.withValues(alpha: 0.75))),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: OutlinedButton(onPressed: () {}, child: const Text('拒绝'))),
                              const SizedBox(width: 10),
                              Expanded(child: FilledButton(onPressed: () {}, child: const Text('允许本次'))),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        'Liquid Glass 3.0 · ${brightness == Brightness.dark ? 'Dark' : 'Light'} · 390 × 844',
                        style: TextStyle(fontSize: 10.5, color: onSurface.withValues(alpha: 0.45)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<ui.Image> _shoot(WidgetTester tester) async {
  await tester.pump();
  late ui.Image image;
  await tester.runAsync(() async {
    final view = RendererBinding.instance.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    image = await layer.toImage(view.paintBounds, pixelRatio: 2);
  });
  return image;
}

void main() {
  testWidgets('liquid glass material sheet', skip: _out == null, (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final brightness in Brightness.values) {
      await tester.pumpWidget(_showcase(brightness));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final image = await _shoot(tester);
      await tester.runAsync(() async {
        Directory(_out!).createSync(recursive: true);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        final name = brightness == Brightness.dark ? 'showcase-dark.png' : 'showcase-light.png';
        File('$_out/$name').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
    }
  });
}
