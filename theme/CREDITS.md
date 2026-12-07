# Credits — 离恨烟 · Li Hen Yan（Release / 2.0.0）

## Artwork

- 母版：`公孙离-离恨烟` 官方专题页主视觉 JPG，**1920×882**，原始文件 `Gate2A/assets/raw/page-17225859491700.jpg`，SHA-256 `4984b86ac13ada4f4cf8a5d8a0211f8c07361c9bbd1ec2654709e0860537281f`。
- 版权归腾讯《王者荣耀》所有。公开再分发依据由项目 Owner 于 2026-12-07 完成权利核查后确认，
  覆盖本仓库的公开发布与 Kiseki Gallery 展示；许可文件由 Owner 保存，不随仓库公开。
- R6 只改壁纸的**明暗衔接**，继承 R5 的 UI02 构图、人物位置/尺寸和右侧原画清晰度；不重绘、不调色、不降低分辨率、不做高斯模糊、不使用 AI 放大。
- 左侧不再使用 wall6 的大面积纯色安全墙：以原画自身的墨迹/烟雾纹理为基础，使用连续的亮度场把左侧压到可读曝光，同时保留左侧白人物的头、手、衣袖和红绸。亮度场按原画面亮度自适应，暗部保留纹理，亮部适度压低，过渡区间约 `x=0.28–0.72`，并带低幅低频扰动，避免固定垂直分界。
- 最终 R6e 曝光场参数：base gain `0.80 → 1.00`；亮部压缩 `0.62`；文本保护区软阴影 `0.62`；左侧 20% 亮度均值 `15.03`、标准差 `6.93`（R5 wall6 为 `12.36`、标准差 `0`）。过渡是静态壁纸生成阶段的曝光场，不是实时 Shader、不是高斯模糊；没有新增运行时负担。
- 输出：`assets/wallpaper.png`，**1920×1040**，无损 PNG。官方母版仍为 1920×882；16:10 画布存在约 1.16–1.33× 空间归一化，不是原生 4K。

## Shader

- `shaders/live.glsl` / `shaders/live.hlsl`：**继承 R5，原样冻结**，未修改一个字节。
- R5 的真实取舍保留：`warpMix = 0.0`，不做 `iChannel0` 位移采样（真实 Ghostty 会重影）；只保留墨雾、金饰原位脉冲和发丝/红绸/衣袖原位 sheen。
- 未修改 Kiseki、Ghostty 或官方校验器；未引入视频播放器、外部辅助层或额外运行时。

## Frozen UI

- `assets/logo.txt`：R5 同款 30×30 Braille「離恨煙」，7,119 B，319 TrueColor SGR；未改。
- Fastfetch、Prompt、ANSI 色板、字体、排版继承 R5；`tokens.json` 未改。
- R6 仅替换 `assets/wallpaper.png`、`previews/preview.png`、`manifest.json` 的版本/副标题和本文件。

## License

MIT for the theme code and shader. The artwork remains © Tencent / 王者荣耀 and is outside that MIT grant; it is included under the separate permission recorded below, which does not transfer copyright.

## Release-03A

- `assets/wallpaper.png`：**零改动**。SHA-256 = `aba0a638fd16c78ded907efaf8c281c4b35c1ef58bfcab25ef90928b7de7df4a`（与 R6 / Release-02 已认可版本逐字节一致，未裁切、未重编码、未调色、未遮罩）。
- `shaders/live.glsl`：仅改 1 个函数 `lhy_art_uv()`。原实现按 `min(aspect/artAspect,1)` 压缩，与 Ghostty `cover` 的真实映射方向相反，非 1920×1040 比例时效果贴图会漂移；03A 改为精确逆变换（宽窗裁上下、窄窗裁左右），其余效果代码逐字保留。
- `tokens.json`、`assets/logo.txt`、`previews/*`、`prompt/fastfetch` 产物、字体、色板：未改。
- 未引入额外运行时；仍为 Kiseki 2.1.0-beta.1 + Ghostty 1.4.0。

## Release-03B-01

- 仅 Fastfetch 声明式配置更新：标题改为「離恨煙 / LI HEN YAN」，字段改为 用户/系统/终端/设备/处理器/内存/运行时间，统一 9 列标签栏与 `│` 分隔符；标签 #93B3AD、信息 #D8E0DC、标题 #C7D8D2、分隔 #526661；关闭行折返（`disableLinewrap`）、百分比三档色统一为 #D8E0DC。
- 壁纸、logo.txt、shader、prompt、色板、字体、窗口装饰、Ghostty/Kiseki 均未改动（与 03A 逐字节一致，见 SHA256SUMS.txt）。
- Fastfetch 配置位于运行目录 `runtime/config/kiseki/generated/fastfetch.jsonc`，不写回主题 tokens；重新 `kiseki use` 会覆盖，需要重新套用。

## Release-03B-01-Final

- Fastfetch 标题与字段名迁入官方主题配置（`tokens.json` → `overrides.fastfetch.headerTitle` / `fieldLabels`），主题包自身即可表达标题与字段命名，不再依赖 03A。
- 官方 Schema 的 `overrides.fastfetch` 仅支持 `logoPath` / `headerTitle` / `fieldLabels` 三项，无法表达逐字段颜色、分隔符、标签列宽、`disableLinewrap` 与百分比三档色；完整排版以随包运行目录内的声明式配置 `runtime/fastfetch/fastfetch.jsonc` 交付（不被 `kiseki use` 覆盖）。
- 壁纸、`assets/logo.txt`、shader、prompt、色板、字体、窗口装饰、Ghostty/Kiseki 均未改动。

## Release-03B-02

