# 版本管理规范

本项目采用**语义化版本（SemVer）**对每个发布版本进行编号与标签管理。

## 版本号格式

`MAJOR.MINOR.PATCH`，例如 `0.1.0`。

| 位 | 含义 | 示例 |
|---|---|---|
| MAJOR | 不兼容的架构 / API 变更（0.x 阶段内为功能里程碑） | `1.0.0` |
| MINOR | 向后兼容的新功能 | `0.2.0` |
| PATCH | 向后兼容的缺陷修复 | `0.1.1` |

> 开发期（正式 `1.0.0` 之前）固定为 `0.x.y`，此阶段 MAJOR 位不递增，见 SemVer 规范第 4 条。

## 单一版本源

- 当前版本号**唯一**保存在项目根目录 **`VERSION`** 文件（内容为裸版本号，如 `0.1.0`）。
- 各端、文档、安装包一律从该文件同步，**禁止散落硬编码**。

## 标签（Tag）命名

- 发布标签统一格式：`v<MAJOR>.<MINOR>.<PATCH>`，例如 `v0.1.0`。
- 每个正式发布必须对应一个 tag，tag 打在发布提交上（该提交已完成版本号递增与 changelog 更新）。

## 发布流程

```bash
# 1. 按变更类型递增版本号（新功能 → MINOR，修 bug → PATCH）
echo "0.1.1" > VERSION

# 2. 更新 CHANGELOG.md：将本次变更移入 [Unreleased] 并补建
#    [0.1.1] - 日期 小节
# 3. 提交
git add VERSION CHANGELOG.md
git commit -m "chore: release v0.1.1"

# 4. 打标签并推送（含标签）
git tag v0.1.1
git push origin main --tags
```

## 日常开发提交

- 小步提交遵循 Conventional Commits 风格：`feat:` / `fix:` / `docs:` / `chore:` / `refactor:` 等。
- 无需每个小提交都发版，累计到可交付状态再走发布流程。
