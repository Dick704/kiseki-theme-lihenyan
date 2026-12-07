// ============================================================================
// Li Hen Yan — R5 native-JPG live shader (Windows Terminal layered background)
//
// The wallpaper is sampled independently from the text layer. All geometric
// effects are confined to the wallpaper half and the left reading column is
// excluded before any UV displacement. The output is exact Porter-Duff
// Source-Over so glyph pixels are never modified.
// ============================================================================

Texture2D shaderTexture : register(t0);
Texture2D imageTexture : register(t1);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
    float Time;
    float Scale;
    float2 Resolution;
    float4 Background;
};

float lhy_hash21(float2 p) {
    p = frac(p * float2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return frac(p.x * p.y);
}

float lhy_vnoise(float2 p) {
    float2 i = floor(p);
    float2 f = frac(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = lhy_hash21(i);
    float b = lhy_hash21(i + float2(1.0, 0.0));
    float c = lhy_hash21(i + float2(0.0, 1.0));
    float d = lhy_hash21(i + float2(1.0, 1.0));
    return lerp(lerp(a, b, f.x), lerp(c, d, f.x), f.y);
}

float lhy_fbm2(float2 p) {
    float n = 0.68 * lhy_vnoise(p);
    n += 0.32 * lhy_vnoise(p * 2.03 + float2(11.7, 5.3));
    return n;
}

float lhy_box(float2 p, float2 lo, float2 hi, float soft) {
    float2 a = smoothstep(lo - soft, lo + soft, p);
    float2 b = 1.0 - smoothstep(hi - soft, hi + soft, p);
    return a.x * a.y * b.x * b.y;
}

float lhy_ellipse(float2 p, float2 c, float2 r, float soft) {
    float d = length((p - c) / max(r, float2(0.001, 0.001)));
    return 1.0 - smoothstep(1.0 - soft, 1.0 + soft, d);
}

float4 main(float4 pos : SV_POSITION, float2 texcoord : TEXCOORD) : SV_TARGET {
    float texW, texH;
    shaderTexture.GetDimensions(texW, texH);
    float2 texSize = max(float2(texW, texH), float2(1.0, 1.0));
    float2 uv = saturate(pos.xy / texSize);
    float4 term = shaderTexture.Load(int3(pos.xy, 0));

    float imgW, imgH;
    imageTexture.GetDimensions(imgW, imgH);
    float2 imgSize = max(float2(imgW, imgH), float2(1.0, 1.0));
    float coverage, texelPerPx;
    float2 artUV = kiseki_wallpaper_uv(uv, texSize, imgSize, coverage, texelPerPx);

    float3 wall = imageTexture.Sample(samplerState, artUV).rgb;
    float narrow = kiseki_narrow_factor(texSize);
    float luma = dot(wall, float3(0.299, 0.587, 0.114));
    float artFade = smoothstep(0.52, 0.64, uv.x);

    // 1. Slow ink smoke only in dark ink areas.
    float2 sp = artUV * float2(2.15, 1.32);
    float smokeN = lhy_fbm2(sp + float2(Time * KISEKI_PARAM_SMOKE_SPEED,
                                       -Time * KISEKI_PARAM_SMOKE_SPEED * 0.62));
    float smoke = smoothstep(0.52, 0.80, smokeN);
    float smokeZone = lhy_box(artUV, float2(0.28, 0.16), float2(0.88, 0.94), 0.08);
    float smokeDark = 1.0 - smoothstep(0.13, 0.40, luma);
    smoke *= smokeZone * smokeDark * artFade * KISEKI_PARAM_SMOKE_OPACITY;
    float3 smokeColor = lerp(KISEKI_BASE_BG, float3(0.36, 0.50, 0.48), 0.36);
    wall = lerp(wall, smokeColor, saturate(smoke * 0.48));

    // 2. In-place gold ornament shimmer.
    float skin = smoothstep(0.01, 0.09, wall.r - wall.g)
               * smoothstep(0.01, 0.09, wall.g - wall.b)
               * smoothstep(0.42, 0.68, luma);
    float faceProtect = 1.0 - 0.92 * lhy_ellipse(artUV, float2(0.785, 0.325),
                                                  float2(0.085, 0.140), 0.22);
    float goldHue = smoothstep(0.09, 0.23, wall.r - wall.b)
                  * smoothstep(0.04, 0.15, wall.g - wall.b)
                  * smoothstep(0.20, 0.58, luma)
                  * (1.0 - 0.85 * skin);
    float goldHead = lhy_ellipse(artUV, float2(0.720, 0.165), float2(0.125, 0.095), 0.20);
    float goldChest = lhy_ellipse(artUV, float2(0.700, 0.390), float2(0.042, 0.052), 0.24);
    float goldWaist = lhy_ellipse(artUV, float2(0.645, 0.665), float2(0.095, 0.100), 0.20);
    float goldArm = lhy_ellipse(artUV, float2(0.575, 0.520), float2(0.032, 0.065), 0.24);
    float goldMask = goldHue * max(max(goldHead, goldChest), max(goldWaist, goldArm))
                   * faceProtect;
    float goldPulse = 0.55 + 0.45 * sin(Time * KISEKI_PARAM_GOLD_PULSE_HZ
                                       + artUV.x * 8.0 + artUV.y * 5.0);
    wall += KISEKI_ACCENT_PRIMARY * goldMask * goldPulse
          * KISEKI_PARAM_GOLD_GAIN * (0.35 + 0.65 * narrow);

    // 3. Combined local warp: hair / ribbon / sleeve. One extra sample.
    float hairZone = lhy_ellipse(artUV, float2(0.720, 0.255), float2(0.175, 0.250), 0.18);
    float hairDark = 1.0 - smoothstep(0.08, 0.30, luma);
    float hairWeight = hairZone * hairDark * faceProtect;

    float redMask = smoothstep(0.06, 0.22, wall.r - max(wall.g, wall.b));
    float ribbonWeight = max(
        lhy_box(artUV, float2(0.80, 0.29), float2(0.995, 0.80), 0.04),
        lhy_box(artUV, float2(0.45, 0.34), float2(0.63, 0.80), 0.05)
    ) * redMask * faceProtect;

    float sleeveZone = lhy_box(artUV, float2(0.54, 0.42), float2(0.80, 0.90), 0.06);
    float sleeveTone = smoothstep(0.25, 0.56, luma)
                     * (1.0 - smoothstep(0.78, 0.95, luma));
    float sleeveWeight = sleeveZone * sleeveTone * faceProtect;

    float hairW = hairWeight * 0.45;
    float ribbonW = ribbonWeight * 0.50;
    float sleeveW = sleeveWeight * 0.25;

    float2 hairVec = float2(
        sin(Time * KISEKI_PARAM_HAIR_SPEED + artUV.y * 9.0 + artUV.x * 4.0),
        cos(Time * KISEKI_PARAM_HAIR_SPEED * 0.73 + artUV.x * 7.0)
    ) * KISEKI_PARAM_HAIR_AMP;
    float2 ribbonVec = float2(
        sin(Time * KISEKI_PARAM_RIBBON_SPEED + artUV.y * 6.0 + 1.3),
        cos(Time * KISEKI_PARAM_RIBBON_SPEED * 0.81 + artUV.x * 5.0)
    ) * KISEKI_PARAM_RIBBON_AMP;
    float2 sleeveVec = float2(
        sin(Time * KISEKI_PARAM_SLEEVE_SPEED + artUV.x * 8.0),
        cos(Time * KISEKI_PARAM_SLEEVE_SPEED * 0.67 + artUV.y * 6.0)
    ) * KISEKI_PARAM_SLEEVE_AMP;

    float denom = max(hairW + ribbonW + sleeveW, 0.001);
    float2 warp = (hairVec * hairW + ribbonVec * ribbonW + sleeveVec * sleeveW) / denom;
    warp *= artFade;
    float2 warpUV = saturate(artUV + warp);
    float3 warped = imageTexture.Sample(samplerState, warpUV).rgb;
    // Geometric warp disabled for parity with the Ghostty GLSL runtime.
    float warpMix = 0.0;
    wall = lerp(wall, warped, warpMix);

    // 3b. In-place sheen: safe substitute for geometric sway.
    float hairSheen = hairWeight * (0.5 + 0.5 * sin(Time * 1.15 + artUV.y * 13.0))
                    * 0.075 * artFade * faceProtect * faceProtect;
    float ribbonSheen = ribbonWeight * (0.5 + 0.5 * sin(Time * 0.92 + artUV.y * 9.0 + 1.7))
                      * 0.095 * artFade * faceProtect * faceProtect;
    float sleeveSheen = sleeveWeight * (0.5 + 0.5 * sin(Time * 1.03 + artUV.x * 10.0))
                      * 0.050 * artFade * faceProtect * faceProtect;
    wall += float3(0.62, 0.70, 0.68) * (hairSheen + ribbonSheen + sleeveSheen);

    // 4. Porter-Duff Source-Over: text layer stays untouched.
    float bgOpacity = KISEKI_BG_OPACITY * lerp(0.28, 1.0, narrow) * coverage;
    float3 animBg = lerp(KISEKI_BASE_BG, saturate(wall), bgOpacity);
    float4 bgPremul = float4(saturate(animBg) * KISEKI_WINDOW_ALPHA, KISEKI_WINDOW_ALPHA);
    float4 outColor;
    outColor.rgb = term.rgb + bgPremul.rgb * (1.0 - term.a);
    outColor.a = term.a + bgPremul.a * (1.0 - term.a);
    return saturate(outColor);
}
