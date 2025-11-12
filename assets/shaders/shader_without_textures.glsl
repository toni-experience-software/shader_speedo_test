// Interesting effects maybe worth an iteration

#ifdef GL_ES
precision mediump float;
#endif



// -------- Built-ins from the Book of Shaders --------
uniform vec2  u_resolution;
uniform float u_time;
uniform vec4  u_mouse; // .xy = px, .z>0 while pressed

// -------- Controls (tweak these) --------
const float uIntensity     = 1.0;
const float uLineHeight    = 0.08;
const float uCrossSharp    = 400.0;
const float uAlongFalloff  = 1.0;

const float uBrushAngle    = radians(30.0);
const float uStretch       = 1.2;
const float uWoodTiling    = 8.0;
const float uGrainGamma    = 1.4;
const float uSlopeGain     = 1.0;

const float uReflectance   = 0.9;
const float uRevealGain    = 0.6;
const float uSpecGain      = 1.5;
const float uSpecPower     = 40.0;

const vec3  uColorPos      = vec3(1.0, 0.95, 0.85);
const vec3  uColorNeg      = vec3(0.8, 0.9, 1.0);
const float uColorTint     = 0.6;

// "Paint" params are neutralized since we don't have the London mask texture here.
const float uPrintGamma    = 1.0;
const float uPaintReflect  = 1.0;
const float uPaintSpecExp  = 1.0;
const float uPaintLift     = 0.0;

// Side of the line that is lit (+1.0 or -1.0). Try flipping it.
const float uSide          = 1.0;

// -------- Helpers --------
float luminance(vec3 c){ return dot(c, vec3(0.299,0.587,0.114)); }

// tiny hash/noise for procedural wood
float hash(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453123); }
float noise(vec2 p){
  vec2 i = floor(p), f = fract(p);
  float a = hash(i);
  float b = hash(i + vec2(1.0, 0.0));
  float c = hash(i + vec2(0.0, 1.0));
  float d = hash(i + vec2(1.0, 1.0));
  vec2  u = f*f*(3.0-2.0*f);
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p){
  float v = 0.0;
  float a = 0.5;
  for(int i=0;i<5;i++){
    v += a * noise(p);
    p = mat2(1.6,1.2,-1.2,1.6) * p + 0.5;
    a *= 0.5;
  }
  return v;
}

float lineLight(vec2 uv, vec2 pivot, vec2 dir, vec2 tip, float sideSign,
                float lineHeight, float crossSharp, float alongFalloff,
                out vec3 Ldir)
{
  vec2 t = normalize(dir);
  vec2 n = vec2(-t.y, t.x);

  vec2 v = uv - pivot;
  float along  = dot(t, v);
  float across = dot(n, v);

  float h    = -sideSign * across; // >0 on lit side
  float side = step(0.0, h);

  float acrossTerm = exp(-crossSharp * h*h) * side;

  // fade after tip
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

void main(){
  vec2 fragCoord = gl_FragCoord.xy;
  vec2 uSize = u_resolution;
  vec2 uv = fragCoord / uSize; // 0..1

  // ----- Interactive inputs (mouse to place the tip) -----
  vec2 pivot = vec2(0.5, 0.5);
  vec2 tip   = (u_mouse.z > 0.0)
             ? (u_mouse.xy / u_resolution.xy)
             : (pivot + 0.25*vec2(cos(0.6*u_time), sin(0.6*u_time)));

  vec2 dir   = normalize((tip - pivot) + 1e-4); // avoid zero
  float side = uSide;

  // ----- Compute line light -----
  vec3 Ldir;
  float L = lineLight(uv, pivot, dir, tip, side,
                      uLineHeight, uCrossSharp, uAlongFalloff, Ldir);
  L *= clamp(uIntensity, 0.0, 1.0);
  if (L <= 0.0) { gl_FragColor = vec4(0.0,0.0,0.0,1.0); return; }

  // ----- Procedural "wood" grain (replaces uWood sampler) -----
  vec2 gb = vec2(cos(uBrushAngle), sin(uBrushAngle)); // along grain
  vec2 gp = vec2(-gb.y, gb.x);                        // across grain
  float alongScale  = uWoodTiling / max(uStretch, 1.0);
  float acrossScale = uWoodTiling * uStretch;

  vec2 wuv = vec2(dot(uv, gb) * alongScale, dot(uv, gp) * acrossScale);
  wuv = fract(wuv);

  // fbm-based grain in [0,1]
  float grain = pow(fbm(wuv * 8.0), uGrainGamma);

  float slope = (grain * 2.0 - 1.0) * uSlopeGain;

  float invLen = inversesqrt(1.0 + slope*slope);
  vec3  N      = vec3(gb * (slope * invLen), invLen);
  vec3  V      = vec3(0.0, 0.0, 1.0);

  // Specular (Blinn-Phong)
  vec3  H = normalize(Ldir + V);
  float spec = pow(max(dot(N, H), 0.0), uSpecPower) * uSpecGain;

  // ----- No external "London" mask: keep neutral influence -----
  float mask        = 1.0;                       // 0 paint, 1 bare
  float reflectMask = 1.0;                       // mix(uPaintReflect, 1.0, mask) with uPaintReflect=1
  float specMask    = 1.0;                       // pow(reflectMask, uPaintSpecExp)

  vec3 lightColor = mix(uColorNeg, uColorPos, step(0.0, side));
  vec3 tint       = mix(vec3(1.0), lightColor, uColorTint);

  vec3 steel = vec3(uReflectance) * (1.0 + uRevealGain * grain) * reflectMask;

  vec3 col = vec3(0.0);
  col += L * (steel * tint);
  col += L * (spec * lightColor) * specMask;
  col += L * (uPaintLift * (1.0 - mask)); // zero here

  gl_FragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
