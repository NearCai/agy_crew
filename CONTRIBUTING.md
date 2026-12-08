# Contributing to agy_crew

欢迎提交 Issue 和 Pull Request 一起打磨这套多模型协作工作流！

## 贡献原则
1. **保持跨平台与零隐私泄漏**：所有脚本必须同时兼容 Linux 与 macOS（自带 Bash 3.2+），严禁包含绝对用户路径、API Key 或私有端点。
2. **规则精炼**：修改 `rules/GEMINI.md` 或 `rules/AGENTS.md` 时，只写「做什么 / 不做什么」，不写流水账；共有原则变动请两份同步更新。
3. **脚本与安装器改动必测**：提交前请在本地运行以下检查：

```bash
bash -n bin/codex-worker install.sh
./install.sh --check
```

## 提 PR 流程
1. Fork 本仓库并从 `main` 拉出特性分支。
2. 完成修改后确认 GitHub Actions CI（Linux & macOS 安装/卸载/卫生检查）全部通过。
3. 在 PR 描述中简要说明改动动机与实测情况。
