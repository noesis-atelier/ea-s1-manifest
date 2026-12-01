// EA S-1 Original PDF :: GPU POP 4-Partition Optical Duality Prism & Watchmaker Instrument (2025.30k)
// 2048 points partitioned into optical rim/attention halo (768), twin vernier ellipses (512),
// perimeter-arched Duality Meridian / Regression Chord (256), and uFocusRect edge micro-sparks (512).

uniform float uTime;
uniform float uFocusX;
uniform float uFocusY;
uniform float uFocusX0;
uniform float uFocusY0;
uniform float uFocusX1;
uniform float uFocusY1;
uniform float uCatId;
uniform float uEaIntensity;
uniform float uIpoHighlight;
uniform float uDissonance;
uniform float uRegFromX;
uniform float uRegFromY;
uniform float uRegToX;
uniform float uRegToY;
uniform float uAspect;
uniform float uScrollVel;
uniform float uSweepProg;
uniform float uLensActive;
uniform float uFoveaRadius;
uniform float uLensStyle;

float Hash11(float n) {
    return fract(sin(n * 127.1 + 31.7) * 43758.5453123);
}

vec2 ScreenUvToWorld(vec2 uv) {
    float wx = (clamp(uv.x, 0.002, 0.998) * 2.0 - 1.0) * uAspect;
    float wy = clamp(uv.y, 0.002, 0.998) * 2.0 - 1.0;
    return vec2(wx, wy);
}

