# Terminal Finder（Alfred 工作流）

把当前 **Finder / Path Finder** 的目录在 **Terminal / Ghostty** 中打开，或把当前 **Terminal / Ghostty** 的目录在 **Finder / Path Finder** 中打开。

本仓库基于 `LeEnno/alfred-terminalfinder`（MIT）整理而来，并加入/保留了 **Ghostty** 相关动作；当前目录就是 Alfred 的工作流目录结构（包含 `info.plist`）。

## 使用方式（关键词）

- `ft`: Finder → Terminal — Open current Finder directory in Terminal
- `tf`: Terminal → Finder — Open current Terminal directory in Finder
- `fi`: Finder → Ghostty — Open current Finder directory in Ghostty
- `if`: Ghostty → Finder — Open current Ghostty directory in Finder
- `pt`: PathFinder → Terminal — Open current Path Finder directory in Terminal
- `tp`: Terminal → Path Finder — Open current Terminal directory in Finder
- `pi`: Path Finder → Ghostty — Open current Path Finder directory in Ghostty
- `ip`: Ghostty → Path Finder — Open current Ghostty directory in Path Finder

## 安装

1. 从 Releases 下载 `.alfredworkflow` 并双击导入 Alfred。
2. 或在本仓库目录运行打包脚本生成 `.alfredworkflow`（见下方）。

## 打包导出

运行 `./scripts/package.sh`，产物输出到 `dist/terminal-finder-ghostty.alfredworkflow`。

## 自动发布（GitHub Actions）

本仓库已配置：当你 push tag（例如 `v1.7.0`）时，自动打包并创建 GitHub Release，上传 `dist/*.alfredworkflow`。

## 一键发版（本地脚本）

运行 `./scripts/release.sh 1.7.1 --push` 会自动：

- 更新 `info.plist` / `update.json` 里的版本与链接
- 打包生成 `dist/terminal-finder-ghostty.alfredworkflow`
- `git commit` + `git tag v1.7.1` + 推送 `main` 与 tag（从而触发 GitHub Actions 发布 Release）

如果你把仓库发布到别的 GitHub 地址，请同步更新（本仓库默认指向 `zxcvbnmzsedr/alfred-terminal-finder-ghostty`）：

- `info.plist` 里的 `bundleid` 与 `webaddress`
- `update.json` 里的 `download_url` 与 `remote_json`

## 兼容性与注意事项

- 依赖 macOS 的 **AppleScript** 与 **System Events** 自动化权限。
- Ghostty 默认路径写死为 `/Applications/Ghostty.app`，若你的安装路径不同，需要在 `info.plist` 内对应 AppleScript 动作里修改。

---

# English

Alfred workflow to open current Finder/Path Finder directory in Terminal/Ghostty and vice versa.

This repo is based on `LeEnno/alfred-terminalfinder` (MIT) and keeps the Alfred workflow folder layout (includes `info.plist`).
