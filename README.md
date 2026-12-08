# agy_crew

> **用 Gemini Pro（Neon）带 Codex + Claude 打配合的多模型研发协作小队**  
> *A lightweight, portable multi-agent workflow kit: Gemini Pro (Orchestrator) + Codex (`gpt-6.2-sol` / `gpt-6.2-astra`) + Antigravity Swarm (`Opus 5.5` / `Sonnet 5.5`).*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![CI](https://img.shields.io/github/actions/workflow/status/NearCai/agy_crew/ci.yml?label=CI)](.github/workflows/ci.yml)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20macOS-lightgrey.svg)](#快速安装与多端复用)

---

## 背景与致谢

本项目的核心协同理念与工程纪律深受**数字生命卡兹克**分享的多模型协同文章及 `CLAUDE.md` 实战经验启发，原文见：[卡兹克公众号原文](https://mp.weixin.qq.com/s/gwj0xLNHPfToQnQJN7IkMA)，在此向卡兹克的无私分享表示感谢！

原方案以高配 Claude Code 居中调度、Codex `gpt-6.2-astra` 承担主要编码；而在实际科研与开源维护中，许多开发者（包括我自己）**暂无独立的 Claude Code 账号**，手头主力是 **Gemini Pro 订阅（Antigravity 中的 Gemini 4 Neon）+ GPT / Codex 订阅额度**，仅在 Antigravity 内置通道里有少量珍贵的 Claude 额度。

因此，**`agy_crew`** 在吸收原文精髓的基础上，针对这一真实额度结构做了专门重构与护栏加固：

- **Gemini 4 Neon 站中间当 Orchestrator**：充分发挥 Gemini Pro 的大上下文与原生多模态优势，负责拆解需求、读论文、看实验图、核对 LaTeX 表格、定接口契约与验收交付。
- **Codex `gpt-6.2-sol (high)` 扛主力编码与常规审查**：把最耗 Token 的成块写代码与合并前常规代码审查交给 GPT 订阅中性价比最高的 `gpt-6.2-sol`，大幅降低主力订阅消耗。
- **Codex `gpt-6.2-astra (high)` 负责只读盲出与硬核攻坚**：大方案先用 `--plan`（`-s read-only`）独立盲出，不看 Neon 草稿防止锚定；遇到复杂算法/底层算子或高危文件跨模型深审时再升 Astra。
- **Antigravity 内置 Claude (`swarm` 锁模) 只打高杠杆仗**：`Sonnet 5.5` 负责前端 Demo 视觉与英文学术精修（由 Neon 精简交互文案并验收）；`Opus 5.5` 仅在顶级研究/架构瓶颈或论文 Reviewer #2 终审时按需拉起。

---

## 协同架构与四道硬护栏

```mermaid
flowchart TD
    U["你: 提出目标 / 重大决策拍板"] --> N["主控 Orchestrator: Gemini 4 Neon"]
    N -->|"大方案只读盲出 (不喂草稿)"| P["codex-worker --plan (gpt-6.2-astra high)"]
    N -.->|"顶级难题按需加码"| O["swarm: opus-worker (Opus 5.5)"]
    P --> N
    O --> N
    N -->|"接口定死的独立模块 (-p code)"| C["codex-worker (gpt-6.2-sol high, worktree+断网)"]
    C -->|"复杂算子/Sol受阻 (-p hard)"| H["codex-worker -p hard (gpt-6.2-astra high)"]
    N -->|"前端 Demo / UI 组件"| S["swarm: sonnet-worker (Sonnet 5.5)"]
    S -->|"Neon 去黑话/精简文案+视觉验收"| N
    N -->|"合并/实验/PR 前强制审查"| R["codex-worker --review (sol high / 高危 astra high)"]
    R -->|"两级分类 (Blocker vs Suggestion), 最多2轮"| N
    N -->|"实证通过 + 纠错转守卫"| U
```

| 角色 | 运行模型 & 通道 | 额度定位 | 核心职责 |
| :--- | :--- | :--- | :--- |
| **总控 Orchestrator** | **Gemini 4 Neon (High)** | Gemini Pro 主力 | 需求拆解、读论文/看图/核数、定接口与验收标准、调度下属模型、亲自读 Diff 跑测试 |
| **主力编码 & 一审门禁** | **Codex `gpt-6.2-sol (high)`** | GPT 订阅主力 | 成块模块开发（PyTorch/数据处理/脚本/后端）与合并前常规代码审查 |
| **盲出方案 & 硬核攻坚** | **Codex `gpt-6.2-astra (high)`** | GPT 订阅高阶 | `--plan` 只读盲出方案、`-p hard` 复杂算法攻坚、`-p review-deep` 高危文件跨模型深审 |
| **前端视觉 & 英文精修** | **Claude Sonnet 5.5 High** | AGY 内置额度 | 前端 Demo 视觉与组件（Neon 负责去“机器味”文案精简）、LaTeX 英文润色 |
| **顶级难点 & Reviewer #2** | **Claude Opus 5.5 High** | AGY 稀缺额度 | 疑难 Bug 会诊、重大架构瓶颈盲出、顶会投稿/Rebuttal 严苛挑刺 |

**四道护栏（弥补主控粗心短板）**：
1. **强制审查门禁**：非琐碎改动合并或大实验开跑前必过 `codex-worker --review`；涉及数据划分防泄露、核心 loss/指标、批量删除或权限/发布时升 `-p review-deep`（Astra 跨模型审）。
2. **两级分类 + 两轮熔断**：只有带具体触发路径与严重后果的 `[BLOCKER]` 挡合入，`[SUGGESTION]` 仅记录；同一改动最多审 **2 轮**，超限即停机交由用户裁决。
3. **A→B 参照对齐 + 端到端实证**：新增或升级同类模块时用 `git grep` 扫全库代码、配置、画图脚本、README 与 LaTeX 表格一次改齐；交付前必读 Diff、跑最小闭环、实看 PNG/PDF 图、核对 `.tex` 零 `??`。
4. **纠错变守卫**：每次被纠正或审阅打回的错误，必须在同一次改动里转成断言、类型检查或守卫测试（存量违规记成欠账只减不增，新代码零容忍）。

---

## 目录结构

```text
~/.agents/
├── README.md                              # 本说明文档
├── LICENSE                                # MIT 开源协议
├── .gitignore                             # 防止密钥/备份/运行日志误提交
├── install.sh                             # 一键安装 / 体检(--check) / 卸载(--uninstall)
├── bin/
│   └── codex-worker                       # Codex 跨平台调度脚本 (Linux + macOS Bash 3.2+)
├── rules/
│   ├── GEMINI.md                          # Neon 主控全局规则 -> ~/.gemini/GEMINI.md
│   ├── AGENTS.md                          # Codex 全局规则    -> ~/.codex/AGENTS.md
│   └── PROJECT_AGENTS.template.md         # 单个科研/开源项目根目录 AGENTS.md 模板
├── agents/
│   ├── opus-agent.md                      # Opus 子 Agent 提示词  -> ~/.gemini/config/agents/opus-agent.md
│   └── sonnet-agent.md                    # Sonnet 子 Agent 提示词 -> ~/.gemini/config/agents/sonnet-agent.md
└── templates/
    └── codex-config.toml.example          # 脱敏版 ~/.codex/config.toml 模板
```

---

## 快速安装与多端复用

### 1. 在新机器（macOS / Linux 服务器）一键安装

```bash
# 1) 克隆本仓库到 ~/.agents
git clone https://github.com/NearCai/agy_crew.git ~/.agents

# 2) 一键建立软链（会自动把已有非软链规则文件备份为 .bak）
cd ~/.agents && ./install.sh

# 3) 运行体检确认一切就绪
./install.sh --check
```

- 若提示 `~/.local/bin` 不在 `$PATH` 中，将下面一行添加到 `~/.zshrc`（macOS）或 `~/.bashrc`（Linux）：
  ```bash
  export PATH="$HOME/.local/bin:$PATH"
  ```

### 2. 配置 Codex CLI 与 GPT 订阅 / API

- **Codex 二进制**：若机器上已安装 VS Code / Cursor 的 ChatGPT/Codex 扩展，`codex-worker` 会自动识别扩展内自带的 `codex` 二进制；若是纯终端服务器，可执行 `npm i -g @openai/codex`（或 `brew install codex`）。
- **认证与配置**：若直接使用官方 ChatGPT/GPT 订阅，运行 `codex login` 即可；若通过自定义 API 端点接入，可复制模板为 `~/.codex/config.toml` 后填入你的配置（**切勿把真实 Key 提交进 Git**）：
  ```bash
  cp ~/.agents/templates/codex-config.toml.example ~/.codex/config.toml
  chmod 600 ~/.codex/config.toml
  ```

### 3. 日后升级与卸载

```bash
# 同步最新规则与脚本（软链自动生效）
cd ~/.agents && git pull && ./install.sh --check

# 卸载并恢复原 .bak 文件
~/.agents/install.sh --uninstall
```

---

## 日常使用速查

### 在 Antigravity 里直接对 Neon 说

| 场景 | 对 Neon 怎么说 | 底层触发动作 |
| :--- | :--- | :--- |
| **大方案 / 新 Idea** | 「我想在模型里加 X，先别写代码，做个大方案讨论。」 | Neon 独立起草 + `codex-worker --plan`（Astra 只读盲出）→ 核实后输出共识/采纳/拒绝/待拍板项 |
| **顶级科研瓶颈** | 「这个问题很卡，拉一个 opus agent 一起盲出方案 / 帮我会诊。」 | `swarm` 锁 `claude-opus-5-5-high` 独立取证 + Neon 核实汇总 |
| **日常模块开发** | 「按定好的接口，把 `<模块>` 交给 Codex 写，并跑最小验证。」 | `codex-worker -p code -w`（`gpt-6.2-sol high`）→ Neon 读 diff、跑闭环、过审查 |
| **硬核编码 / Sol 卡壳** | 「这个算子比较硬 / Sol 没搞定，切 `hard` 档让 Astra 写。」 | `codex-worker -p hard -w`（`gpt-6.2-astra high`） |
| **前端 Demo / 工具 UI** | 「让 sonnet agent 帮我搭一个 `<工具>` 界面，交互和文案你把关。」 | `swarm` 锁 `claude-sonnet-5-5-high` 出视觉组件 → Neon 精简交互文案并实测 |
| **论文写作与审稿** | 「对照日志更新 `table1.tex` 并核查图表。」/「拉个 opus 当 Reviewer #2。」 | Neon 主写/看图/核数；终审按需拉 `Opus` 挑硬伤 |
| **合并前强制审查** | 「改完了，跑一遍审查准备合并。」（高危改动加「用深审」） | `codex-worker --review`（`sol high`）或 `-p review-deep`（`astra high`），最多 2 轮 |

### 终端手动调用 `codex-worker`

```bash
codex-worker --plan /path/to/repo "你的原始需求与背景"                  # 只读盲出方案 (astra high)
codex-worker -p code -w /path/to/repo "接口契约与验收标准"              # 主力编码 + worktree (sol high)
codex-worker -p hard -w /path/to/repo "复杂算法/重构任务书"             # 硬核升级 (astra high)
codex-worker --resume <SESSION_ID> "追加修改要求"                       # 续跑同一会话 (继承原模型)
codex-worker --review /path/to/repo --uncommitted                       # 常规两级审查 (sol high)
codex-worker --review -p review-deep /path/to/repo --base main          # 高危文件跨模型深审 (astra high)
```

### 新科研 / 开源仓库启用项目级规范

```bash
cp ~/.agents/rules/PROJECT_AGENTS.template.md ./AGENTS.md
```

---

## 安全与隐私说明

- 本仓库仅包含规则、模板与调度脚本，**不包含任何 API Key、自定义端点域名或个人服务器路径**。
- `codex-worker` 在执行编码、规划与审查时默认开启 `approval_policy="never"` 与 **`sandbox_workspace_write.network_access=false`**（禁止 Codex 子进程自行联网或修改工作区外文件），联网装包与 `git push` 严格留给主控在用户确认后执行。

## License

[MIT License](LICENSE)
