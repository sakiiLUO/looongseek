import 'package:dsh_app/ui/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default glass tiers carry a Liquid Glass optical layer', () {
    for (final surfaces in [DshSurfaces.light(AppAccent.mist), DshSurfaces.dark(AppAccent.mist)]) {
      for (final tier in GlassTier.values) {
        expect(surfaces.glass(tier).sheen, greaterThan(0), reason: '$tier should have sheen');
      }
      expect(surfaces.chrome.blurSigma, greaterThanOrEqualTo(24));
      expect(surfaces.sheet.blurSigma, greaterThanOrEqualTo(30));
      expect(surfaces.chrome.rim.a, greaterThan(0.15));
    }
  });

  test('blur-disabled surfaces still fall back to an opaque fill', () {
    final surfaces = DshSurfaces.light(AppAccent.mist, blurEnabled: false);
    expect(surfaces.blurEnabled, isFalse);
    expect(surfaces.chrome.fallbackFill.a, greaterThan(0.9));
    expect(surfaces.sheet.fallbackFill.a, greaterThan(0.9));
  });

  test('the refraction lens degrades to plain glass when the backend has no shader filter', () {
    // flutter test runs without Impeller: the lens must be a no-op, never an exception.
    LiquidGlassLens.warmUp();
    expect(LiquidGlassLens.supported, isFalse);
    final inner = ImageFilterConfig.blur(sigmaX: 24, sigmaY: 24, bounded: true);
    expect(LiquidGlassLens.wrap(inner: inner, radiusPx: 84, dpr: 3), isNull);
  });

  testWidgets('a glass surface paints the sheen layer', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        home: const Scaffold(body: Center(child: GlassSurface(tier: GlassTier.chrome, padding: EdgeInsets.all(16), child: Text('hello')))),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(GlassSurface), findsOneWidget);
    final sheen = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<GlassSheenPainter>()
        .toList();
    expect(sheen, isNotEmpty);
    expect(sheen.first.strength, greaterThan(0));
  });
}
