# agy_crew

> **无需 Claude 订阅，以 Antigravity Gemini Pro（Neon 主控）为核心 + GPT/Codex 订阅打配合的多模型科研与开源协作套件**  
> *A lightweight, portable multi-agent workflow kit powered by Antigravity Gemini Pro (Orchestrator) + Codex / GPT (`gpt-6.2-sol` & `gpt-6.2-astra`) — no standalone Claude subscription required.*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![CI](https://img.shields.io/github/actions/workflow/status/NearCai/agy_crew/ci.yml?label=CI)](.github/workflows/ci.yml)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20macOS-lightgrey.svg)](#快速安装与多端复用)

---

## 背景

在日常科研实验、论文代码编写与开源项目维护中，许多开发者**没有独立的 Claude Code 账号/订阅**，手头的主力就是 **Antigravity Gemini Pro（Neon）+ GPT / Codex 订阅**。

**`agy_crew`** 就是专为 **Gemini + Codex** 这一组合打磨的协同框架（**全程无需 Claude 订阅即可完整闭环**）：

- **Gemini 4 Neon 站中间当总控（也是“人话翻译官”）**：发挥 Gemini Pro 长上下文、多模态和自然沟通的优势，负责听懂需求、写论文、看图核数、调度 Codex，并把 Codex 返回的硬核工程信息**翻译成好懂的大白话**汇报给你，不带偏口癖。
- **Codex `gpt-6.2-sol (high)` 扛主力编码与常规审查**：把成块写代码（模型/数据处理/画图脚本/后端）和合并前审查交给性价比最高的 `gpt-6.2-sol`。
- **Codex `gpt-6.2-astra (high)` 负责方案盲出、方案核查与硬核攻坚**：用于 `--plan`（只读独立出方案）、`--check`（动手前核查 Neon 方案里的事实漏洞）、`-p hard`（复杂算法攻坚）与 `-p review-deep`（高危文件跨模型深审）。
- **科研代码与开源维护分流**：写科研/论文实验代码时**禁止堆砌过度检查和单元测试**，保持干净好迭代；维护开源项目时再顺应原仓库的 CI 与测试惯例。
- **极少量 Claude 补充（可选）**：仅当你用的 Antigravity 环境恰好带内置额度、且在极少数高杠杆场景（如顶会 Rebuttal 终审、前端 Demo 视觉）才按需拉起；**没有也完全不影响核心闭环**。

---

## 五场景协同与四道护栏

```mermaid
flowchart TD
    U["你: 提出需求 / 最终拍板"] --> N["主控 Orchestrator: Gemini 4 Neon<br/>(负责核实 + 翻译成人话汇报)"]
    N -->|"1. 各出一份方案 (--plan, 只读盲出)"| P["codex-worker --plan (gpt-6.2-astra high)"]
    N -->|"2. 帮我核查方案 (--check, 只读体检)"| K["codex-worker --check (gpt-6.2-astra high)"]
    N -->|"3. 派活写代码 (-p code / -p hard)"| C["codex-worker (sol high / 难题 astra high)"]
    N -->|"4. 审改动 (--review, 线索非指令)"| R["codex-worker --review (sol high / 高危 astra high)"]
    N -->|"5. 随便问 (--ask, 只读轻量咨询)"| A["codex-worker --ask (sol high / 难题 astra)"]
    P --> N
    K --> N
    C -->|"Neon 读改动 + 跑通最小闭环"| N
    R -->|"最多 2 轮 (--resume --round2)"| N
    A --> N
    N -->|"大白话结论 + 真实核对数字"| U
```

| 角色 | 运行模型 & 通道 | 订阅要求 | 核心职责 |
| :--- | :--- | :--- | :--- |
| **总控 & 翻译官** | **Gemini 4 Neon (High)** | Gemini Pro（必选） | 需求拆解、论文写作/看图/核数、调度 Codex、核实证据、把结果翻译成人话汇报 |
| **主力编码 & 审查 & 咨询** | **Codex `gpt-6.2-sol (high)`** | GPT / Codex（必选） | `-p code` 主力写代码、`--review` 常规审查、`--ask` 轻量咨询 |
| **方案盲出 & 核查 & 攻坚** | **Codex `gpt-6.2-astra (high)`** | GPT / Codex（必选） | `--plan` 独立方案、`--check` 核查主控方案、`--hard` 复杂算法、`-p review-deep` 深审 |
| **高杠杆补充** | **Claude Opus / Sonnet 5.5** | 可选（极少用） | 仅按需用于极难瓶颈、顶会 Rebuttal 终审或前端 Demo 视觉 |

**四道核心护栏**：
1. **口癖隔离与人话翻译**：Codex 返回的只是线索，Neon 严禁直接复读工程黑话或照搬其口吻，必须核实后用好懂的中文汇报。
2. **科研代码轻量不堆测试**：实验/论文代码默认不写单元测试、不堆参数防御模板，只跑 1-batch/1-epoch 最小闭环；仅在真实踩过坑且会悄悄毁实验处加极简 `assert`。
3. **只读核查与审查无否决权**：`--plan / --check / --review / --ask` 全程只读并带事后 `git status` 漂移检测；Codex 仅按 `[高/中/低]` 列同根因合并后的问题与具体触发路径，最多审 **2 轮**（第 2 轮 `--round2` 不翻旧账、不报低风险），放行权永远在 Neon 和你手里。
4. **A→B 参照对齐**：升级或新增同类模块时用 `git grep` 扫全库代码、配置、画图脚本与 LaTeX 表格一次改齐；交回图与表必亲自实看核数。

---

## 目录结构

```text
~/.agents/
├── README.md                              # 本说明文档
├── LICENSE                                # MIT 开源协议
├── .gitignore                             # 防止密钥/备份/运行日志误提交
├── CONTRIBUTING.md                        # 贡献规范与本地验证说明
├── .github/workflows/ci.yml               # Linux & macOS 自动化 CI
├── install.sh                             # 一键安装 / 体检(--check) / 卸载(--uninstall)
├── bin/
│   └── codex-worker                       # Codex 五场景跨平台调度脚本 (Linux + macOS Bash 3.2+)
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
| **各出一份方案** | 「我想在模型里加 X，先别写代码，也让 Codex 独立出一份方案。」 | Neon 独立起草 + `codex-worker --plan`（Astra 只读盲出）→ 核实后翻译成人话合并方案 |
| **帮我核查方案** | 「方案定好了，先让 Codex 帮我查一遍事实和风险再动手。」 | `codex-worker --check`（Astra 只读核对真实代码出入与高/中风险）→ Neon 核实汇报 |
| **派活写科研代码** | 「按定好的接口把这个实验模块交给 Codex 写，别堆单元测试和防御检查。」 | `codex-worker -p code -w`（`gpt-6.2-sol high`）→ Neon 读改动、跑 1-batch 试跑确认 |
| **硬核攻坚** | 「这个算子比较硬 / Sol 没搞定，切 `hard` 档让 Astra 写。」 | `codex-worker -p hard -w`（`gpt-6.2-astra high`） |
| **审改动** | 「改完了，让 Codex 审一下这次改动准备合并。」（高危改动加「用深审」） | `codex-worker --review`（`sol high`）或 `-p review-deep`（`astra high`），第 2 轮用 `--round2` |
| **随便问** | 「问问 Codex 这段报错 / 这个设计怎么看。」 | `codex-worker --ask`（只读轻量咨询，核实后用人话转述） |
| **论文写作与审图** | 「对照实验日志更新 `table1.tex`，检查一下新画的图。」 | Neon 主写、直接看图核数；仅在顶会投稿/Rebuttal 终审按需拉 `Opus` 挑刺 |

### 终端手动调用 `codex-worker`

```bash
codex-worker --plan /path/to/repo "你的原始需求与背景"                  # 1. 只读独立出方案 (astra high)
codex-worker --check /path/to/repo "你的完整方案与不要动的边界"         # 2. 只读核查方案 (astra high)
codex-worker -p code -w /path/to/repo "任务书（标明科研/开源）"         # 3. 主力编码 + worktree (sol high)
codex-worker -p hard -w /path/to/repo "复杂算法/重构任务书"             #    硬核升级 (astra high)
codex-worker --review /path/to/repo --uncommitted                       # 4. 常规审查 (sol high)
codex-worker --review -p review-deep /path/to/repo --base main          #    高危深审 (astra high)
codex-worker --ask /path/to/repo "卡壳报错或代码疑问"                   # 5. 轻量只读咨询 (sol high)
codex-worker --resume <SESSION_ID> --round2 "已修项与不改理由说明"      #    第二轮轻量复核
```

### 新科研 / 开源仓库启用项目级规范

```bash
cp ~/.agents/rules/PROJECT_AGENTS.template.md ./AGENTS.md
```

---

## 安全与隐私说明

- 本仓库仅包含规则、模板与调度脚本，**不包含任何 API Key、自定义端点域名或个人服务器路径**。
- `codex-worker` 在执行编码、规划、核查、审查与咨询时默认开启 `approval_policy="never"` 与 **`sandbox_workspace_write.network_access=false`**（禁止 Codex 子进程自行联网或修改工作区外文件），联网装包与 `git push` 严格留给主控在用户确认后执行。

---

## 致谢

本项目的协同理念、五场景分工与“线索而非指令”等工程纪律，主要学习并致敬**数字生命卡兹克**的公开分享：
- 公众号原文：[卡兹克的多模型协同实践与 CLAUDE.md](https://mp.weixin.qq.com/s/gwj0xLNHPfToQnQJN7IkMA)
- 官方开源项目：[KKKKhazix/khazix-skills (`agent-cast`)](https://github.com/KKKKhazix/khazix-skills/tree/main/agent-cast)

## License

[MIT License](LICENSE)
