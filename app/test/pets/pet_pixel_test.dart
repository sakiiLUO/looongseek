// The shipped pet's on-screen size (docs/design/pets.md §2.10): the device-pixel
// size stays a whole number of pixels and grows with the preset, at every ratio
// a phone reports. (The author's pixel packs needed per-art-pixel block checks;
// this pack is drawn at scale 1, so the invariant is the whole-pixel size.)

import 'package:dsh_app/pets/pet_state.dart';
import 'package:dsh_app/ui/pets/pet_sprite.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const ratios = [2.0, 2.625, 2.75, 3.0, 3.5];

void main() {
  test('every preset lands on whole device pixels, growing with the preset', () {
    for (final dpr in ratios) {
      final sizes = [
        for (final preset in PetSize.presets) petDevicePixels(deepy, preset, dpr),
      ];
      for (final size in sizes) {
        expect(size, isA<int>());
        expect(size, greaterThan(0), reason: 'at $dpr×');
      }
      expect(sizes, orderedEquals([...sizes]..sort()), reason: 'presets are ordered at $dpr×');
    }
  });
}