void main() {
    uint id = gl_GlobalInvocationID.x;
    int total = P.length();
    if (id >= uint(total)) {
        return;
    }

    // Strict off-page, inactive, or neutral-prose suppression: zero stray POPs anywhere on clean or neutral SEC paper
    if (uLensActive < 0.5 || uCatId < 0.5) {
        P[id] = vec3(0.0, 0.0, -10.0);
        Color[id] = vec4(0.0);
        PointScale[id] = 0.0;
        return;
    }

    float foveaR = clamp(uFoveaRadius, 0.06, 0.24);
    float invAspect = 1.0 / max(uAspect, 0.5);
    vec2 focus = vec2(uFocusX, uFocusY);
    float gainBoost = clamp(0.70 + 0.20 * max(uEaIntensity, uIpoHighlight), 0.70, 1.15);
    int styleIdx = clamp(int(floor(uLensStyle + 0.5)), 0, 5);
    float dualityFlag = (styleIdx == 1) ? 1.0 : 0.0;

    vec3 catAccent = (uCatId < 1.5)
        ? vec3(0.22, 0.76, 0.98)
        : ((uCatId < 2.5) ? vec3(0.98, 0.48, 0.20) : vec3(0.95, 0.74, 0.22));

    // Partition 1 [0..767]: Optical Bevel Rim / Chamfer / Bar Light-Pipe / Attention Rim Orbit
    if (id < 768u) {
        vec2 ringUv = vec2(0.0);
        vec3 ptCol = vec3(0.0);
        float ptAlpha = 0.0;
        float ptScale = 0.0;
        float zOff = 0.008;

        if (styleIdx <= 1) {
            uint station = id / 3u;
            uint ch = id % 3u;
            float ang = 6.2831853 * float(station) / 256.0 + uTime * 0.14 + uDissonance * 0.45 * dualityFlag;
            float rBand = foveaR * (0.964 + (float(ch) - 1.0) * 0.016);
            ringUv = focus + vec2(cos(ang) * rBand * invAspect, sin(ang) * rBand);
            vec3 rgb = (ch == 0u)
                ? vec3(0.96, 0.14, 0.10)
                : ((ch == 1u) ? vec3(0.10, 0.88, 0.24) : vec3(0.10, 0.38, 0.98));
            float pulse = 0.76 + 0.24 * sin(ang * 12.0 - uTime * 1.2 + float(ch));
            ptCol = rgb * pulse * gainBoost;
            ptAlpha = 0.76;
            ptScale = 0.32;
            zOff = 0.008 * sin(ang * 3.0 + uTime);
        } else if (styleIdx == 2) {
            if (id < 256u) {
                float ang = 6.2831853 * float(id) / 256.0;
                float rBand = foveaR * 0.974;
                ringUv = focus + vec2(cos(ang) * rBand * invAspect, sin(ang) * rBand);
                vec2 rad = vec2(cos(ang), sin(ang));
                float ulWeight = pow(max(0.0, dot(rad, normalize(vec2(-0.70, 0.71)))), 3.0);
                float lrWeight = pow(max(0.0, dot(rad, normalize(vec2(0.70, -0.71)))), 3.0);
                ptCol = vec3(0.96, 0.99, 1.00) * ulWeight + catAccent * lrWeight * 0.85;
                ptAlpha = clamp(ulWeight * 0.75 + lrWeight * 0.55, 0.0, 0.80);
                ptScale = (ptAlpha > 0.06) ? 0.25 : 0.0;
            } else if (id < 384u) {
                // Subtle outer meniscus attention orbit (keeps clear of typography)
                float ang = 6.2831853 * float(id - 256u) / 128.0 + uTime * 0.12;
                float rBand = foveaR * 1.045;
                ringUv = focus + vec2(cos(ang) * rBand * invAspect, sin(ang) * rBand);
                float shimmer = 0.55 + 0.45 * sin(ang * 4.0 - uTime * 1.3);
                ptCol = mix(vec3(0.96, 0.98, 1.00), catAccent, 0.65) * shimmer;
                ptAlpha = 0.28 * shimmer;
                ptScale = 0.18;
            } else {
                P[id] = vec3(0.0, 0.0, -10.0);
                Color[id] = vec4(0.0);
                PointScale[id] = 0.0;
                return;
            }
        } else if (styleIdx == 3) {
            if (id < 256u) {
                float ang = 6.2831853 * float(id) / 256.0;
                float rBand = foveaR * 0.950;
                ringUv = focus + vec2(cos(ang) * rBand * invAspect, sin(ang) * rBand);
                float sheen = 0.55 + 0.45 * pow(abs(cos(ang + 0.8)), 3.0);
                ptCol = vec3(0.86, 0.89, 0.94) * sheen;
                ptAlpha = 0.62;
                ptScale = 0.24;
            } else if (id < 288u) {
                uint q = (id - 256u) / 8u;
                uint s = (id - 256u) % 8u;
                float ang = float(q) * 1.5707963;
                float rBand = foveaR * mix(0.902, 0.942, float(s) / 7.0);
                ringUv = focus + vec2(cos(ang) * rBand * invAspect, sin(ang) * rBand);
                ptCol = catAccent;
                ptAlpha = 0.78;
                ptScale = 0.26;
            } else if (id < 416u) {
                float ang = 6.2831853 * float(id - 288u) / 128.0 - uTime * 0.10;
                float rBand = foveaR * 1.040;
                ringUv = focus + vec2(cos(ang) * rBand * invAspect, sin(ang) * rBand);
                float shimmer = 0.55 + 0.45 * sin(ang * 4.0 + uTime * 1.1);
                ptCol = mix(vec3(0.88, 0.91, 0.96), catAccent, 0.60) * shimmer;
                ptAlpha = 0.26 * shimmer;
                ptScale = 0.18;
            } else {
                P[id] = vec3(0.0, 0.0, -10.0);
                Color[id] = vec4(0.0);
                PointScale[id] = 0.0;
                return;
            }
        } else if (styleIdx == 4) {
            if (id < 256u) {
                bool isTopRail = id < 128u;
                uint railIdx = isTopRail ? id : (id - 128u);
                float tX = (float(railIdx) / 127.0) * 2.0 - 1.0;
                float rx = tX * 0.80 * foveaR * invAspect;
                float ry = (isTopRail ? 1.0 : -1.0) * 0.39 * foveaR;
                ringUv = focus + vec2(rx, ry);
                ptCol = isTopRail ? mix(vec3(0.90, 0.96, 1.00), catAccent, 0.45) : catAccent * 0.75;
                ptAlpha = isTopRail ? 0.68 : 0.48;
                ptScale = 0.24;
            } else if (id < 384u) {
                // Outer stadium light-pipe guide beads along top & bottom edges of crystal bar
                bool isTopGuide = id < 320u;
                uint gIdx = isTopGuide ? (id - 256u) : (id - 320u);
                float tX = fract(float(gIdx) / 64.0 + (isTopGuide ? 0.08 : -0.08) * uTime) * 2.0 - 1.0;
                float rx = tX * 0.84 * foveaR * invAspect;
                float ry = (isTopGuide ? 1.0 : -1.0) * 0.43 * foveaR;
                ringUv = focus + vec2(rx, ry);
                float fade = sin((tX * 0.5 + 0.5) * 3.14159265);
                ptCol = mix(vec3(0.94, 0.97, 1.00), catAccent, 0.60);
                ptAlpha = 0.30 * fade;
                ptScale = 0.18;
            } else {
                P[id] = vec3(0.0, 0.0, -10.0);
                Color[id] = vec4(0.0);
                PointScale[id] = 0.0;
                return;
            }
        } else {
            uint station = id / 3u;
            uint ringIdx = id % 3u;
            float ang = 6.2831853 * float(station) / 256.0 + uTime * (ringIdx == 1u ? -0.18 : 0.16);
            float rBand = foveaR * (0.930 + 0.022 * float(ringIdx));
            ringUv = focus + vec2(cos(ang) * rBand * invAspect, sin(ang) * rBand);
            float opd = 2.2 * (0.25 + 0.25 * float(ringIdx)) + 0.18 * sin(ang * 2.0 + uTime * 0.45);
            ptCol = 0.56 + 0.44 * cos(6.2831853 * (opd + vec3(0.0, 0.33, 0.67)));
            ptAlpha = 0.68 * (0.72 + 0.28 * sin(ang * 3.0 + uTime));
            ptScale = 0.26;
            zOff = 0.008 * sin(ang * 2.0 + uTime);
        }

        if (ptScale <= 0.0 || ringUv.x < 0.002 || ringUv.x > 0.998 || ringUv.y < 0.002 || ringUv.y > 0.998) {
            P[id] = vec3(0.0, 0.0, -10.0);
            Color[id] = vec4(0.0);
            PointScale[id] = 0.0;
            return;
        }
        vec2 worldPos = ScreenUvToWorld(ringUv);
        P[id] = vec3(worldPos.x, worldPos.y, zOff);
        Color[id] = vec4(ptCol, ptAlpha);
        PointScale[id] = ptScale;
        return;
    }

    // Partition 2 [768..1279]: Twin Watchmaker Vernier Astrolabe Ellipses (M3/M4) / Caustic Filament (M5 Halo)
    if (id < 1280u) {
        if (styleIdx == 2 || styleIdx == 3 || styleIdx == 4) {
            P[id] = vec3(0.0, 0.0, -10.0);
            Color[id] = vec4(0.0);
            PointScale[id] = 0.0;
            return;
        }
        if (styleIdx == 5) {
            if (id >= 1024u) {
                P[id] = vec3(0.0, 0.0, -10.0);
                Color[id] = vec4(0.0);
                PointScale[id] = 0.0;
                return;
            }
            float ang = 6.2831853 * float(id - 768u) / 256.0;
            float rArc = foveaR * (0.936 + 0.014 * sin(ang * 3.0 + uTime * 0.55));
            vec2 ellUv = focus + vec2(cos(ang) * rArc * invAspect, sin(ang) * rArc);
            if (ellUv.x < 0.002 || ellUv.x > 0.998 || ellUv.y < 0.002 || ellUv.y > 0.998) {
                P[id] = vec3(0.0, 0.0, -10.0);
                Color[id] = vec4(0.0);
                PointScale[id] = 0.0;
                return;
            }
            vec2 worldPos = ScreenUvToWorld(ellUv);
            P[id] = vec3(worldPos.x, worldPos.y, 0.011 * cos(ang * 3.0 - uTime));
            Color[id] = vec4(vec3(0.96, 0.98, 1.00), 0.58);
            PointScale[id] = 0.22;
            return;
        }

        bool isSecondary = id >= 1024u;
        if (isSecondary && dualityFlag < 0.5) {
            P[id] = vec3(0.0, 0.0, -10.0);
            Color[id] = vec4(0.0);
            PointScale[id] = 0.0;
            return;
        }
        uint localId = isSecondary ? (id - 1024u) : (id - 768u);
        float ang = 6.2831853 * float(localId) / 256.0 + (isSecondary ? (uTime * 0.22) : (-uTime * 0.18));
        float tilt = isSecondary
            ? (-0.46 - 0.14 * clamp(uDissonance, 0.0, 1.0) + 0.05 * cos(uTime * 0.31))
            : (0.52 + 0.04 * sin(uTime * 0.28));
        float cT = cos(tilt);
        float sT = sin(tilt);
        float a = foveaR * (isSecondary ? 0.892 : 0.948);
        float b = foveaR * (isSecondary ? 0.378 : 0.430);
        float ex = a * cos(ang);
        float ey = b * sin(ang);
        float rx = ex * cT - ey * sT;
        float ry = ex * sT + ey * cT;
        float rad = length(vec2(rx, ry));
        vec2 ellUv = focus + vec2(rx * invAspect, ry);
        if (
            rad > 0.986 * foveaR
            || ellUv.x < 0.002
            || ellUv.x > 0.998
            || ellUv.y < 0.002
            || ellUv.y > 0.998
        ) {
            P[id] = vec3(0.0, 0.0, -10.0);
            Color[id] = vec4(0.0);
            PointScale[id] = 0.0;
            return;
        }
        vec2 worldPos = ScreenUvToWorld(ellUv);
        P[id] = vec3(worldPos.x, worldPos.y, 0.012 * cos(ang * 2.0 - uTime));
        vec3 ellCol = isSecondary ? catAccent : vec3(0.84, 0.68, 0.38);
        // Keep central reading zone unobstructed: fade ellipse opacity near lens center
        float rimWeight = smoothstep(0.50 * foveaR, 0.86 * foveaR, rad);
        Color[id] = vec4(ellCol * (isSecondary ? 0.82 : 0.85), (isSecondary ? 0.44 : 0.48) * rimWeight);
        PointScale[id] = isSecondary ? 0.22 : 0.20;
        return;
    }

    // Partition 3 [1280..1535]: Perimeter-Arched Duality Meridian / Regression Chord (styleIdx == 1) or Crystal Bar Sweep (styleIdx == 4)
    if (id < 1536u) {
        if (styleIdx == 4) {
            if (id >= 1344u) {
                P[id] = vec3(0.0, 0.0, -10.0);
                Color[id] = vec4(0.0);
                PointScale[id] = 0.0;
                return;
            }
            float tBead = fract(float(id - 1280u) / 64.0 + uTime * 0.20 + uSweepProg * 0.25);
            float sx = (tBead * 2.0 - 1.0) * 0.74 * foveaR * invAspect;
            vec2 chordUv = focus + vec2(sx, 0.34 * foveaR);
            if (chordUv.x < 0.002 || chordUv.x > 0.998 || chordUv.y < 0.002 || chordUv.y > 0.998) {
                P[id] = vec3(0.0, 0.0, -10.0);
                Color[id] = vec4(0.0);
                PointScale[id] = 0.0;
                return;
            }
            vec2 worldPos = ScreenUvToWorld(chordUv);
            P[id] = vec3(worldPos.x, worldPos.y, 0.009);
            float fade = sin(tBead * 3.14159265);
            Color[id] = vec4(vec3(0.96, 0.98, 1.00) * (0.7 + 0.3 * fade), 0.50 * fade);
            PointScale[id] = 0.22;
            return;
        }
        if (styleIdx != 1) {
            P[id] = vec3(0.0, 0.0, -10.0);
            Color[id] = vec4(0.0);
            PointScale[id] = 0.0;
            return;
        }
        float fLocal = float(id - 1280u);
        float tNorm = fract(fLocal / 256.0 + uTime * 0.18 + uSweepProg * 0.25);
        vec2 regVec = vec2((uRegToX - uRegFromX) * uAspect, uRegToY - uRegFromY);
        float regLen = length(regVec);
        float rotAng = uTime * 0.22 + clamp(uDissonance, 0.0, 1.0) * 1.4;
        vec2 axisDir = (regLen > 0.02) ? normalize(regVec) : vec2(cos(rotAng), sin(rotAng));
        vec2 axisPerp = vec2(-axisDir.y, axisDir.x);

        // Bow gracefully toward outer rim so the regression chord frames text rather than crossing letter centers
        float span = (tNorm * 2.0 - 1.0) * 0.74 * foveaR;
        float arch = sin(tNorm * 3.14159265) * 0.46 * foveaR * (0.82 + 0.18 * sin(uTime * 1.1));
        vec2 chordDelta = axisDir * span + axisPerp * arch;
        float chordRad = length(chordDelta);
        vec2 chordUv = focus + vec2(chordDelta.x * invAspect, chordDelta.y);
        if (
            chordRad > 0.90 * foveaR
            || chordUv.x < 0.002
            || chordUv.x > 0.998
            || chordUv.y < 0.002
            || chordUv.y > 0.998
        ) {
            P[id] = vec3(0.0, 0.0, -10.0);
            Color[id] = vec4(0.0);
            PointScale[id] = 0.0;
            return;
        }
        vec2 worldPos = ScreenUvToWorld(chordUv);
        P[id] = vec3(worldPos.x, worldPos.y, 0.010 * sin(tNorm * 6.28318 + uTime * 2.0));
        vec3 chordCol = mix(vec3(0.18, 0.74, 0.98), vec3(0.96, 0.72, 0.20), tNorm);
        float beadFade = sin(tNorm * 3.14159265);
        Color[id] = vec4(chordCol * (0.75 + 0.25 * beadFade), 0.46 * beadFade);
        PointScale[id] = 0.22;
        return;
    }

    // Partition 4 [1536..2047]: Delicate Ember-and-Silver Micro-Spark POPs Over uFocusRect (M3/M4 & soft beads for Halo)
    if (styleIdx == 2 || styleIdx == 3 || styleIdx == 4) {
        P[id] = vec3(0.0, 0.0, -10.0);
        Color[id] = vec4(0.0);
        PointScale[id] = 0.0;
        return;
    }
    if (uFocusX1 <= uFocusX0 + 0.002 || uFocusY1 <= uFocusY0 + 0.002) {
        P[id] = vec3(0.0, 0.0, -10.0);
        Color[id] = vec4(0.0);
        PointScale[id] = 0.0;
        return;
    }

    vec2 halfVis = vec2((foveaR / 1.60) * invAspect, foveaR / 1.60);
    vec2 boxMin = max(vec2(uFocusX0, uFocusY0), focus - halfVis);
    vec2 boxMax = min(vec2(uFocusX1, uFocusY1), focus + halfVis);
    if (boxMax.x <= boxMin.x + 0.001 || boxMax.y <= boxMin.y + 0.001) {
        P[id] = vec3(0.0, 0.0, -10.0);
        Color[id] = vec4(0.0);
        PointScale[id] = 0.0;
        return;
    }

    float fId = float(id - 1536u);
    float scrollDrift = clamp(-uScrollVel * 0.012, -0.008, 0.008);
    float hx = Hash11(fId * 1.13 + 7.0);
    float hy = Hash11(fId * 2.41 + 19.0);
    float sweepBias = clamp(uSweepProg, 0.0, 1.0);
    vec2 docUv = vec2(
        mix(boxMin.x, boxMax.x, fract(hx + 0.08 * sweepBias)),
        clamp(mix(boxMin.y, boxMax.y, hy) + scrollDrift, boxMin.y, boxMax.y)
    );
    vec2 screenUv = focus + (docUv - focus) * 1.60;
    float screenDist = length((screenUv - focus) * vec2(uAspect, 1.0));
    if (
        screenDist > foveaR * 0.82
        || screenUv.x < 0.002
        || screenUv.x > 0.998
        || screenUv.y < 0.002
        || screenUv.y > 0.998
    ) {
        P[id] = vec3(0.0, 0.0, -10.0);
        Color[id] = vec4(0.0);
        PointScale[id] = 0.0;
        return;
    }

    vec2 worldPos = ScreenUvToWorld(screenUv);
    P[id] = vec3(worldPos.x, worldPos.y, 0.005 * sin(uTime * 2.5 + fId));
    float twinkle = 0.78 + 0.22 * sin(uTime * 4.0 + fId * 0.73);
    vec3 sparkCol = (styleIdx == 5)
        ? mix(vec3(0.93, 0.96, 1.00), vec3(0.98, 0.99, 1.00), fract(hx * 3.7))
        : (((id % 2u) == 0u) ? vec3(0.99, 0.54, 0.14) : vec3(0.96, 0.98, 1.00));
    Color[id] = vec4(sparkCol * twinkle, (styleIdx == 5) ? 0.56 : 0.68);
    PointScale[id] = (styleIdx == 5) ? 0.22 : 0.24;
}
