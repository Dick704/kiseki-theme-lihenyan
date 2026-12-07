# 离恨烟 · Li Hen Yan — Kiseki community theme

An ink-wash terminal theme for Kiseki Terminal v2. Cool grey-green chrome, a dai-blue
cursor, warm gold accents and a restrained live ink-mist shader over a cinematic key visual.

主题包位于 [`theme/`](./theme)：`manifest.json`、`tokens.json`、`LICENSE`、`CREDITS.md`、
`assets/`、`shaders/`、`previews/`，共 9 个文件。

## Install

```bash
kiseki theme install --local ./theme
kiseki use lihenyan
```

Once the Gallery entry is merged, the same theme installs by ID:

```bash
kiseki theme install lihenyan
```

## Theme facts

- Version `2.0.0`; category `terminal`; appearance `dark`; `minEngineVersion 2.0.0`
- Wallpaper `1920×1040` lossless PNG, `background-image-fit = cover`
- Shaders: GLSL + HLSL, declared profiles `eco` and `balanced`
- Font stack: Menlo → JetBrainsMono Nerd Font → Maple Mono NF CN (catalog IDs only, no font binaries)
- Fastfetch: 30×30 Braille logo, `離恨煙 / LI HEN YAN` header, 7 fields
- `kiseki theme validate` → `valid: true`, 9 files, `diagnostics: []`, 12/12 WCAG checks pass

## Licensing — read before redistributing

- Theme code, tokens and shader source are MIT (see [`LICENSE`](./LICENSE)).
- `theme/assets/wallpaper.png` is derived from Tencent's official key visual for
  《王者荣耀》/ Honor of Kings. `theme/assets/logo.txt` and `theme/previews/preview.png`
  are character-derived and are **excluded from the MIT grant**.
- Those artwork files are included under a separate permission confirmed by the project
  Owner on 2026-12-07, covering public redistribution of this package and its display in
  Kiseki Gallery. Copyright remains with Tencent; no rights beyond those uses are granted.
- `theme/manifest.json` declares `provenance.wallpaperOrigin: "licensed"` on that basis.

## Not included on purpose

Launchers, runtime configs, test reports and acceptance screenshots stay in the local
release directory and are deliberately excluded from this repository and from the
Gallery submission.
