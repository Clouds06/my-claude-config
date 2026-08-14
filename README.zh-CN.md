# my-claude-config

[English](./README.md) ｜ 中文

AI 辅助前端开发的 Claude Code 配置（TypeScript，部分 Go）：7 个工作流 skill、5 个 hook 脚本（挂在 3 个事件上），打包成可安装的插件。

## 安装

```
/plugin marketplace add Clouds06/my-claude-config
/plugin install ai-dev-workflow@my-claude-config
```

插件装不了 rules（Claude Code 只从你自己的配置目录读它们），这部分手动复制：

```
cp CLAUDE.md ~/.claude/CLAUDE.md
cp -r rules   ~/.claude/rules
```

## Skills

| Skill | 调用方式 | 做什么 |
|---|---|---|
| `analyze` | 自动 / `/analyze` | 出方案文档，改动点精确到 `file:line`，每个任务带验收标准 |
| `debug` | 自动 / `/debug` | 排序假设 → 插运行时日志 → 用真实数据定位 → 撤掉日志 |
| `review` | 自动 / `/review` | 按严重度分级，并检查改动有没有影响到别处：CSS 污染全局、共享 utils、全局状态、配置 |
| `buglog` | 自动 / `/buglog` | 从会话里提取已解决的 bug，落成 现象 / 排查 / 根因 / 方案 |
| `commit` | `/commit` | 拒绝保护分支，拉最新后再建分支，提交后验证是否真落地 |
| `mr` | `/mr` | 通过 `$GITLAB_HOST` 操作任意 GitLab 实例的 MR |
| `chrome-cdp` | 自动 / `/chrome-cdp` | 起 / 停 / 查一个专供 MCP 用的 Chrome（CDP 9222 + 独立 profile），自动化不碰日常浏览器 |

## Hooks

| Hook | 事件 | 拦截 | 行为 |
|---|---|---|---|
| `block-no-verify` | PreToolUse(Bash) | **是** | 带 `--no-verify` 的 git 命令直接拒绝执行 |
| `require-evidence` | Stop | **是** | 改了文件、声称完成、又没跑过任何检查时，把结论打回一次。`SKIP_EVIDENCE_GATE=1` 可跳过 |
| `config-protection` | PreToolUse(Edit\|Write) | 否 | 要改 lint / 格式 / 类型配置时提示一句：别为了消掉报错去放宽配置 |
| `console-warn` | PostToolUse(Edit\|Write) | 否 | 改完 JS/TS 文件后，把残留的 `console.log` / `debugger` 连行号列出来 |
| `desktop-notify` | Stop | 否 | 任务结束弹一个 macOS 通知 |

## MCP 用法

MCP 让模型能真的动手，而不是只能告诉你该点哪里。这个仓库不带 MCP 配置（里面会有各人的地址和凭据），但按使用量，值得配的是这几类：

| 类型 | 用来干什么 | 备注 |
|---|---|---|
| 浏览器（chrome-devtools / playwright） | 打开真实页面、点选元素、截图、读控制台报错 | 前端最值钱的一个。我三百多次调用几乎都在这上面 —— 让它自己去看渲染结果，比读代码猜快得多。配合上面 `chrome-cdp` 用独立 profile |
| 库文档（Context7 之类） | 按需注入最新版 API 签名 | 治「API 幻觉」。这类错多半不是模型笨，是它记忆里的版本旧了 |
| 设计稿（Figma） | 读组件结构和设计变量 | 比对着截图猜数值准。给参考图那条规则的配套工具 |
| 文档 / 知识库 | 把需求文档、笔记读进会话 | 省掉手动复制粘贴 |

几条经验：

- **能用 CLI 就别上 MCP。**如果一个 MCP 只是包了一层命令行，直接让模型跑命令更省 token、也更好排查。
- **MCP 的工具描述常驻在每个会话里**，装多了固定开销就上去了。按项目开，别全局全开。
- **认证会过期**（cookie、OAuth token），失败信息经常长得像功能坏了。排查先确认登录态。

## 几点说明

- 写在 rules 里的规则模型可能不照做，写成 hook 才是强制的。所以真正不能出错的事都放在 hook 里。
- 会改 git 状态或写远端的 skill（`commit`、`mr`）只能手动敲命令调用；其余只读代码或只写文档，允许模型自己判断要不要用。
- 每个 skill 的描述里都列了中英文触发词。之前没列，结果 `/mr` 被调用 45 次，`analyze` 只有 6 次 —— 不是后者不好用，是想不起来它存在。
- 五个 hook 都有可复现的 stdin 测试：喂一段 JSON 进去，断言退出码和输出。hook 本身也是代码，不测就不知道它有没有在跑。
- 让子 agent 干活前，先约定它要交什么能核对的东西（逐条对照表、测试输出、截图比对），否则只会收到一句「做完了」。见 `rules/delegation.md`。
- 改样式、做 UI 时给参考图或参考页面，别用文字描述审美。见 `rules/visual-work.md`。

## 目录

```
├── .claude-plugin/marketplace.json   # 让仓库可被一条命令安装
├── CLAUDE.md                         # 全局规则（手动复制）
├── rules/                            # code-conventions、debugging、delegation、
│                                     # git-workflow、pre-commit、visual-work
├── settings.json                     # 环境变量 + 启用的插件，不含密钥
└── plugins/ai-dev-workflow/          # 可安装的那半
```

## 限制

- 仅 macOS：`desktop-notify`、`chrome-cdp`
- `mr` 只支持 GitLab，没有 GitHub 版
- hook 需要 PATH 上有 `python3`
- `review` 和内置 review 有重叠，保留是为了影响范围检查

来自 515 个会话、约 6500 条交互的日常使用。MIT。
