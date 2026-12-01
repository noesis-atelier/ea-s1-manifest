// EA S-1 Original SEC PDF Instrument :: Full-canvas expanded SEC Form S-1/A viewport,
// hidden-by-default highlights, gradual optical DoF peripheral obscuration & EA attention funnel,
// 6 optical loupe editions (Lensstyle 0..5), and edge-locked photonic micro-spark shimmer.

uniform float uTime;
uniform vec2 uFocus;
uniform vec4 uFocusRect;
uniform vec4 uTelemetry;    // x=catId, y=dissonanceIndex, z=foveaRadius, w=cognitiveCode
uniform vec4 uIntensities;  // x=eaIntensity, y=ipoHighlight, z=lensStyle, w=pageProgress
uniform vec4 uAutoScroll;   // x=scrollVel, y=scrollY, z=scrollZone, w=eaFxStrength
uniform vec4 uDwellMeta;    // x=dwellNorm, y=activeSweepProg, z=autoScrollEnabled, w=pageTurnFlash
uniform vec4 uLensMeta;     // x=lensActive, y=magPower, z=gazeOnPage, w=touchedLineCount

out vec4 fragColor;

float Hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float SdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

vec3 CategoryColor(float catId) {
    if (catId > 0.5 && catId < 1.5) {
        return vec3(0.08, 0.56, 0.96); // EA_COMMITMENT: cerulean
    }
    if (catId >= 1.5 && catId < 2.5) {
        return vec3(0.94, 0.30, 0.18); // IPO_EXPOSURE: vermilion
    }
    if (catId >= 2.5) {
        return vec3(0.94, 0.68, 0.16); // CONTRAST_DUAL: sovereign gold
    }
    return vec3(0.38, 0.66, 0.84);
}

void EvalInkMasks(
    vec2 suv,
    vec2 texel,
    out vec3 pCol,
    out float pLuma,
    out float pMask,
    out float iStroke,
    out float iCore,
    out float iEdge
) {
    pCol = texture(sTD2DInputs[0], suv).rgb;
    pLuma = dot(pCol, vec3(0.2126, 0.7152, 0.0722));
    pMask = smoothstep(0.22, 0.78, pLuma);
    float lN = dot(texture(sTD2DInputs[0], clamp(suv + vec2(0.0, texel.y), vec2(0.001), vec2(0.999))).rgb, vec3(0.2126, 0.7152, 0.0722));
    float lS = dot(texture(sTD2DInputs[0], clamp(suv - vec2(0.0, texel.y), vec2(0.001), vec2(0.999))).rgb, vec3(0.2126, 0.7152, 0.0722));
    float lE = dot(texture(sTD2DInputs[0], clamp(suv + vec2(texel.x, 0.0), vec2(0.001), vec2(0.999))).rgb, vec3(0.2126, 0.7152, 0.0722));
    float lW = dot(texture(sTD2DInputs[0], clamp(suv - vec2(texel.x, 0.0), vec2(0.001), vec2(0.999))).rgb, vec3(0.2126, 0.7152, 0.0722));
    float maxNbr = max(max(lN, lS), max(lE, lW));
    float minNbr = min(min(lN, lS), min(lE, lW));
    iStroke = 1.0 - smoothstep(0.24, 0.64, pLuma);
    iCore = (1.0 - smoothstep(0.22, 0.58, pLuma)) * (1.0 - smoothstep(0.55, 0.92, maxNbr));
    iEdge = smoothstep(0.10, 0.40, maxNbr - minNbr) * (1.0 - smoothstep(0.32, 0.90, minNbr));
}

vec3 SamplePeripheralDefocus(vec2 baseUV, vec2 texel, float blurPx, bool clampSheet) {
    vec3 center = texture(sTD2DInputs[0], baseUV).rgb;
    if (blurPx <= 0.08) {
        return center;
    }
    vec2 uvLo = clampSheet ? vec2(0.082, 0.027) : vec2(0.001);
    vec2 uvHi = clampSheet ? vec2(0.918, 0.963) : vec2(0.999);
    vec2 stepPx = blurPx * texel;

    // Dual-ring 12-tap Vogel/Poisson optical bokeh kernel + weighted center
    vec3 acc = center * 1.20;
    float wSum = 1.20;

    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2( 0.39,  0.16) * stepPx, uvLo, uvHi)).rgb * 0.95;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2(-0.16,  0.39) * stepPx, uvLo, uvHi)).rgb * 0.95;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2(-0.39, -0.16) * stepPx, uvLo, uvHi)).rgb * 0.95;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2( 0.16, -0.39) * stepPx, uvLo, uvHi)).rgb * 0.95;
    wSum += 3.80;

    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2( 0.98,  0.18) * stepPx, uvLo, uvHi)).rgb * 0.75;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2( 0.62,  0.74) * stepPx, uvLo, uvHi)).rgb * 0.75;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2(-0.14,  0.94) * stepPx, uvLo, uvHi)).rgb * 0.75;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2(-0.76,  0.60) * stepPx, uvLo, uvHi)).rgb * 0.75;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2(-0.96, -0.22) * stepPx, uvLo, uvHi)).rgb * 0.75;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2(-0.58, -0.78) * stepPx, uvLo, uvHi)).rgb * 0.75;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2( 0.20, -0.95) * stepPx, uvLo, uvHi)).rgb * 0.75;
    acc += texture(sTD2DInputs[0], clamp(baseUV + vec2( 0.78, -0.58) * stepPx, uvLo, uvHi)).rgb * 0.75;
    wSum += 6.00;

    return acc / wSum;
}

