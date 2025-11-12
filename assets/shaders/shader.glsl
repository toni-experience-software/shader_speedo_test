/*
toni experience software GmbH — Plain GLSL ES 1.00 Fragment Shader
Copyright (c) 2025 toni experience software GmbH. All rights reserved.

Email:   hello@wearetoni.com

License: Proprietary. All rights reserved. No part of this file may be copied, modified,
merged, published, distributed, sublicensed, or used to create derivative works without
prior written permission from toni experience software GmbH.
*/

#version 100
precision mediump float;

/* ===== Uniforms ===== */
uniform vec2 uSize;
uniform vec2 uPivot;
uniform vec2 uDir;
uniform float uSide;
uniform float uIntensity;
uniform vec2 uTip;

uniform float uLineHeight;
uniform float uCrossSharp;
uniform float uAlongFalloff;

uniform float uBrushAngle;
uniform float uStretch;
uniform float uMaterialTiling;
uniform float uGrainGamma;
uniform float uSlopeGain;

uniform float uReflectance;
uniform float uRevealGain;
uniform float uSpecGain;
uniform float uSpecPower;

uniform vec3 uColorPos;
uniform vec3 uColorNeg;
uniform float uColorTint;

uniform float uPrintGamma;
uniform float uPaintReflect;
uniform float uPaintSpecExp;
uniform float uPaintLift;

uniform sampler2D uBackgroundTexture;
uniform sampler2D uMaterialTexture;

float luminance(vec3 c) {
    return dot(c, vec3(0.299, 0.587, 0.114));
}

float lineLight(
    vec2 uv,
    vec2 pivot,
    vec2 dir,
    vec2 tip,
    float sideSign,
    float lineHeight,
    float crossSharp,
    float alongFalloff,
    out vec3 Ldir
) {
    vec2 t = dir;                 // tangent = along needle (normalized)
    vec2 n = vec2(-t.y, t.x);     // normal  = perp to needle

    vec2 v = uv - pivot;
    float along = dot(t, v);
    float across = dot(n, v);

    float h = -sideSign * across;         // >0 on chosen side
    float side = step(0.0, h);

    float acrossTerm = exp(-crossSharp * h * h) * side;

    vec2 tipVector = tip - pivot;
    float actualTipAlong = dot(t, tipVector);

    float alongTerm = 1.0;
    if(alongFalloff > 0.0) {
        if(along > actualTipAlong) {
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

void main() {
    vec2 fragCoord = gl_FragCoord.xy;
    vec2 uv = fragCoord / uSize; // 0..1

    vec3 Ldir;
    float L = lineLight(uv, uPivot, uDir, uTip, uSide, uLineHeight, uCrossSharp, uAlongFalloff, Ldir);
    L *= clamp(uIntensity, 0.0, 1.0);
    if(L <= 0.0) {
        gl_FragColor = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    vec2 gb = vec2(cos(uBrushAngle), sin(uBrushAngle)); // along grain
    vec2 gp = vec2(-gb.y, gb.x);                        // across grain
    float alongScale = uMaterialTiling / max(uStretch, 1.0);
    float acrossScale = uMaterialTiling * uStretch;

    vec2 wuv = vec2(dot(uv, gb) * alongScale, dot(uv, gp) * acrossScale);
    wuv = fract(wuv);

    float grain = pow(luminance(texture2D(uMaterialTexture, wuv).rgb), uGrainGamma);

    float slope = (grain * 2.0 - 1.0) * uSlopeGain;

    float invLen = inversesqrt(1.0 + slope * slope);
    vec3 N = vec3(gb * (slope * invLen), invLen);
    vec3 V = vec3(0.0, 0.0, 1.0);

    vec3 H = normalize(Ldir + V);
    float spec = pow(max(dot(N, H), 0.0), uSpecPower) * uSpecGain;

    float mask = 1.0;
    float reflectMask = 1.0;
    float specMask = 1.0;

    if((uPaintLift != 0.0) || (uPaintReflect != 1.0)) {
        float bg = luminance(texture2D(uBackgroundTexture, uv).rgb);
        mask = pow(bg, uPrintGamma);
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

    gl_FragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}