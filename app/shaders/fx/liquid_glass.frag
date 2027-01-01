// Liquid Glass edge lens: bends the blurred backdrop near the rim of a rounded
// rectangle, so the glass looks like a thick lens instead of a flat frosted
// rectangle. Also splits R/G/B a little at the rim (chromatic dispersion).
//
// Runs as `ui.ImageFilter.shader` inside BackdropFilter (Impeller only), composed
// OUTSIDE the blur/saturation filter: the engine fills u_size (backdrop size in
// physical px) and u_texture (the filtered backdrop); we pass the rest.
//
// The rounded-rect SDF + displacement curve follow Kyant0's "Backdrop"
// (https://github.com/Kyant0/AndroidLiquidGlass, Apache-2.0), reimplemented for
// Flutter's runtime-effect GLSL and our own GlassSurface shapes.

#version 460 core

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 u_size;            // engine: backdrop texture size in physical px
uniform float u_radius;         // corner radius, px (clamped to half the short side)
uniform float u_refract_height; // width of the rim band that bends light, px
uniform float u_refract_amount; // max displacement at the very edge, px
uniform float u_dispersion;     // 0 = no colour fringing; ~0.35 = visible rim tint
uniform sampler2D u_texture;    // engine: the blurred + saturated backdrop

out vec4 frag_color;

float sdRoundedRect(vec2 p, vec2 halfSize, float radius) {
  vec2 q = abs(p) - (halfSize - vec2(radius));
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

vec2 gradSd(vec2 p, vec2 halfSize, float radius) {
  vec2 q = abs(p) - (halfSize - vec2(radius));
  if (q.x >= 0.0 || q.y >= 0.0) {
    return sign(p) * normalize(max(q, vec2(0.0001)));
  }
  float gx = step(q.y, q.x);
  return sign(p) * vec2(gx, 1.0 - gx);
}

void main() {
  vec2 coord = FlutterFragCoord().xy;
  vec2 inv = 1.0 / max(u_size, vec2(1.0));
  vec2 halfPx = 0.5 * inv;
  vec2 halfSize = u_size * 0.5;
  float radius = clamp(u_radius, 0.0, min(halfSize.x, halfSize.y));
  vec2 centered = coord - halfSize;

  float sd = sdRoundedRect(centered, halfSize, radius);
  // Deep inside the glass: plain (already blurred) backdrop sample.
  if (-sd >= u_refract_height || u_refract_height <= 0.0 || u_refract_amount <= 0.0) {
    frag_color = texture(u_texture, clamp(coord * inv, halfPx, 1.0 - halfPx));
    return;
  }

  // 0 at the inner edge of the band -> 1 at the very rim.
  float t = 1.0 - clamp(-sd / u_refract_height, 0.0, 1.0);
  // Circle-map ease: zero slope at the inner edge, steepest at the rim.
  float bend = (1.0 - sqrt(max(1.0 - t * t, 0.0))) * u_refract_amount;

  float gradRadius = min(radius * 1.5, min(halfSize.x, halfSize.y));
  vec2 grad = normalize(gradSd(centered, halfSize, gradRadius) + vec2(0.0001));
  vec2 refracted = coord + bend * grad;

  if (u_dispersion <= 0.0) {
    frag_color = texture(u_texture, clamp(refracted * inv, halfPx, 1.0 - halfPx));
    return;
  }

  // Dispersion grows toward the corners (centered.x * centered.y), like a real
  // lens's chromatic aberration; R is pulled out, B is pulled in.
  float disp = u_dispersion * bend * ((centered.x * centered.y) / max(halfSize.x * halfSize.y, 1.0));
  vec2 shift = grad * disp;
  float r = texture(u_texture, clamp((refracted + shift) * inv, halfPx, 1.0 - halfPx)).r;
  float g = texture(u_texture, clamp(refracted * inv, halfPx, 1.0 - halfPx)).g;
  float b = texture(u_texture, clamp((refracted - shift) * inv, halfPx, 1.0 - halfPx)).b;
  float a = texture(u_texture, clamp(refracted * inv, halfPx, 1.0 - halfPx)).a;
  frag_color = vec4(r, g, b, a);
}
