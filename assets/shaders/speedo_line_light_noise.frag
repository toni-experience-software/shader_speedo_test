// Procedural variant of the line light shader that uses a noise-driven
// wood grain instead of sampling an image texture.
#version 100
precision mediump float;
#include <flutter/runtime_effect.glsl>

// ===== Uniforms (order -> setFloat indices) =====
uniform vec2  uSize;
uniform vec2  uPivot;
uniform vec2  uDir;
uniform float uSide;
uniform float uIntensity;
uniform vec2  uTip;

uniform float uLineHeight;
uniform float uCrossSharp;
uniform float uAlongFalloff;

uniform float uBrushAngle;
uniform float uStretch;
uniform float uWoodTiling;
uniform float uGrainGamma;
uniform float uSlopeGain;

uniform float uReflectance;
uniform float uRevealGain;
uniform float uSpecGain;
uniform float uSpecPower;

uniform vec3  uColorPos;
uniform vec3  uColorNeg;
uniform float uColorTint;

uniform float uPrintGamma;
uniform float uPaintReflect;
uniform float uPaintSpecExp;
uniform float uPaintLift;

uniform sampler2D uLondon;
uniform sampler2D uWood;

float luminance(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }

// ===== Noise helpers pulled from shader_without_textures.glsl =====
// tiny hash/noise for procedural wood
float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  float a = hash(i);
  float b = hash(i + vec2(1.0, 0.0));
  float c = hash(i + vec2(0.0, 1.0));
  float d = hash(i + vec2(1.0, 1.0));
  vec2 u = f * f * (3.0 - 2.0 * f);
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
  float value = 0.0;
  float amplitude = 0.5;
  for (int i = 0; i < 5; ++i) {
    value += noise(p) * amplitude;
    p = mat2(1.6, -1.2, 1.2, 1.6) * p + vec2(0.5, 0.8);
    amplitude *= 0.5;
  }
  return value;
}

float woodGrain(vec2 uv) {
  vec2 domain = vec2(uv.x, uv.y * 0.3);
  float warp = fbm(domain * 0.8) * 0.25;
  float rings = (domain.x + warp) * 6.2831853;
  float ringPattern = 0.5 + 0.5 * sin(rings);
  float fibers = fbm(vec2(domain.x * 1.5, domain.y * 20.0));
  float detail = fbm(domain * vec2(5.0, 2.0));
  return clamp(mix(ringPattern, fibers, 0.4) + detail * 0.2, 0.0, 1.0);
}

float lineLight(vec2 uv, vec2 pivot, vec2 dir, vec2 tip, float sideSign,
                float lineHeight, float crossSharp, float alongFalloff,
                out vec3 Ldir) {
  vec2 t = dir;
  vec2 n = vec2(-t.y, t.x);

  vec2 v = uv - pivot;
  float along = dot(t, v);
  float across = dot(n, v);

  float h = -sideSign * across;
  float side = step(0.0, h);

  float acrossTerm = exp(-crossSharp * h * h) * side;

  vec2 tipVector = tip - pivot;
  float actualTipAlong = dot(t, tipVector);

  float alongTerm = 1.0;
  if (alongFalloff > 0.0) {
    if (along > actualTipAlong) {
      float beyondTip = along - actualTipAlong;
      float fadeDistance = 0.01;
      alongTerm = smoothstep(fadeDistance, 0.0, beyondTip);
    }
  }

  float L = acrossTerm * alongTerm;

  vec2 d2 = n * across;
  Ldir = normalize(vec3(d2, lineHeight));

  return L;
}

// ===== Main =====
out vec4 fragColor;

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 uv = fragCoord / uSize;

  vec3 Ldir;
  float L = lineLight(uv, uPivot, uDir, uTip, uSide,
                      uLineHeight, uCrossSharp, uAlongFalloff, Ldir);
  L *= clamp(uIntensity, 0.0, 1.0);
  if (L <= 0.0) {
    fragColor = vec4(0.0, 0.0, 0.0, 1.0);
    return;
  }

  vec2 gb = vec2(cos(uBrushAngle), sin(uBrushAngle));
  vec2 gp = vec2(-gb.y, gb.x);
  float alongScale = uWoodTiling / max(uStretch, 1.0);
  float acrossScale = uWoodTiling * uStretch;

  vec2 wuv = vec2(dot(uv, gb) * alongScale, dot(uv, gp) * acrossScale);

  float grain = pow(woodGrain(wuv), uGrainGamma);
  float slope = (grain * 2.0 - 1.0) * uSlopeGain;

  float invLen = inversesqrt(1.0 + slope * slope);
  vec3 N = vec3(gb * (slope * invLen), invLen);
  vec3 V = vec3(0.0, 0.0, 1.0);

  vec3 H = normalize(Ldir + V);
  float spec = pow(max(dot(N, H), 0.0), uSpecPower) * uSpecGain;

  float mask = 1.0;
  float reflectMask = 1.0;
  float specMask = 1.0;

  if ((uPaintLift != 0.0) || (uPaintReflect != 1.0)) {
    float london = luminance(texture(uLondon, uv).rgb);
    mask = pow(london, uPrintGamma);
    reflectMask = mix(uPaintReflect, 1.0, mask);
    specMask = pow(reflectMask, uPaintSpecExp);
  }

  vec3 lightColor = mix(uColorNeg, uColorPos, step(0.0, uSide));
  vec3 tint = mix(vec3(1.0), lightColor, uColorTint);

  vec3 steel = vec3(uReflectance) * (1.0 + uRevealGain * grain) * reflectMask;

  vec3 col = vec3(0.0);
  col += L * (steel * tint);
  col += L * (spec * lightColor) * specMask;
  col += L * (uPaintLift * (1.0 - mask));

  fragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
