# 贡献指南

## 约定

- 保持修改最小化：只做与需求相关的改动。
- 避免引入额外依赖；优先用 Alfred 原生能力（Keyword + AppleScript）。
- 变更前先确认 `info.plist` 内没有硬编码个人路径、账号信息或密钥。

## 发布检查清单

- `LICENSE` 与来源/署名保留完整。
- `README.md` 更新关键词与兼容性说明。
- 如果你 fork 并准备单独发布：考虑修改 `info.plist` 的 `bundleid`，避免与上游或其他 fork 冲突。