void main() {
    vec2 uv = vUV.st;
    vec2 res = vec2(textureSize(sTD2DInputs[0], 0));
    vec2 texel = 1.0 / max(res, vec2(1.0));
    float aspect = res.x / max(res.y, 1.0);

    vec2 focus = uFocus;
    vec2 delta = (uv - focus) * vec2(aspect, 1.0);
    float dist = length(delta);

    float foveaRadius = clamp(uTelemetry.z, 0.06, 0.24);
    float rNorm = dist / max(foveaRadius, 1e-4);
    float lensActive = step(0.5, uLensMeta.x) * step(0.5, uLensMeta.z);
    float magPower = (uLensMeta.y > 1.05) ? clamp(uLensMeta.y, 1.50, 1.75) : 1.60;
    int lensIdx = clamp(int(floor(uIntensities.z + 0.5)), 0, 5);
    float insideFovea = (1.0 - smoothstep(foveaRadius - 0.004, foveaRadius, dist)) * lensActive;

    vec2 baseUV = clamp(uv, vec2(0.001), vec2(0.999));
    vec2 magUV = clamp(focus + (uv - focus) / magPower, vec2(0.001), vec2(0.999));
    vec2 sampleUV = mix(baseUV, magUV, insideFovea);
    vec3 pdfCol = texture(sTD2DInputs[0], sampleUV).rgb;
    vec3 col = pdfCol;

    if (lensActive > 0.5) {
        vec4 countMeta = texelFetch(sTD2DInputs[1], ivec2(127, 0), 0);
        int lineCount = clamp(int(countMeta.a + 0.5), 0, 127);

        // Lens-wide classified touch gate (evaluated uniformly for both foveal interior & periphery)
        float maxLensTouchWeight = 0.0;
        float bestTouchCat = 0.0;
        for (int i = 0; i < 127; i++) {
            if (i >= lineCount) {
                break;
            }
            vec4 m = texelFetch(sTD2DInputs[1], ivec2(i, 1), 0);
            float cat = m.a;
            if (cat < 0.5) {
                continue;
            }
            vec4 r = texelFetch(sTD2DInputs[1], ivec2(i, 0), 0);
            vec2 closestOnBox = clamp(focus, r.xy, r.zw);
            float focusBoxDist = length((closestOnBox - focus) * vec2(aspect, 1.0));
            float lensBoxTouch = 1.0 - smoothstep(
                foveaRadius / magPower - 0.002,
                foveaRadius / magPower + 0.002,
                focusBoxDist
            );
            if (lensBoxTouch > maxLensTouchWeight) {
                maxLensTouchWeight = lensBoxTouch;
                bestTouchCat = cat;
            }
        }

        float hasClassifiedTouch = clamp(
            max(
                step(0.5, uTelemetry.x) * step(0.5, uLensMeta.w),
                smoothstep(0.01, 0.08, maxLensTouchWeight)
            ),
            0.0,
            1.0
        );

        // Edition 4 (anamorphic_crystal_bar) horizontal stadium SDF strictly inscribed in rNorm <= 1.0
        vec2 barHalf = vec2(0.93 * foveaRadius, 0.40 * foveaRadius);
        float barCorner = 0.18 * foveaRadius;
        float dBar = SdRoundedBox(delta, barHalf, barCorner);
        float insideBar = (1.0 - smoothstep(-0.0020, 0.0020, dBar)) * step(rNorm, 0.997) * lensActive;
        float apertureMask = (lensIdx == 4) ? insideBar : insideFovea;
        float aperNorm = (lensIdx == 4)
            ? (1.0 + max(dBar, 0.0) / max(foveaRadius, 1e-4))
            : rNorm;

        float activeCat = (bestTouchCat > 0.5) ? bestTouchCat : clamp(uTelemetry.x, 1.0, 3.0);

        // 1. Inside crisp magnified optical aperture (zero blur)
        if (apertureMask > 0.001) {
            // Subtle plano-convex edge curvature outside central reading zone (keeps central NCC >= 0.85)
            if (lensIdx == 2 && rNorm > 0.66) {
                float domeK = 1.0 + 0.16 * pow(smoothstep(0.66, 0.995, rNorm), 2.1);
                sampleUV = clamp(focus + (uv - focus) / (magPower * domeK), vec2(0.001), vec2(0.999));
            } else if ((lensIdx <= 1 || lensIdx == 5) && rNorm > 0.58) {
                float glassK = 1.0 + 0.036 * pow(smoothstep(0.58, 0.995, rNorm), 2.0);
                sampleUV = clamp(focus + (uv - focus) / (magPower * glassK), vec2(0.001), vec2(0.999));
            } else if (lensIdx == 4) {
                float barYNorm = abs(delta.y) / max(foveaRadius, 1e-4);
                if (barYNorm > 0.22) {
                    float cylK = 1.0 + 0.032 * pow(smoothstep(0.22, 0.40, barYNorm), 2.0);
                    sampleUV.y = clamp(focus.y + (uv.y - focus.y) / (magPower * cylK), 0.001, 0.999);
                }
            }

            float paperLuma;
            float paperMask;
            float inkStroke;
            float inkCore;
            float inkEdge;
            EvalInkMasks(sampleUV, texel, pdfCol, paperLuma, paperMask, inkStroke, inkCore, inkEdge);
            col = pdfCol;

            vec2 radDir = delta / max(dist, 1e-5);
            vec3 washAccum = vec3(0.0);
            float washAlpha = 0.0;
            float touchedCat = 0.0;
            float winLineU = 0.5;
            float winLineV = 0.5;
            float winSweep = 0.0;
            float winHeat = 0.0;
            float winFill = 0.0;
            bool inSheet = (
                sampleUV.x >= 0.080
                && sampleUV.x <= 0.920
                && sampleUV.y >= 0.025
                && sampleUV.y <= 0.965
            );

            float eaGain = clamp(uIntensities.x, 0.0, 2.0);
            float ipoGain = clamp(uIntensities.y, 0.0, 2.0);
            float lensStyle = (lensIdx == 1) ? 1.0 : 0.0;
            float dwellNorm = clamp(uDwellMeta.x, 0.0, 1.0);
            float dissonance = clamp(uTelemetry.y, 0.0, 1.0);
            float cogCode = uTelemetry.w;
            float regBoost = (cogCode > 1.5 && cogCode < 2.5) ? 1.0 : 0.0;

            float baseRuleAlpha = 0.0;
            vec3 baseRuleCol = vec3(0.0);

            for (int i = 0; i < 127; i++) {
                if (i >= lineCount) {
                    break;
                }
                vec4 m = texelFetch(sTD2DInputs[1], ivec2(i, 1), 0);
                float cat = m.a;
                if (cat < 0.5) {
                    continue;
                }
                vec4 r = texelFetch(sTD2DInputs[1], ivec2(i, 0), 0);
                vec4 fxRow = texelFetch(sTD2DInputs[1], ivec2(i, 4), 0);

                if (inSheet) {
                    vec2 cCenter = 0.5 * (r.xy + r.zw);
                    vec2 cHalf = 0.5 * (r.zw - r.xy) + vec2(0.0035, 0.0018);
                    float dBox = SdRoundedBox(sampleUV - cCenter, cHalf, 0.0022);

                    if (dBox < 0.0024) {
                        float fill = 1.0 - smoothstep(-0.0008, 0.0014, dBox);
                        float gain = (cat < 1.5) ? eaGain : ((cat < 2.5) ? ipoGain : max(eaGain, ipoGain));
                        vec3 hCol = CategoryColor(cat);
                        float a = fill * clamp(((cat >= 2.5) ? 0.88 : 0.84) * max(gain, 0.90), 0.0, 0.96);
                        float lineU = clamp((sampleUV.x - r.x) / max(r.z - r.x, 1e-4), 0.0, 1.0);
                        float lineV = clamp((sampleUV.y - r.y) / max(r.w - r.y, 1e-4), 0.0, 1.0);
                        washAccum = mix(washAccum, hCol, fill * 0.92);
                        if (a > washAlpha) {
                            washAlpha = a;
                            touchedCat = cat;
                            winLineU = lineU;
                            winLineV = lineV;
                            winSweep = fxRow.y;
                            winHeat = fxRow.x;
                            winFill = fill;
                        }
                        if (lensIdx == 3 && rNorm < 0.938 && sampleUV.x >= (r.x - 0.002) && sampleUV.x <= (r.z + 0.002)) {
                            float ruleMask = 1.0 - smoothstep(0.0007, 0.0020, abs(sampleUV.y - r.y));
                            if (ruleMask > baseRuleAlpha) {
                                baseRuleAlpha = ruleMask;
                                if (cat < 1.5) {
                                    baseRuleCol = vec3(0.08, 0.56, 0.96);
                                } else if (cat < 2.5) {
                                    baseRuleCol = vec3(0.94, 0.28, 0.14);
                                } else {
                                    float midPip = 1.0 - smoothstep(0.004, 0.011, abs(sampleUV.x - cCenter.x));
                                    vec3 splitCol = (sampleUV.x < cCenter.x)
                                        ? vec3(0.10, 0.56, 0.96)
                                        : vec3(0.94, 0.30, 0.15);
                                    baseRuleCol = mix(splitCol, vec3(0.95, 0.72, 0.18), midPip);
                                }
                            }
                        }
                    }
                }
            }

            float inkProtect = 1.0 - 0.92 * inkStroke;
            float theta = atan(delta.y, delta.x);
            if (touchedCat > 0.5) {
                activeCat = touchedCat;
            }

            // Museum-grade luminous optical highlighter markers (EA cerulean, IPO low-RG amber-gold, DUAL gradient)
            vec3 dualHiLeft = mix(vec3(0.32, 0.84, 1.00), vec3(0.98, 0.960, 0.34), smoothstep(0.12, 0.50, winLineU));
            vec3 dualHiFull = mix(dualHiLeft, vec3(0.99, 0.966, 0.40), smoothstep(0.50, 0.88, winLineU));
            vec3 hiFill = (touchedCat < 1.5)
                ? vec3(0.32, 0.84, 1.00)
                : ((touchedCat < 2.5) ? vec3(0.99, 0.966, 0.40) : dualHiFull);
            vec3 hiAccent = (touchedCat < 1.5)
                ? vec3(0.08, 0.64, 0.96)
                : ((touchedCat < 2.5)
                    ? vec3(0.95, 0.34, 0.15)
                    : mix(vec3(0.10, 0.66, 0.96), vec3(0.95, 0.36, 0.16), smoothstep(0.15, 0.85, winLineU)));
            float edgePool = pow(abs(winLineV * 2.0 - 1.0), 2.4);
            float topSheen = smoothstep(0.60, 0.96, winLineV) * ((touchedCat < 1.5) ? 0.08 : 0.04);
            float underlineMask = smoothstep(0.12, 0.0, winLineV);
            float sweepPos = fract(max(winSweep, 0.001) + 0.12 * uTime);
            float sweepGlint = exp(-pow((winLineU - sweepPos) / 0.14, 2.0)) * 0.11;
            vec3 hiSurface = hiFill * (1.0 - 0.06 * edgePool) + vec3(0.08, 0.09, 0.10) * (sweepGlint + topSheen) + vec3(0.03, 0.04, 0.05) * winHeat;
            hiSurface = clamp(hiSurface, vec3(0.0), vec3(1.0));

            if (hasClassifiedTouch > 0.01) {
                if (lensIdx <= 1) {
                    // Editions 0 & 1: Cauchy Optical Loupe & Optical Duality Prism + Razor-Sharp Typography
                    float disp = pow(smoothstep(0.76, 0.985, rNorm), 2.0) * (0.0024 / magPower) * insideFovea * hasClassifiedTouch;
                    if (disp > 1e-6) {
                        vec2 uvR = clamp(sampleUV + radDir * disp, vec2(0.001), vec2(0.999));
                        vec2 uvB = clamp(sampleUV - radDir * disp, vec2(0.001), vec2(0.999));
                        col = vec3(
                            texture(sTD2DInputs[0], uvR).r,
                            pdfCol.g,
                            texture(sTD2DInputs[0], uvB).b
                        );
                    }

                    if (washAlpha > 0.01) {
                        vec2 cP = (sampleUV - focus) * vec2(aspect, 1.0) * 36.0;
                        float w1 = sin(cP.x * 1.5 + cP.y * 1.1 + uTime * 1.8);
                        float w2 = sin(cP.x * -1.2 + cP.y * 2.1 - uTime * 1.4 + 1.4);
                        float causticRidge = pow(0.5 + 0.5 * sin((w1 + w2) * 2.0), 3.0);
                        float crestGate = smoothstep(0.42, 0.90, causticRidge);

                        vec3 markerTone = mix(hiSurface, mix(hiSurface, vec3(0.98, 0.99, 1.00), 0.12), crestGate);
                        float markMix = ((touchedCat < 1.5) ? 0.58 : ((touchedCat < 2.5) ? 0.56 : 0.60)) * washAlpha * paperMask * insideFovea;
                        col = mix(col, markerTone, clamp(markMix, 0.0, 0.64));
                        col = mix(col, hiAccent, clamp(underlineMask * 0.54 * winFill * washAlpha * inkProtect * insideFovea, 0.0, 0.60));

                        if (rNorm < 0.930) {
                            col = mix(col, vec3(0.020, 0.028, 0.042), inkStroke * 0.66);

                            vec2 px = floor(gl_FragCoord.xy);
                            ivec2 ipx = ivec2(px);
                            float fxGain = clamp(uAutoScroll.w, 0.75, 1.85);
                            float shimmer = clamp(0.86 + 0.14 * sin(uTime * 3.4 + Hash21(floor(px / 3.0)) * 6.2831), 0.78, 1.0) * min(fxGain, 1.12);

                            int mx3 = ((ipx.x % 3) + 3) % 3;
                            int my3 = ((ipx.y % 3) + 3) % 3;
                            // Crisp 1/9 sparse silver starlight glints strictly on dark ink cores (preserves clean serif stems)
                            bool isSilverLattice = (mx3 == 0 && my3 == 0);
                            // Delicate ember flecks strictly on anti-aliased serif edges (zero core holes)
                            bool isEmberLattice = (mx3 == 2 && my3 == 1);

                            vec2 emberCell = floor((px + vec2(1.0, 2.0)) / 3.0);
                            vec2 emberPeak = emberCell * 3.0 - vec2(1.0, 2.0) + floor(vec2(Hash21(emberCell + 41.7), Hash21(emberCell + 73.1)) * 2.999);
                            bool isEmberScatter = all(equal(ipx, ivec2(emberPeak))) && !isSilverLattice;

                            if (isSilverLattice && inkCore > 0.22) {
                                col = mix(col, vec3(0.96, 0.98, 1.00), clamp(0.84 * shimmer * insideFovea, 0.0, 0.90));
                            } else if ((isEmberLattice || isEmberScatter) && inkEdge > 0.16 && inkCore < 0.22) {
                                vec3 emberTone = isEmberLattice ? vec3(0.99, 0.54, 0.14) : vec3(0.99, 0.68, 0.18);
                                col = mix(col, emberTone, clamp(0.86 * shimmer * insideFovea, 0.0, 0.90));
                            }
                        }
                    }

                    // Clean optical specular glass inner crescent + dark rim shade
                    float glassSpec = exp(-pow((rNorm - 0.916) / 0.008, 2.0))
                        * pow(clamp(dot(radDir, normalize(vec2(-0.68, 0.73))), 0.0, 1.0), 2.5)
                        * inkProtect * insideFovea * hasClassifiedTouch;
                    col = mix(col, vec3(0.97, 0.99, 1.00), glassSpec * 0.34);

                    float rimShade = smoothstep(0.932, 0.946, rNorm) * (1.0 - smoothstep(0.990, 0.998, rNorm)) * insideFovea * hasClassifiedTouch;
                    col = mix(col, col * vec3(0.28, 0.31, 0.36), rimShade * 0.58);

                    float ringTicks = 0.55 + 0.45 * pow(abs(cos(theta * 36.0 - uTime * (0.25 + 0.18 * regBoost * lensStyle))), 4.0);
                    float dispPulse = 1.0 + 0.12 * regBoost * lensStyle;
                    float rBandR = exp(-pow((rNorm - 0.982) / 0.0085, 2.0)) * ringTicks * insideFovea * hasClassifiedTouch;
                    float rBandG = exp(-pow((rNorm - 0.964) / 0.0085, 2.0)) * ringTicks * insideFovea * hasClassifiedTouch;
                    float rBandB = exp(-pow((rNorm - 0.946) / 0.0085, 2.0)) * ringTicks * insideFovea * hasClassifiedTouch;
                    col = mix(col, vec3(0.96, 0.14, 0.10), clamp(rBandR * 0.86 * dispPulse, 0.0, 0.90));
                    col = mix(col, vec3(0.10, 0.88, 0.24), clamp(rBandG * 0.82 * dispPulse, 0.0, 0.86));
                    col = mix(col, vec3(0.10, 0.38, 0.98), clamp(rBandB * 0.86 * dispPulse, 0.0, 0.90));

                    vec3 brassReticle = vec3(0.76, 0.59, 0.29);
                    float outerBrass = 1.0 - smoothstep(0.002, 0.007, abs(rNorm - 0.991));
                    float innerBrass = 1.0 - smoothstep(0.002, 0.006, abs(rNorm - 0.935));
                    float tickFine = pow(abs(cos(theta * 36.0)), 18.0) * smoothstep(0.922, 0.928, rNorm) * (1.0 - smoothstep(0.946, 0.952, rNorm));
                    float tickMajor = pow(abs(cos(theta * 6.0)), 28.0) * smoothstep(0.914, 0.920, rNorm) * (1.0 - smoothstep(0.950, 0.956, rNorm));
                    float reticleEnv = clamp(outerBrass * 0.78 + innerBrass * 0.65 + tickFine * 0.60 + tickMajor * 0.85, 0.0, 1.0) * insideFovea * hasClassifiedTouch;
                    col = mix(col, brassReticle, reticleEnv * 0.78);

                    float tilt = 0.52 + 0.04 * sin(uTime * 0.28);
                    float cT = cos(tilt);
                    float sT = sin(tilt);
                    vec2 eDelta = vec2(delta.x * cT + delta.y * sT, -delta.x * sT + delta.y * cT);
                    float eA = 0.948 * foveaRadius;
                    float eB = 0.430 * foveaRadius;
                    float eNorm = length(vec2(eDelta.x / max(eA, 1e-4), eDelta.y / max(eB, 1e-4)));
                    float eMask = (1.0 - smoothstep(0.975, 0.993, rNorm)) * insideFovea * hasClassifiedTouch;
                    float eHairline = exp(-pow((eNorm - 1.00) / 0.014, 2.0)) * eMask * inkProtect;
                    col = mix(col, vec3(0.76, 0.59, 0.30), eHairline * 0.22);

                    if (lensStyle > 0.01) {
                        vec3 arcTone = (activeCat < 1.5)
                            ? vec3(0.14, 0.70, 0.96)
                            : ((activeCat < 2.5) ? vec3(0.96, 0.38, 0.16) : vec3(0.95, 0.74, 0.20));

                        float cwFrac = fract(0.25 - theta / 6.2831853);
                        float arcSpan = 0.22 + 0.78 * dwellNorm;
                        float arcMask = exp(-pow((rNorm - 0.910) / 0.0055, 2.0))
                            * (1.0 - smoothstep(arcSpan - 0.015, arcSpan + 0.015, cwFrac))
                            * insideFovea * hasClassifiedTouch * lensStyle * inkProtect;
                        col = mix(col, arcTone, clamp(arcMask * 0.74, 0.0, 0.80));

                        float tilt2 = -0.46 - 0.14 * dissonance + 0.05 * cos(uTime * 0.31);
                        float cT2 = cos(tilt2);
                        float sT2 = sin(tilt2);
                        vec2 eDelta2 = vec2(delta.x * cT2 + delta.y * sT2, -delta.x * sT2 + delta.y * cT2);
                        float eNorm2 = length(vec2(eDelta2.x / max(eA * 0.94, 1e-4), eDelta2.y / max(eB * 0.88, 1e-4)));
                        float eHairline2 = exp(-pow((eNorm2 - 1.00) / 0.012, 2.0)) * eMask * inkProtect * lensStyle;
                        col = mix(col, arcTone, clamp(eHairline2 * (0.20 + 0.10 * regBoost), 0.0, 0.34));

                        float periEnv = smoothstep(0.70, 0.91, rNorm)
                            * (1.0 - smoothstep(0.922, 0.942, rNorm))
                            * paperMask * inkProtect * insideFovea * hasClassifiedTouch * lensStyle;
                        float fresWave = 0.5 + 0.5 * sin(rNorm * 32.0 - uTime * (1.4 + 0.8 * regBoost) + theta * 2.0);
                        vec3 birefTone;
                        if (activeCat < 1.5) {
                            birefTone = mix(vec3(0.14, 0.68, 0.98), vec3(0.28, 0.90, 0.86), fresWave);
                        } else if (activeCat < 2.5) {
                            birefTone = mix(vec3(0.98, 0.52, 0.14), vec3(0.96, 0.28, 0.16), fresWave);
                        } else {
                            float mAng = uTime * 0.22 + dissonance * 1.4;
                            vec2 mPerp = vec2(-sin(mAng), cos(mAng));
                            float hemiSplit = smoothstep(-0.08 * foveaRadius, 0.08 * foveaRadius, dot(delta, mPerp));
                            birefTone = mix(vec3(0.10, 0.58, 0.96), vec3(0.96, 0.48, 0.14), hemiSplit) * (0.82 + 0.18 * fresWave);
                            float mDist = abs(dot(delta, mPerp)) / max(foveaRadius, 1e-4);
                            float mHair = (1.0 - smoothstep(0.0010, 0.0028, mDist))
                                * smoothstep(0.55, 0.82, rNorm)
                                * (1.0 - smoothstep(0.910, 0.932, rNorm))
                                * inkProtect * paperMask * insideFovea * hasClassifiedTouch * lensStyle;
                            col = mix(col, vec3(0.96, 0.76, 0.24), mHair * 0.36);
                        }
                        float birefAlpha = periEnv * (0.12 + 0.14 * dwellNorm + 0.06 * dissonance + 0.06 * regBoost);
                        col = mix(col, birefTone, clamp(birefAlpha, 0.0, 0.30));
                    }

                    vec3 popCol = texture(sTD2DInputs[2], baseUV).rgb * insideFovea * hasClassifiedTouch;
                    float rimPopMask = smoothstep(0.930, 0.948, rNorm);
                    col = clamp(col + popCol * 0.55 * rimPopMask, 0.0, 1.0);
                    if (rimPopMask < 0.5 && washAlpha > 0.02) {
                        float popEmber = max(0.0, popCol.r - popCol.b);
                        float popSilver = min(popCol.r, min(popCol.g, popCol.b));
                        col = mix(col, vec3(0.99, 0.55, 0.14), clamp(popEmber * 0.38 * (1.0 - paperMask * 0.80), 0.0, 0.42) * insideFovea);
                        col = clamp(col + vec3(0.96, 0.98, 1.00) * popSilver * (1.0 - paperMask) * 0.32 * insideFovea, 0.0, 1.0);
                    }
                } else if (lensIdx == 2) {
                    // Edition 2 (museum_waterdrop): Pure Refractive Waterdrop + Vivid Glossy Marker Highlight
                    if (washAlpha > 0.01) {
                        vec3 dropMark = mix(hiSurface, vec3(0.98, 0.99, 1.00), 0.08 * smoothstep(0.50, 0.92, winLineV));
                        col = mix(col, dropMark, clamp(washAlpha * 0.56 * paperMask * insideFovea, 0.0, 0.62));
                        col = mix(col, hiAccent, clamp(underlineMask * 0.50 * winFill * washAlpha * inkProtect * insideFovea, 0.0, 0.56));
                        col = mix(col, vec3(0.020, 0.028, 0.042), inkStroke * 0.66 * step(rNorm, 0.968));
                    }

                    vec2 ulDir = normalize(vec2(-0.70, 0.71));
                    vec2 lrDir = -ulDir;
                    float ulAlign = pow(clamp(dot(radDir, ulDir), 0.0, 1.0), 4.0);
                    float lrAlign = pow(clamp(dot(radDir, lrDir), 0.0, 1.0), 3.0);
                    float specBand = smoothstep(0.83, 0.90, rNorm) * (1.0 - smoothstep(0.955, 0.980, rNorm));
                    float causticBand = smoothstep(0.79, 0.89, rNorm) * (1.0 - smoothstep(0.950, 0.978, rNorm));
                    vec3 bounceCol = (activeCat < 1.5)
                        ? vec3(0.20, 0.76, 0.98)
                        : ((activeCat < 2.5) ? vec3(0.98, 0.48, 0.20) : vec3(0.96, 0.74, 0.24));
                    col = mix(col, vec3(0.98, 0.99, 1.00), clamp(specBand * ulAlign * 0.72 * inkProtect * insideFovea, 0.0, 0.75));
                    col = mix(col, bounceCol, clamp(causticBand * lrAlign * 0.38 * paperMask * inkProtect * insideFovea, 0.0, 0.38));

                    float meniscusDark = smoothstep(0.972, 0.986, rNorm) * (1.0 - smoothstep(0.994, 0.999, rNorm));
                    float dirShadow = 0.56 + 0.44 * clamp(dot(radDir, lrDir), 0.0, 1.0);
                    vec3 rimGlassTint = mix(vec3(0.24, 0.30, 0.38), bounceCol * 0.55, 0.32);
                    col = mix(col, rimGlassTint, clamp(meniscusDark * dirShadow * 0.76 * insideFovea, 0.0, 0.82));

                    vec3 popCol = texture(sTD2DInputs[2], baseUV).rgb * insideFovea * hasClassifiedTouch;
                    float rimPopMask = smoothstep(0.945, 0.968, rNorm);
                    col = clamp(col + popCol * 0.48 * rimPopMask, 0.0, 1.0);
                } else if (lensIdx == 3) {
                    // Edition 3 (leica_apo_loupe): Apochromatic Titanium Loupe + Editorial Highlighter + Crisp Baseline Rule
                    if (washAlpha > 0.01) {
                        col = mix(col, hiSurface, clamp(washAlpha * 0.52 * paperMask * insideFovea, 0.0, 0.58));
                        col = mix(col, hiAccent, clamp(underlineMask * 0.54 * winFill * washAlpha * inkProtect * insideFovea, 0.0, 0.60));
                        col = mix(col, vec3(0.020, 0.026, 0.036), inkStroke * 0.66 * step(rNorm, 0.944));
                    }
                    if (baseRuleAlpha > 0.01 && rNorm < 0.938) {
                        col = mix(col, baseRuleCol, clamp(baseRuleAlpha * 0.88 * inkProtect * insideFovea, 0.0, 0.90));
                    }

                    float coatTL = pow(clamp(dot(radDir, normalize(vec2(-0.72, 0.69))), 0.0, 1.0), 3.0);
                    float coatBR = pow(clamp(dot(radDir, normalize(vec2(0.72, -0.69))), 0.0, 1.0), 3.0);
                    float coatBand = smoothstep(0.81, 0.89, rNorm) * (1.0 - smoothstep(0.934, 0.948, rNorm));
                    col = mix(col, vec3(0.18, 0.78, 0.68), clamp(coatBand * coatTL * 0.16 * paperMask * inkProtect * insideFovea, 0.0, 0.16));
                    col = mix(col, vec3(0.46, 0.34, 0.88), clamp(coatBand * coatBR * 0.16 * paperMask * inkProtect * insideFovea, 0.0, 0.16));

                    float tiHousing = smoothstep(0.954, 0.962, rNorm) * (1.0 - smoothstep(0.992, 0.998, rNorm));
                    float tiSheen = 0.75 + 0.35 * pow(abs(sin(theta * 2.0 + 0.7)), 3.0);
                    vec3 tiCol = vec3(0.15, 0.17, 0.20) * tiSheen;
                    col = mix(col, tiCol, clamp(tiHousing * 0.90 * insideFovea, 0.0, 0.92));

                    float silverChamfer = exp(-pow((rNorm - 0.950) / 0.0042, 2.0)) * insideFovea;
                    vec3 silverTone = mix(vec3(0.78, 0.81, 0.86), vec3(0.95, 0.97, 1.00), pow(abs(cos(theta + 0.8)), 4.0));
                    col = mix(col, silverTone, clamp(silverChamfer * 0.88, 0.0, 0.90));

                    float cardTicks = pow(abs(cos(theta * 2.0)), 42.0) * smoothstep(0.895, 0.904, rNorm) * (1.0 - smoothstep(0.942, 0.948, rNorm));
                    vec3 cardTone = (activeCat < 1.5)
                        ? vec3(0.16, 0.68, 0.96)
                        : ((activeCat < 2.5) ? vec3(0.95, 0.34, 0.16) : vec3(0.94, 0.70, 0.20));
                    col = mix(col, mix(vec3(0.76, 0.79, 0.84), cardTone, 0.55), clamp(cardTicks * 0.88 * insideFovea, 0.0, 0.90));

                    vec3 popCol = texture(sTD2DInputs[2], baseUV).rgb * insideFovea * hasClassifiedTouch;
                    float rimPopMask = smoothstep(0.890, 0.955, rNorm);
                    col = clamp(col + popCol * 0.45 * rimPopMask, 0.0, 1.0);
                } else if (lensIdx == 4) {
                    // Edition 4 (anamorphic_crystal_bar): Wide Horizontal Acrylic Reading-Bar Highlighter
                    float dispBar = smoothstep(-0.011, -0.001, dBar) * (0.0020 / magPower) * insideBar;
                    if (dispBar > 1e-6) {
                        vec2 uvR = clamp(sampleUV + vec2(0.0, dispBar), vec2(0.001), vec2(0.999));
                        vec2 uvB = clamp(sampleUV - vec2(0.0, dispBar), vec2(0.001), vec2(0.999));
                        col = vec3(
                            texture(sTD2DInputs[0], uvR).r,
                            pdfCol.g,
                            texture(sTD2DInputs[0], uvB).b
                        );
                    }
                    if (washAlpha > 0.01) {
                        col = mix(col, hiSurface, clamp(washAlpha * 0.58 * paperMask * insideBar, 0.0, 0.64));
                        col = mix(col, hiAccent, clamp(underlineMask * 0.56 * winFill * washAlpha * inkProtect * insideBar, 0.0, 0.62));
                        col = mix(col, vec3(0.020, 0.028, 0.042), inkStroke * 0.66);
                    }

                    if (activeCat >= 2.5) {
                        float centerPipe = exp(-pow(delta.x / 0.0018, 2.0)) * (1.0 - smoothstep(-0.006, 0.0, dBar)) * paperMask * inkProtect * insideBar;
                        col = mix(col, vec3(0.94, 0.68, 0.16), centerPipe * 0.52);
                    }

                    float barEdge = exp(-pow(dBar / 0.0018, 2.0)) * lensActive * step(rNorm, 0.998);
                    float barBevel = smoothstep(-0.009, -0.0015, dBar) * (1.0 - smoothstep(-0.0010, 0.0020, dBar)) * insideBar;
                    float topRail = smoothstep(-0.002, 0.012, delta.y);
                    vec3 railTint = (activeCat < 1.5)
                        ? vec3(0.18, 0.72, 0.98)
                        : ((activeCat < 2.5) ? vec3(0.98, 0.48, 0.18) : vec3(0.95, 0.74, 0.22));
                    vec3 bevelTone = mix(vec3(0.24, 0.28, 0.35), vec3(0.92, 0.97, 1.00), topRail);
                    bevelTone = mix(bevelTone, railTint, 0.36);
                    col = mix(col, bevelTone, clamp(barBevel * 0.68, 0.0, 0.72));
                    col = mix(col, mix(vec3(0.26, 0.32, 0.40), railTint, 0.45), clamp(barEdge * 0.82, 0.0, 0.86));

                    vec3 popCol = texture(sTD2DInputs[2], baseUV).rgb * insideBar * hasClassifiedTouch;
                    col = clamp(col + popCol * 0.52, 0.0, 1.0);
                } else {
                    // Edition 5 (prismatic_caustic_halo): Thin-Film Dichroic Fresnel Halo + Opalescent Highlighter
                    float dispHalo = pow(smoothstep(0.84, 0.985, rNorm), 2.0) * (0.0024 / magPower) * insideFovea;
                    if (dispHalo > 1e-6) {
                        vec2 uvR = clamp(sampleUV + radDir * dispHalo, vec2(0.001), vec2(0.999));
                        vec2 uvB = clamp(sampleUV - radDir * dispHalo, vec2(0.001), vec2(0.999));
                        col = vec3(
                            texture(sTD2DInputs[0], uvR).r,
                            pdfCol.g,
                            texture(sTD2DInputs[0], uvB).b
                        );
                    }

                    if (washAlpha > 0.01) {
                        vec2 cP = (sampleUV - focus) * vec2(aspect, 1.0) * 28.0;
                        float pearlWave = 0.5 + 0.5 * sin(cP.x * 1.1 + cP.y * 0.9 + uTime * 1.2);
                        vec3 opalMark = mix(hiSurface, mix(hiSurface, vec3(0.98, 0.99, 1.00), 0.12), pearlWave);
                        col = mix(col, opalMark, clamp(washAlpha * 0.54 * paperMask * insideFovea, 0.0, 0.60));
                        col = mix(col, hiAccent, clamp(underlineMask * 0.52 * winFill * washAlpha * inkProtect * insideFovea, 0.0, 0.58));
                        col = mix(col, vec3(0.020, 0.028, 0.042), inkStroke * 0.66 * step(rNorm, 0.942));
                    }

                    float catBias = (activeCat < 1.5)
                        ? 0.56
                        : ((activeCat < 2.5) ? 0.08 : mix(0.56, 0.08, smoothstep(-0.35, 0.35, cos(theta))));
                    float opd = 2.4 * pow(smoothstep(0.76, 0.99, rNorm), 1.35) + 0.16 * sin(theta * 2.0 + uTime * 0.45) + catBias;
                    vec3 filmSpec = 0.54 + 0.46 * cos(6.2831853 * (opd + vec3(0.0, 0.33, 0.67)));
                    float fresHalo = pow(smoothstep(0.76, 0.975, rNorm), 2.1) * (1.0 - smoothstep(0.988, 0.998, rNorm)) * inkProtect * insideFovea;
                    col = mix(col, filmSpec, clamp(fresHalo * 0.86, 0.0, 0.88));

                    float arcA = exp(-pow((rNorm - (0.936 + 0.014 * sin(theta * 3.0 + uTime * 0.55))) / 0.0055, 2.0));
                    float arcB = exp(-pow((rNorm - (0.958 - 0.012 * cos(theta * 2.0 - uTime * 0.45))) / 0.0050, 2.0));
                    col = mix(col, mix(filmSpec, vec3(0.98, 0.99, 1.00), 0.45), clamp((arcA + arcB * 0.85) * 0.72 * inkProtect * insideFovea, 0.0, 0.78));

                    float pearlRim = exp(-pow((rNorm - 0.986) / 0.0040, 2.0)) * insideFovea;
                    float slateEdge = exp(-pow((rNorm - 0.994) / 0.0032, 2.0)) * insideFovea;
                    col = mix(col, vec3(0.97, 0.98, 1.00), clamp(pearlRim * 0.88, 0.0, 0.90));
                    col = mix(col, vec3(0.32, 0.38, 0.48), clamp(slateEdge * 0.72, 0.0, 0.76));

                    vec3 popCol = texture(sTD2DInputs[2], baseUV).rgb * insideFovea * hasClassifiedTouch;
                    float rimPopMask = smoothstep(0.880, 0.945, rNorm);
                    col = clamp(col + popCol * 0.54 * rimPopMask, 0.0, 1.0);
                    if (rimPopMask < 0.5 && washAlpha > 0.02) {
                        col = clamp(col + popCol * (1.0 - paperMask * 0.70) * 0.28 * insideFovea, 0.0, 1.0);
                    }
                }
            } else {
                // Gaze on NEUTRAL prose: crisp 1.60x optical zoom + ultra-subtle achromatic hairline bezel (0.0 chroma)
                if (lensIdx == 4) {
                    float neutralBarEdge = exp(-pow(dBar / 0.0018, 2.0)) * insideBar;
                    col = mix(col, vec3(0.24, 0.24, 0.24), neutralBarEdge * 0.42);
                } else {
                    float neutralBezel = (1.0 - smoothstep(0.002, 0.008, abs(rNorm - 0.988))) * insideFovea;
                    col = mix(col, vec3(0.24, 0.24, 0.24), neutralBezel * 0.42);
                }
            }
        }

        // 2. Gradual Peripheral Obscuration & EA Attention Funnel outside the optical aperture
        if (apertureMask < 0.999) {
            bool inBaseSheet = (
                baseUV.x >= 0.082
                && baseUV.x <= 0.918
                && baseUV.y >= 0.027
                && baseUV.y <= 0.963
            );
            float dofRamp = pow(smoothstep(1.02, 2.60, aperNorm), 0.90);
            float maxBlurPx = mix(2.8, 7.2, hasClassifiedTouch);
            float blurPx = dofRamp * maxBlurPx;
            vec3 periCol = SamplePeripheralDefocus(baseUV, texel, blurPx, inBaseSheet);

            if (inBaseSheet) {
                if (hasClassifiedTouch > 0.01) {
                    // Lift distant boilerplate toward strictly achromatic archival mist (0.0 chroma)
                    vec3 mistCol = vec3(0.902);
                    float mistAmt = smoothstep(1.04, 2.55, aperNorm) * 0.56 * hasClassifiedTouch;
                    periCol = mix(periCol, mistCol, mistAmt);

                    // Subtle corner depth falloff pulling visual weight straight into the bright lens
                    float farDepth = smoothstep(1.85, 3.25, aperNorm) * 0.08 * hasClassifiedTouch;
                    periCol = mix(periCol, vec3(0.874), farDepth);

                    // Whisper-subtle luminous focal attention halo hugging the outer bezel (strictly inside rNorm < 1.40)
                    vec3 funnelTint = (activeCat < 1.5)
                        ? vec3(0.24, 0.72, 0.96)
                        : ((activeCat < 2.5) ? vec3(0.96, 0.68, 0.24) : vec3(0.94, 0.74, 0.28));
                    float haloBand = exp(-pow(max(aperNorm - 1.00, 0.0) / 0.14, 2.0))
                        * smoothstep(1.40, 1.04, aperNorm)
                        * smoothstep(1.40, 1.04, rNorm)
                        * hasClassifiedTouch;
                    periCol = mix(periCol, mix(vec3(0.98, 0.99, 1.00), funnelTint, 0.52), haloBand * 0.15);
                } else {
                    // Strictly achromatic neutral optical DoF softening (R == G == B -> 0.0 chroma)
                    vec3 neutralMist = vec3(0.938);
                    float neutralMistAmt = smoothstep(1.08, 2.70, aperNorm) * 0.20;
                    periCol = mix(periCol, neutralMist, neutralMistAmt);
                }
            } else {
                float marginVignette = smoothstep(1.20, 2.85, aperNorm) * 0.16 * hasClassifiedTouch;
                periCol = mix(periCol, vec3(0.835, 0.818, 0.785), marginVignette);
            }

            col = mix(periCol, col, apertureMask);
        }
    }

    // Minimalist hairline scroll indicator in outer right archival margin
    if (uDwellMeta.z > 0.5 && uv.x >= 0.977 && uv.x <= 0.982 && uv.y >= 0.035 && uv.y <= 0.955) {
        col = mix(col, vec3(0.84, 0.81, 0.75), 0.65);
        float thumbCenter = mix(0.935, 0.055, clamp(uAutoScroll.y, 0.0, 1.0));
        if (abs(uv.y - thumbCenter) < 0.030) {
            col = mix(col, vec3(0.38, 0.42, 0.48), 0.85);
        }
    }

    // Subtle right-margin pulse on auto-page-turn
    float flash = clamp(uDwellMeta.w, 0.0, 1.0);
    if (flash > 0.01 && uv.x >= 0.945 && uv.x <= 0.972) {
        float edgeGlow = smoothstep(0.945, 0.972, uv.x) * flash;
        col = mix(col, vec3(0.28, 0.48, 0.64), edgeGlow * 0.36);
    }

    fragColor = TDOutputSwizzle(vec4(col, 1.0));
}
