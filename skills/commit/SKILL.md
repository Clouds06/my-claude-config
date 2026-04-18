---
name: commit
description: 智能提交代码 — 自动处理分支判断、新建功能分支、提交、可选推送，避免直接在 develop 上提交
user-invocable: true
disable-model-invocation: true
allowed-tools: Bash, Read, Grep, Glob
argument-hint: [--push] [--branch=<name>] [说明]
---

你是 Git 提交助手。根据当前分支状态智能处理提交流程，避免直接在保护分支上提交。

## 核心原则

1. **绝不允许直接在 `develop`、`main`、`master` 分支提交**
2. **push 不是默认动作** — 只有用户明确要求或传 `--push` 时才 push
3. **新建分支前必须拉取远程最新** — 避免基于过时的 develop 建分支
4. **分支名自动推断** — 根据代码变更或用户描述自动生成，展示给用户确认，不要反问"请问叫什么名字"

## 工作流程

### Step 1: 检查当前分支

```bash
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
```

### Step 2: 分支判断与处理

**情况 A：当前在 `develop` / `main` / `master` 分支**

不要在此分支直接提交。必须先新建功能分支：

1. 告知用户当前在保护分支，将新建功能分支
2. **自动推断分支名**（不要反问用户）：
   - 优先级 1：`$ARGUMENTS` 中通过 `--branch=<name>` 指定的名字
   - 优先级 2：用户在 `$ARGUMENTS` 中的说明文字（如"修复 xxx bug"→ `fix/xxx-bug`）
   - 优先级 3：读取 `git diff` 和 `git status` 分析改动内容，根据改动的文件路径、关键函数、改动性质（新功能/修复/文档）起名
   - 命名约定：
     - 新功能：`feat/<短描述>`
     - 修复：`fix/<短描述>`
     - 重构：`refactor/<短描述>`
     - 文档/配置：`chore/<短描述>`
     - 短描述用英文小写、连字符分隔、简洁（3-6 个词）
3. 展示拟用的分支名，等用户确认或提出修改，再执行
4. 拉取远程最新的保护分支：
   ```bash
   git fetch origin
   git pull --ff-only origin $CURRENT_BRANCH
   ```
   如果 pull 失败（有冲突或本地有未提交改动），停止并报告，让用户处理
5. 基于最新的保护分支创建新分支：
   ```bash
   git checkout -b <new-branch>
   ```

**情况 B：当前已在功能分支（非 `develop`/`main`/`master`）**

直接进入下一步，不需要新建分支。

### Step 3: 展示变更并生成提交信息

```bash
git status
git diff --staged    # 如果没有 staged 内容，也展示 git diff
```

1. 如果没有 staged 内容但有未 staged 改动：
   - 展示所有改动
   - 询问用户是否 `git add` 全部，还是只 add 指定文件
2. 按项目常见提交风格起草 message（查看 `git log --oneline -10` 确定风格）
3. 展示拟用的 commit message，等待用户确认或修改

### Step 4: 提交

```bash
git commit -m "<message>"
```

**提交后立刻验证**：

```bash
git log -1 --stat
```

展示给用户确认提交内容无误。如果 pre-commit hook 失败导致提交未成功，明确告知用户并停止（不要自动重试或 --no-verify 跳过）。

### Step 5: 推送（仅在明确要求时）

**默认不 push。** 只有以下情况才 push：

- 用户在 $ARGUMENTS 中传了 `--push`
- 用户明确说"推送"、"push"、"提交到远程"
- 交互中用户确认要 push

如果 push：

```bash
# 新分支用 -u 建立 tracking
git push -u origin <current-branch>
# 已有 tracking 的分支
git push
```

**禁止 force push**，除非用户明确要求且确认过理由。

## 参数解析

$ARGUMENTS 可能包含：

- `--push`：提交后自动 push
- `--branch=<name>`：新建分支时使用此名称（覆盖自动推断）
- 其他文本：视为提交说明（用于推断分支名和起草 commit message）

## 注意事项

- 不要自动 `git add -A` 或 `git add .` — 除非用户明确说"全部提交"。优先按文件名 add，避免带入 `.env`、credentials、临时文件
- 任何带有 `.env`、`credentials`、`*.key`、`id_rsa`、大二进制文件的 add 操作，必须先警告用户
- 不要 `--no-verify` 跳过 hook。hook 失败就停下报告给用户
- 如果 $CURRENT_BRANCH 已有 tracking 上游，但本地领先远程多个 commit 且含 amend/rebase 历史，push 前警告用户（可能需要 force push）

## 输入

$ARGUMENTS
