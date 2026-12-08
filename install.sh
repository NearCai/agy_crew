#!/usr/bin/env bash
set -euo pipefail

# Neon + Codex + Claude 多模型协作套件一键安装/检查/卸载脚本（兼容 Linux 与 macOS Bash 3.2+）
# 用法:
#   ./install.sh            安装或修复软链接（自动备份已有非软链文件为 .bak）
#   ./install.sh --check    只读体检（验证软链、依赖、codex 二进制与 config.toml）
#   ./install.sh --uninstall 卸载本套件创建的软链并恢复 .bak 备份

KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
MODE="install"

case "${1:-}" in
  "")            MODE="install" ;;
  --check)       MODE="check" ;;
  --uninstall)   MODE="uninstall" ;;
  -h|--help)     sed -n '4,8p' "$0"; exit 0 ;;
  *)             echo "Unknown option: $1" >&2; exit 2 ;;
esac

LINKS=(
  "rules/GEMINI.md|${HOME}/.gemini/GEMINI.md"
  "rules/AGENTS.md|${HOME}/.codex/AGENTS.md"
  "bin/codex-worker|${HOME}/.local/bin/codex-worker"
  "agents/opus-agent.md|${HOME}/.gemini/config/agents/opus-agent.md"
  "agents/sonnet-agent.md|${HOME}/.gemini/config/agents/sonnet-agent.md"
)

find_codex_bin() {
  if [[ -n "${CODEX_BIN:-}" && -x "${CODEX_BIN}" ]]; then
    echo "${CODEX_BIN}"
    return 0
  fi
  if command -v codex >/dev/null 2>&1; then
    command -v codex
    return 0
  fi
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$HOME" <<'PY'
import os, pathlib, platform, re, sys

home = pathlib.Path(sys.argv[1])
sys_name = platform.system().lower()
mach = platform.machine().lower()
plat_map = {
    ("linux", "x86_64"): "linux-x86_64",
    ("linux", "amd64"): "linux-x86_64",
    ("linux", "aarch64"): "linux-aarch64",
    ("linux", "arm64"): "linux-aarch64",
    ("darwin", "arm64"): "darwin-arm64",
    ("darwin", "x86_64"): "darwin-x64",
}
target_plat = plat_map.get((sys_name, mach), "")
roots = [
    home / ".vscode-server" / "extensions",
    home / ".vscode" / "extensions",
    home / ".antigravity-server" / "extensions",
    home / ".cursor-server" / "extensions",
    home / ".cursor" / "extensions",
]

def ver_key(path: pathlib.Path):
    parts = re.findall(r"\d+|[a-zA-Z]+", str(path))
    return [(0, int(p)) if p.isdigit() else (1, p) for p in parts]

candidates = []
for root in roots:
    if not root.is_dir():
        continue
    patterns = (
        [f"openai.chatgpt-*/bin/{target_plat}/codex", "openai.chatgpt-*/bin/*/codex"]
        if target_plat
        else ["openai.chatgpt-*/bin/*/codex"]
    )
    for pat in patterns:
        for p in root.glob(pat):
            if p.is_file() and os.access(p, os.X_OK):
                is_exact = 1 if (target_plat and p.parent.name == target_plat) else 0
                candidates.append((is_exact, ver_key(p), str(p)))

if candidates:
    candidates.sort(key=lambda x: (x[0], x[1]))
    print(candidates[-1][2])
PY
  fi
}

print_diagnostics() {
  local codex_path=""
  echo ""
  echo "=== 环境诊断 ==="

  if echo ":${PATH}:" | grep -q ":${HOME}/.local/bin:" || command -v codex-worker >/dev/null 2>&1; then
    echo "[OK]   PATH 已包含 ~/.local/bin (codex-worker 可直接调用)"
  else
    echo "[WARN] ~/.local/bin 不在当前 PATH 中；请将下面一行添加到 ~/.zshrc 或 ~/.bashrc："
    echo "       export PATH=\"\$HOME/.local/bin:\$PATH\""
  fi

  codex_path="$(find_codex_bin || true)"
  if [[ -n "$codex_path" ]]; then
    echo "[OK]   codex 二进制: ${codex_path}"
  else
    echo "[WARN] 未检测到 codex CLI；请安装 VS Code ChatGPT/Codex 扩展，或执行: npm i -g @openai/codex"
  fi

  if [[ -f "${HOME}/.codex/config.toml" ]]; then
    echo "[OK]   Codex 配置已存在: ~/.codex/config.toml"
  else
    echo "[WARN] 尚未配置 ~/.codex/config.toml；若使用自定义 API 端点，请参考模板创建并填入 Key（官方订阅可直接运行 codex login）："
    echo "       cp \"${KIT_DIR}/templates/codex-config.toml.example\" \"${HOME}/.codex/config.toml\""
  fi
}

