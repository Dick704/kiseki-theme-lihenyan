// ============================================================================
// Li Hen Yan — R5 native-JPG live shader (Kiseki v2, Ghostty postprocess)
//
// - Uses the official 1920x882 JPG artwork as the master, cropped to the
//   approved UI02 composition at 1920x1040. No retouch, no AI, no blur.
// - Effects are local to the artwork half and are gated by kiseki_bg_mask()
//   and the theme codeSafeZone. Text pixels and the left reading column are
//   never warped.
// - Motion families: slow ink smoke, hair-tip drift, red-ribbon sway, sleeve
//   micro-motion, and in-place gold shimmer. Amplitudes are deliberately
//   small so the original drawing cannot tear or double-expose.
// - One extra texture sample is used for the combined local warp; no loops.
// ============================================================================

float lhy_hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return fract(p.x * p.y);
}

float lhy_vnoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = lhy_hash21(i);
    float b = lhy_hash21(i + vec2(1.0, 0.0));
    float c = lhy_hash21(i + vec2(0.0, 1.0));
    float d = lhy_hash21(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Two octaves only. The eco profile uses the first octave; balanced adds the
// second. No dynamic loop is present.
float lhy_fbm2(vec2 p) {
    float n = 0.68 * lhy_vnoise(p);
    n += 0.32 * lhy_vnoise(p * 2.03 + vec2(11.7, 5.3));
    return n;
}

float lhy_box(vec2 p, vec2 lo, vec2 hi, float soft) {
    vec2 a = smoothstep(lo - soft, lo + soft, p);
    vec2 b = 1.0 - smoothstep(hi - soft, hi + soft, p);
    return a.x * a.y * b.x * b.y;
}

float lhy_ellipse(vec2 p, vec2 c, vec2 r, float soft) {
    float d = length((p - c) / max(r, vec2(0.001)));
    return 1.0 - smoothstep(1.0 - soft, 1.0 + soft, d);
}

// Release-03A: exact reconstruction of Ghostty's background-image mapping.
// Ghostty draws the wallpaper with fit=cover, position=center (see
// generated/ghostty.conf) BEFORE the custom shader samples iChannel0, so the
// art is already centre-cropped into the framebuffer. This function inverts
// that transform exactly (no approximation, no per-ratio table), which keeps
// every procedural effect locked to the original painting at any window
// aspect ratio. View wider than art -> width-filling, top/bottom cropped;
// view narrower -> height-filling, left/right cropped.
// Artwork is never resampled by us: the texture is sampled at screen UV.
vec2 lhy_art_uv(vec2 uv, vec2 res) {
    float viewAspect = res.x / max(res.y, 1.0);
    float artAspect = 1920.0 / 1040.0;
    vec2 artUV = uv;
    if (viewAspect >= artAspect) {
        // Cover scales to width; vertical span of the art in view space.
        artUV.y = 0.5 + (uv.y - 0.5) * (viewAspect / artAspect);
    } else {
        // Cover scales to height; horizontal span of the art in view space.
        artUV.x = 0.5 + (uv.x - 0.5) * (artAspect / viewAspect);
    }
    return clamp(artUV, 0.0, 1.0);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 res = max(iResolution.xy, vec2(1.0));
    vec2 uv = fragCoord / res;
    vec4 term = texture(iChannel0, uv);
    vec3 col = term.rgb / max(term.a, 0.001);

    float bgMask = kiseki_bg_mask(term, uv);
    float narrow = kiseki_narrow_factor(res);
    vec2 artUV = lhy_art_uv(uv, res);
    float luma = dot(col, vec3(0.299, 0.587, 0.114));

    // The left reading column is fully excluded from geometric effects.
    float artFade = smoothstep(0.52, 0.64, uv.x);

    // --- 1. Slow ink smoke in the dark ink areas, never over skin ----------
    vec2 sp = artUV * vec2(2.15, 1.32);
    float smokeN = lhy_fbm2(sp + vec2(iTime * KISEKI_PARAM_SMOKE_SPEED,
                                     -iTime * KISEKI_PARAM_SMOKE_SPEED * 0.62));
    float smoke = smoothstep(0.52, 0.80, smokeN);
    float smokeZone = lhy_box(artUV, vec2(0.28, 0.16), vec2(0.88, 0.94), 0.08);
    float smokeDark = 1.0 - smoothstep(0.13, 0.40, luma);
    smoke *= smokeZone * smokeDark * bgMask * artFade * KISEKI_PARAM_SMOKE_OPACITY;
    vec3 smokeColor = mix(KISEKI_BASE_BG, vec3(0.36, 0.50, 0.48), 0.36);
    col = mix(col, smokeColor, clamp(smoke * 0.48, 0.0, 0.11));

    // --- 2. In-place muted-gold shimmer on the original ornaments ----------
    float skin = smoothstep(0.01, 0.09, col.r - col.g)
               * smoothstep(0.01, 0.09, col.g - col.b)
               * smoothstep(0.42, 0.68, luma);
    float faceProtect = 1.0 - 0.92 * lhy_ellipse(artUV, vec2(0.785, 0.325),
                                                  vec2(0.085, 0.140), 0.22);
    float goldHue = smoothstep(0.09, 0.23, col.r - col.b)
                  * smoothstep(0.04, 0.15, col.g - col.b)
                  * smoothstep(0.20, 0.58, luma)
                  * (1.0 - 0.85 * skin);
    float goldHead = lhy_ellipse(artUV, vec2(0.720, 0.165), vec2(0.125, 0.095), 0.20);
    float goldChest = lhy_ellipse(artUV, vec2(0.700, 0.390), vec2(0.042, 0.052), 0.24);
    float goldWaist = lhy_ellipse(artUV, vec2(0.645, 0.665), vec2(0.095, 0.100), 0.20);
    float goldArm = lhy_ellipse(artUV, vec2(0.575, 0.520), vec2(0.032, 0.065), 0.24);
    float goldMask = goldHue * max(max(goldHead, goldChest), max(goldWaist, goldArm))
                   * faceProtect;
    float goldPulse = 0.55 + 0.45 * sin(iTime * KISEKI_PARAM_GOLD_PULSE_HZ
                                       + artUV.x * 8.0 + artUV.y * 5.0);
    col += KISEKI_ACCENT_PRIMARY * goldMask * goldPulse
         * KISEKI_PARAM_GOLD_GAIN * (0.35 + 0.65 * narrow) * bgMask;

    // --- 3. Combined local warp: hair tips, ribbon, sleeve -----------------
    // Only the art half; one texture sample, not a full-screen wave.
    float hairZone = lhy_ellipse(artUV, vec2(0.720, 0.255), vec2(0.175, 0.250), 0.18);
    float hairDark = 1.0 - smoothstep(0.08, 0.30, luma);
    float hairWeight = hairZone * hairDark * faceProtect;

    float redMask = smoothstep(0.06, 0.22, col.r - max(col.g, col.b));
    float ribbonWeight = max(
        lhy_box(artUV, vec2(0.80, 0.29), vec2(0.995, 0.80), 0.04),
        lhy_box(artUV, vec2(0.45, 0.34), vec2(0.63, 0.80), 0.05)
    ) * redMask * faceProtect;

    float sleeveZone = lhy_box(artUV, vec2(0.54, 0.42), vec2(0.80, 0.90), 0.06);
    float sleeveTone = smoothstep(0.25, 0.56, luma)
                     * (1.0 - smoothstep(0.78, 0.95, luma));
    float sleeveWeight = sleeveZone * sleeveTone * faceProtect;

    float hairWeightM = hairWeight * 0.45;
    float ribbonWeightM = ribbonWeight * 0.50;
    float sleeveWeightM = sleeveWeight * 0.25;

    vec2 hairVec = vec2(
        sin(iTime * KISEKI_PARAM_HAIR_SPEED + artUV.y * 9.0 + artUV.x * 4.0),
        cos(iTime * KISEKI_PARAM_HAIR_SPEED * 0.73 + artUV.x * 7.0)
    ) * KISEKI_PARAM_HAIR_AMP;
    vec2 ribbonVec = vec2(
        sin(iTime * KISEKI_PARAM_RIBBON_SPEED + artUV.y * 6.0 + 1.3),
        cos(iTime * KISEKI_PARAM_RIBBON_SPEED * 0.81 + artUV.x * 5.0)
    ) * KISEKI_PARAM_RIBBON_AMP;
    vec2 sleeveVec = vec2(
        sin(iTime * KISEKI_PARAM_SLEEVE_SPEED + artUV.x * 8.0),
        cos(iTime * KISEKI_PARAM_SLEEVE_SPEED * 0.67 + artUV.y * 6.0)
    ) * KISEKI_PARAM_SLEEVE_AMP;

    float warpDen = max(hairWeightM + ribbonWeightM + sleeveWeightM, 0.001);
    vec2 warp = (hairVec * hairWeightM + ribbonVec * ribbonWeightM
               + sleeveVec * sleeveWeightM) / warpDen;
    warp *= artFade;

    vec4 warped = texture(iChannel0, clamp(uv + warp, vec2(0.001), vec2(0.999)));
    vec3 warpedCol = warped.rgb / max(warped.a, 0.001);
    // Geometric warp is disabled in R5 runtime: sampling iChannel0 at a
    // displaced UV produces visible ghost trails on Ghostty. The effect is
    // replaced by in-place sheen below; the code is retained for audit only.
    float warpMix = 0.0;
    col = mix(col, warpedCol, warpMix);

    // --- 3b. In-place sheen: safe substitute for geometric sway -----------
    float hairSheen = hairWeight * (0.5 + 0.5 * sin(iTime * 1.15 + artUV.y * 13.0))
                    * 0.075 * artFade * bgMask * faceProtect * faceProtect;
    float ribbonSheen = ribbonWeight * (0.5 + 0.5 * sin(iTime * 0.92 + artUV.y * 9.0 + 1.7))
                      * 0.095 * artFade * bgMask * faceProtect * faceProtect;
    float sleeveSheen = sleeveWeight * (0.5 + 0.5 * sin(iTime * 1.03 + artUV.x * 10.0))
                      * 0.050 * artFade * bgMask * faceProtect * faceProtect;
    col += vec3(0.62, 0.70, 0.68) * (hairSheen + ribbonSheen + sleeveSheen);

    // --- 4. Premultiplied output; glyph alpha is unchanged -----------------
    col = clamp(col, 0.0, 1.0);
    fragColor = vec4(col * term.a, term.a);
}
