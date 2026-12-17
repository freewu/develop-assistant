# 项目官网（GitHub Pages）

`docs/` 是「开发助手」的项目官网，纯静态、无外部 CDN 依赖，由
`.github/workflows/pages.yml` 推送到 GitHub Pages：
<https://freewu.github.io/develop-assistant/>

## 文件

```
docs/
  index.html            单页官网（默认文案为简体中文，便于首屏与 SEO）
  .nojekyll             让 Pages 原样发布（不做 Jekyll 处理）
  assets/
    style.css           样式，配色取自应用自身的深 / 浅两套主题
    app.js              语言切换、主题切换、下载链接拼装（APP_VERSION 在文件顶部）
    logo.png / favicon*.png
    i18n/               五种语言包：zh-CN / zh-TW / en / ja / es
    screenshots/        应用截图（由脚本生成）
```

## 五种语言

界面语言：简体中文、繁體中文、English、日本語、Español。

- 文案全部放在 `assets/i18n/<语言>.json`，`index.html` 里用
  `data-i18n="键"`（文本）和 `data-i18n-attr="属性:键"`（属性，如 `alt` / `content`）引用。
- 新增文案时 **五个语言包都要补齐**；`{version}` 会被替换成 `app.js` 里的 `APP_VERSION`。
- 语言选择优先级：`?lang=` 参数 → localStorage → 浏览器语言 → 简体中文。

## 更新截图

截图由 `tool/screenshots/capture_test.dart` 用 `flutter_test` 渲染真实界面生成：

```bash
flutter test tool/screenshots/capture_test.dart
```

产物直接写入 `docs/assets/screenshots/`，覆盖同名 PNG 即可。界面改动后重新跑一次，
再看一眼生成的图。首屏轮播图按官网主题展示对应截图：深色主题用深色界面截图，
浅色主题用带 `-light` 后缀的浅色界面截图，两套都要一起更新。

## 本地预览

```bash
python -m http.server 8000 -d docs
# 打开 http://localhost:8000
```

## 发版时

1. 改 `docs/assets/app.js` 顶部的 `APP_VERSION`（与 `pubspec.yaml` /
   `lib/core/app_version.dart` 一致）。
2. 如果界面或数据规模有变化，重新生成截图并同步 `index.html` 里的统计数字。
