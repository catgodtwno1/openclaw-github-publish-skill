---
name: github-publish-skill
description: Publish or update OpenClaw skills and projects to GitHub public repositories with automatic sanitization. Use when user says "push to GitHub", "publish to GitHub", "create a public repo", "update the repo", "推送到 GitHub", "发布公库", "建公仓", "更新仓库". Also handles desensitization scanning for API keys, private IPs, local paths, and credentials before any push.
---

# GitHub Publish Skill

Publish OpenClaw skills and project directories to GitHub public repositories with built-in sanitization.

## Workflow

### 1. Pre-publish Sanitization

Before any push, scan ALL files for sensitive content:

```bash
bash scripts/sanitize-scan.sh /path/to/project
```

**Blocked patterns:**
- API keys: `sk-*`, `BSA*`, `api_key=`, `apiKey:`
- Credentials: passwords, tokens, secrets
- Private IPs: `10.x.x.x`, `172.16-31.x.x`, `192.168.x.x`
- Local paths: `/Users/<username>`, `/home/<username>`
- Phone numbers: 11-digit sequences
- Email addresses

**Replacements:**
- API keys → `REPLACE_ME` or `${ENV_VAR_NAME}`
- Private IPs → `<LAN_IP>`
- Local paths → `$HOME` or `${HOME}`
- Credentials → remove or placeholder

### 2. Create New Repo

```bash
bash scripts/github-publish.sh owner/repo-name
```

The script will:
1. Run full sanitization scan — **blocks if leaks found**
2. `git init` + `git checkout -b main`
3. `gh repo create --public` with description from SKILL.md frontmatter (or README first heading)
4. `git add -A && git commit && git push`

### 3. Update Existing Repo

```bash
# Auto-detect from git remote
bash scripts/github-publish.sh

# With custom commit message
bash scripts/github-publish.sh owner/repo-name "feat: add new docs"
```

### 4. Batch Update Multiple Repos

```bash
bash scripts/batch-publish.sh /path/to/export/dir
```

Iterates all subdirectories with `.git/`, runs sanitize + push on each.

## README Requirements

Every published repo MUST have a Chinese README containing:

1. **项目描述** — 一句话说清楚这是什么
2. **架构/原理** — 如有技术架构，用代码块画图
3. **快速开始** — 安装和使用步骤
4. **相关仓库** — 链接到其他相关公库（表格形式）
5. **许可证** — 默认 MIT

### README 模板

```markdown
# 项目名称

> 一句话描述。

## 这是什么

...

## 快速开始

...

## 相关仓库

| 仓库 | 说明 |
|------|------|
| [repo-name](https://github.com/owner/repo) | 描述 |

## 许可证

MIT
```

## Cross-linking

When publishing a repo that belongs to a family of related repos, add a "相关仓库" section to ALL related repos and push updates.

```bash
# Example: after creating a new repo, update siblings
for repo_dir in /path/to/export/repo-*; do
  # Append related repos table if missing
  # Push update
  bash scripts/github-publish.sh
done
```

## Safety Rules

1. **Never push without scanning** — always run sanitize-scan.sh first
2. **Review scan results** — false positives (like `REPLACE_ME` placeholders) are fine
3. **Block on any real leak** — script exits with error, lists offending lines
4. **Double-check after fix** — re-run scan to confirm clean
5. **git diff before push** — for updates, review what changed

## Script Reference

| Script | Purpose |
|--------|---------|
| `scripts/github-publish.sh` | Create or update a single GitHub repo |
| `scripts/sanitize-scan.sh` | Scan a directory for sensitive content |
| `scripts/batch-publish.sh` | Publish multiple repos in one go |
