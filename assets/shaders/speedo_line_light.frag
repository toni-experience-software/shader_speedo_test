#version 100
precision mediump float;
#include <flutter/runtime_effect.glsl>

// ===== Uniforms (order -> setFloat indices) =====
uniform vec2  uSize;         // 0,1
uniform vec2  uPivot;        // 2,3
uniform vec2  uDir;          // 4,5
uniform float uSide;         // 6
uniform float uIntensity;    // 7
uniform vec2  uTip;          // 8,9  needle tip position

uniform float uLineHeight;   // 10
uniform float uCrossSharp;   // 11
uniform float uAlongFalloff; // 12

uniform float uBrushAngle;   // 13
uniform float uStretch;      // 14
uniform float uWoodTiling;   // 15
uniform float uGrainGamma;   // 16
uniform float uSlopeGain;    // 17

uniform float uReflectance;  // 18
uniform float uRevealGain;   // 19
uniform float uSpecGain;     // 20
uniform float uSpecPower;    // 21

uniform vec3  uColorPos;     // 22:24
uniform vec3  uColorNeg;     // 25:27
uniform float uColorTint;    // 28

uniform float uPrintGamma;   // 29
uniform float uPaintReflect; // 30
uniform float uPaintSpecExp; // 31
uniform float uPaintLift;    // 32

uniform sampler2D uLondon;   // setImageSampler(0)
uniform sampler2D uWood;     // setImageSampler(1)

float luminance(vec3 c){ return dot(c, vec3(0.299,0.587,0.114)); }

float lineLight(vec2 uv, vec2 pivot, vec2 dir, vec2 tip, float sideSign,
                float lineHeight, float crossSharp, float alongFalloff,
                out vec3 Ldir)
{
  // Build an orthonormal basis for the needle line
  // Note: dir is already normalized from Dart, no need to normalize again
  vec2 t = dir;                            // tangent = along needle
  vec2 n = vec2(-t.y, t.x);                // normal  = perp to needle
  
  vec2 v = uv - pivot;
  float along  = dot(t, v);
  float across = dot(n, v);                // signed distance (in uv units)
  
  // Lit side only
  float h    = -sideSign * across;         // >0 on the chosen side
  float side = step(0.0, h);
  
  // Cross-needle intensity (thickness)
  float acrossTerm = exp(-crossSharp * h*h) * side;
  
  // Along-needle falloff: fade beyond the actual needle tip
  vec2 tipVector = tip - pivot;
  float actualTipAlong = dot(t, tipVector);
  
  float alongTerm = 1.0;
  if (alongFalloff > 0.0) {
    if (along > actualTipAlong) {
      float beyondTip = along - actualTipAlong;
      float fadeDistance = 0.01; // fade over this distance in UV space (tiny!)
      alongTerm = smoothstep(fadeDistance, 0.0, beyondTip);
    }
  }
  
  float L = acrossTerm * alongTerm;
  
  // Light-to-fragment vector from the nearest line point at z = lineHeight
  vec2 d2 = n * across;
  Ldir = normalize(vec3(d2, lineHeight));
  
  return L;
}

// ===== Main =====
out vec4 fragColor;

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 uv = fragCoord / uSize; // 0..1

  // ----- Compute line light first and early-out -----
  vec3 Ldir;
  float L = lineLight(uv, uPivot, uDir, uTip, uSide,
                      uLineHeight, uCrossSharp, uAlongFalloff, Ldir);
  L *= clamp(uIntensity, 0.0, 1.0);
  if (L <= 0.0) { fragColor = vec4(0.0, 0.0, 0.0, 1.0); return; }

  // ----- Grain from uWood (anisotropic mapping + repeat emulation) -----
  vec2 gb = vec2(cos(uBrushAngle), sin(uBrushAngle)); // along grain
  vec2 gp = vec2(-gb.y, gb.x);                        // across grain
  float alongScale  = uWoodTiling / max(uStretch, 1.0);
  float acrossScale = uWoodTiling * uStretch;

  vec2 wuv = vec2(dot(uv, gb) * alongScale, dot(uv, gp) * acrossScale);
  wuv = fract(wuv);

  // Single sample (cheaper than 3; generally indistinguishable with gamma)
  float grain = pow(luminance(texture(uWood, wuv).rgb), uGrainGamma);

  float slope = (grain * 2.0 - 1.0) * uSlopeGain;

  // Fast normalize for N: gb is unit-length so |(gb*slope,1)|^2 = slope^2 + 1
  float invLen = inversesqrt(1.0 + slope*slope);
  vec3  N      = vec3(gb * (slope * invLen), invLen);
  vec3  V      = vec3(0.0, 0.0, 1.0);

  // Specular (Blinn-Phong)
  vec3  H = normalize(Ldir + V);
  float spec = pow(max(dot(N, H), 0.0), uSpecPower) * uSpecGain;

  // ----- London reflectance mask (sample only if it can matter) -----
  float mask = 1.0;
  float reflectMask = 1.0;
  float specMask = 1.0;

  // If uPaintLift==0 and uPaintReflect==1, the mask cannot change output.
  if ((uPaintLift != 0.0) || (uPaintReflect != 1.0)) {
    float london = luminance(texture(uLondon, uv).rgb);
    mask        = pow(london, uPrintGamma);          // 0 paint, 1 bare
    reflectMask = mix(uPaintReflect, 1.0, mask);
    specMask    = pow(reflectMask, uPaintSpecExp);
  }

  vec3 lightColor = mix(uColorNeg, uColorPos, step(0.0, uSide));
  vec3 tint       = mix(vec3(1.0), lightColor, uColorTint);

  vec3 steel = vec3(uReflectance) * (1.0 + uRevealGain * grain) * reflectMask;

  vec3 col = vec3(0.0);
  col += L * (steel * tint);
  col += L * (spec * lightColor) * specMask;
  col += L * (uPaintLift * (1.0 - mask));

  fragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