do_install() {
  chmod +x "${KIT_DIR}/bin/codex-worker" "${KIT_DIR}/install.sh"
  mkdir -p "${HOME}/.local/bin" "${HOME}/.local/state/codex-worker" "${HOME}/.gemini/config/agents" "${HOME}/.codex"

  local entry rel dest src
  for entry in "${LINKS[@]}"; do
    rel="${entry%%|*}"
    dest="${entry#*|}"
    src="${KIT_DIR}/${rel}"

    if [[ ! -e "$src" ]]; then
      echo "[FAIL] 源文件缺失: ${src}" >&2
      exit 1
    fi

    mkdir -p "$(dirname "$dest")"
    if [[ -e "$dest" && ! -L "$dest" ]]; then
      if [[ ! -e "${dest}.bak" ]]; then
        mv "$dest" "${dest}.bak"
        echo "[BACK] 已备份原文件 -> ${dest}.bak"
      else
        rm -f "$dest"
      fi
    fi
    ln -sfn "$src" "$dest"
    echo "[LINK] ${dest} -> ${src}"
  done

  print_diagnostics
}

do_check() {
  local ok=1
  local entry rel dest src target codex_path=""

  echo "=== 套件自检 (${KIT_DIR}) ==="
  for entry in "${LINKS[@]}"; do
    rel="${entry%%|*}"
    dest="${entry#*|}"
    src="${KIT_DIR}/${rel}"
    if [[ -L "$dest" ]]; then
      target="$(readlink "$dest")"
      if [[ "$target" == "$src" && -e "$dest" ]]; then
        echo "[OK]   软链有效: ${dest} -> ${target}"
      else
        echo "[FAIL] 软链指向异常: ${dest} -> ${target} (期望 ${src})" >&2
        ok=0
      fi
    else
      echo "[FAIL] 缺少软链: ${dest}" >&2
      ok=0
    fi
  done

  for cmd in python3 git; do
    if command -v "$cmd" >/dev/null 2>&1; then
      echo "[OK]   依赖可用: $(command -v "$cmd")"
    else
      echo "[FAIL] 缺少基础依赖: ${cmd}" >&2
      ok=0
    fi
  done

  codex_path="$(find_codex_bin || true)"
  if [[ -n "$codex_path" ]]; then
    echo "[OK]   codex 二进制: ${codex_path}"
  else
    echo "[FAIL] 未找到 codex 二进制" >&2
    ok=0
  fi

  if [[ -x "${HOME}/.local/bin/codex-worker" ]]; then
    echo "[OK]   codex-worker 可执行"
  else
    echo "[FAIL] ~/.local/bin/codex-worker 不可执行" >&2
    ok=0
  fi

  if echo ":${PATH}:" | grep -q ":${HOME}/.local/bin:" || command -v codex-worker >/dev/null 2>&1; then
    echo "[OK]   PATH 包含 ~/.local/bin"
  else
    echo "[WARN] ~/.local/bin 尚未加入 PATH"
  fi

  if [[ -f "${HOME}/.codex/config.toml" ]]; then
    echo "[OK]   ~/.codex/config.toml 已存在"
  else
    echo "[WARN] ~/.codex/config.toml 缺失（请按 templates/codex-config.toml.example 配置）"
  fi

  [[ "$ok" -eq 1 ]]
}

do_uninstall() {
  local entry rel dest src target
  for entry in "${LINKS[@]}"; do
    rel="${entry%%|*}"
    dest="${entry#*|}"
    src="${KIT_DIR}/${rel}"
    if [[ -L "$dest" ]]; then
      target="$(readlink "$dest")"
      if [[ "$target" == "$src" || "$target" == "${KIT_DIR}/"* ]]; then
        rm -f "$dest"
        echo "[UNLINK] 已移除 ${dest}"
        if [[ -e "${dest}.bak" ]]; then
          mv "${dest}.bak" "$dest"
          echo "[RESTORE] 已恢复 ${dest} <- ${dest}.bak"
        fi
      fi
    fi
  done
}

case "$MODE" in
  install)   do_install ;;
  check)     do_check ;;
  uninstall) do_uninstall ;;
esac