- Prompt 改为官方 `cinematic-line` 预设：`badgeText`/`consoleTitlePrefix` = 離恨煙，`promptSymbol` = ❯，`errorLabel` = 执行失败；`segmentColors.pathFg` = #93B3AD、`gitFg` = #B6A582。
- 徽章与辅助线条颜色由调色板 `semantic.info` / `surfaces.surface2` 派生，官方 Schema 无独立键；未改全局色板。
- 壁纸、Logo、Shader、Fastfetch、字体、窗口装饰、Kiseki/Ghostty 未改。

## Release-03B-03

- 统一水墨色彩系统，仅改 `tokens.json` 的 9 个共享色值：`surfaces.surface2` / `ui.windowFrame` / `ui.border` 由 #55383B 改为 #526661（含 `windowFrameUnfocused` #24191B → #2F3735）；`semantic.info` 由 #62C6F2 改为 #C7D8D2；`accents.tertiary`、`ansi.blue`、`syntax.property` 改用黛蓝 #7FA8B8，`ansi.brightBlue` 改为 #A9C8D2。
- 目的：让 Prompt 徽章、终端线条与已认可的 Fastfetch 面板（标题 #C7D8D2、分隔 #526661）统一，同时保留目录/属性/ANSI blue 的蓝色语义。
- 壁纸、Logo、Shader、Prompt 结构、Fastfetch 排版、字体、窗口透明度与模糊、自适应机制均未改；未改生成器，未引入额外运行时。

## Release-03B-04

- 字体栈由 `Menlo → JetBrainsMono Nerd Font` 调整为 `Menlo → JetBrainsMono Nerd Font → Maple Mono NF CN`，仅新增简体/繁体中文回退；字号、行高、字重、连字与窗口网格不变。
- 直接以 Maple Mono NF CN 为主字体时，其单元格宽高比约 0.41，现有 30×30 Braille 宋体 Logo 会被纵向拉伸约 17%，且 12pt/1.28 会把 34 行窗口压到 30 行；按红线回退，保留 Menlo 的拉丁/Braille 度量，只让 Maple 接管 Han 字形。
- 壁纸、Logo、Shader、Prompt、Fastfetch 排版、色板、窗口装饰与透明度均未改；未打包字体文件，未改系统字体。

## Release-03B-05

- 仅改官方主题声明 `tokens.json`：`overrides.terminal.cursorShape` 由 `block` 改为 `bar`（细竖线光标）；`palette.interaction.cursor` 由暖金 #D9C08A 改为既有黛蓝 #7FA8B8；`selectionBg/Fg` 改为既有冷灰 #2F3735 / 文本主色 #EDEDED；`matchBg/Fg` 改为既有灰青 #526661 / #FFF7F2；`ui.windowFrame`、`ui.border` 弱化为 #2F3735，`ui.borderFocused` 由橙 #F06A22 改为灰青 #526661，`ui.tabActiveBg` 提升为 #2F3735，`ui.windowFrameUnfocused` 降为 #171214。
- 未新增全局色板：所有新引用值均来自 03B-03 已验收的 `surfaces`/`accents` 既有色值；未改壁纸、Logo、Shader、Prompt、Fastfetch、字体栈、字号、行高、窗口透明度、壁纸不透明度、模糊或 Kiseki/Ghostty 全局配置。
- Ghostty 生成器只消费 `interaction.cursor/cursorText/selectionBg/selectionFg` 与 `overrides.terminal.cursorShape/cursorBlink/macosTitlebarStyle`；`ui.*` 与 `interaction.match*` 不被 Ghostty 输出。分屏分隔线、搜索高亮、macOS 原生标签栏/窗口边框不在官方主题声明范围内，保持宿主原生行为，未用启动器配置伪装。
- manifest `version` 1.7.3 → 1.7.4。


## Release-Final (2.0.0-rc.1)

- Integration baseline: `GateRelease03B-05` frozen visual PASS. No UI redesign and no wallpaper re-processing in this release. `assets/wallpaper.png` remains byte-identical to Release-03A: SHA-256 `aba0a638fd16c78ded907efaf8c281c4b35c1ef58bfcab25ef90928b7de7df4a`.
- `assets/logo.txt` remains byte-identical: SHA-256 `94e80c25aef436b694c5b2b58a3d30e2111e2380ec1293a6bb9159cb245896a3`.
- Shader source remains byte-identical: `shaders/live.glsl` SHA-256 `944692400134eec9f5d58469fd4a5c38d480b20c07d092dcd8a149bd6e99a647`; `shaders/live.hlsl` SHA-256 `e5da2cde182918072937b919028d0e25e014a1e22a77d296b3c63f49f1d50027`.
- `tokens.json` remains byte-identical to Release-03B-05: SHA-256 `0cd150a8ca800aa293857d40df0e03e37ed9a0c55a6cafffcad74c67338059aa`.
- Only release metadata and documentation were updated: manifest version `1.7.4 → 2.0.0-rc.1`; LICENSE clarified to exclude wallpaper/logo/preview from MIT; CREDITS updated. No new artwork, no new shader, no new palette, no UI iteration.
- Public Gallery eligibility at rc.1: **BLOCKED** — kept here as audit history.
- No upload, public repository, or PR was performed at rc.1.

## Release 2.0.0 — licensing update (2026-12-07)

- The project Owner completed a rights review and confirmed that public redistribution of the wallpaper, logo and preview is permitted for this repository and for display in Kiseki Gallery. The permission documentation is retained by the Owner and is not republished here.
- `manifest.provenance.wallpaperOrigin` changed from `none` to `licensed`. No artwork, logo, preview, shader, font or palette byte was modified.
- `manifest.version` changed from `2.0.0-rc.1` to `2.0.0`.
- Copyright in the underlying key visual remains with Tencent and the respective rights holders. The permission does not transfer copyright and grants no rights beyond public redistribution of this package and its Gallery display.
