# OpenClaw GitHub 发布技能

> [OpenClaw](https://github.com/openclaw/openclaw) 技能包：安全地将项目/技能发布到 GitHub 公共仓库，内置自动脱敏扫描。

## 这是什么

帮助 OpenClaw Agent 将本地项目安全发布到 GitHub 的自动化工具，核心能力：

- 🔍 **自动脱敏扫描** — 推送前检查 API key、私有 IP、本机路径、手机号、邮箱等敏感信息
- 🆕 **新建公仓** — 自动 `gh repo create --public`，从 SKILL.md / README.md 提取描述
- 🔄 **更新推送** — 检测 git remote，自动 commit & push
- 📦 **批量发布** — 一键推送 export 目录下所有仓库
- 🔗 **相关仓库互链** — README 中维护相关仓库表格

## 快速开始

### 发布单个项目

```bash
# 在项目目录下运行，自动检测 git remote
bash scripts/github-publish.sh

# 指定仓库
bash scripts/github-publish.sh owner/repo-name

# 自定义 commit message
bash scripts/github-publish.sh owner/repo-name "feat: 新增文档"
```

### 仅扫描不推送

```bash
bash scripts/sanitize-scan.sh /path/to/project
```

### 批量发布

```bash
bash scripts/batch-publish.sh ~/.openclaw/workspace/export/
```

## 脱敏规则

| 类型 | 检测模式 | 替换建议 |
|------|---------|---------|
| API Key | `sk-*`, `BSA*`, `Bearer *` | `REPLACE_ME` 或 `${ENV_VAR}` |
| 密码 | `password=`, `secret=` | 移除或占位符 |
| 私有 IP | `10.x`, `172.16-31.x`, `192.168.x` | `<LAN_IP>` |
| 本机路径 | `/Users/xxx/`, `/home/xxx/` | `$HOME` |
| 手机号 | 1xx xxxx xxxx | 移除 |
| 邮箱 | `*@*.com` | 移除 |

扫描发现泄漏时脚本会**阻止推送**并列出问题行。

## README 规范

每个发布的仓库 README 应包含：

1. 中文项目描述
2. 架构说明（如适用）
3. 快速开始步骤
4. 相关仓库链接表格
5. MIT 许可证

## 脚本一览

| 脚本 | 用途 |
|------|------|
| `scripts/github-publish.sh` | 新建或更新单个 GitHub 公仓 |
| `scripts/sanitize-scan.sh` | 脱敏扫描（可独立使用） |
| `scripts/batch-publish.sh` | 批量发布目录下所有仓库 |

## 环境要求

- `gh` CLI（已登录 GitHub）
- `git`
- `grep`, `sed`（macOS / Linux 标准工具）

---

## 相关仓库

| 仓库 | 说明 |
|------|------|
| [openclaw-five-layer-memory-skill](https://github.com/catgodtwno1/openclaw-five-layer-memory-skill) | 五层记忆栈 OpenClaw Skill |
| [openclaw-five-layer-memory-stack](https://github.com/catgodtwno1/openclaw-five-layer-memory-stack) | 五层记忆栈研究笔记与架构文档 |
| [openclaw-cognee-rollout](https://github.com/catgodtwno1/openclaw-cognee-rollout) | Cognee 部署指南与 sidecar 共存修复 |
| [openclaw-memos-server](https://github.com/catgodtwno1/openclaw-memos-server) | MemOS 服务端部署与插件开发 |

## 许可证

MIT
