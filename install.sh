#!/usr/bin/env bash
set -euo pipefail

# Doc-Driven Agent Skills Installer
# Target directory defaults to Antigravity global skills directory (~/.gemini/config/skills)

TARGET_DIR="${1:-$HOME/.gemini/config/skills}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "🚀 Installing Doc-Driven Skills to: $TARGET_DIR"
mkdir -p "$TARGET_DIR"

for skill_dir in "$SCRIPT_DIR"/skills/*; do
  if [ -d "$skill_dir" ]; then
    skill_name="$(basename "$skill_dir")"
    echo "  -> Installing skill: $skill_name"
    mkdir -p "$TARGET_DIR/$skill_name"
    cp -r "$skill_dir"/* "$TARGET_DIR/$skill_name/"
  fi
done

echo "✅ All 5 skills successfully installed!"
echo "Available skills:"
echo "  - /doc-init        : 初始化文档体系与历史会话挖掘"
echo "  - /doc-spec        : 需求设计与架构决策 (PRD + ADR)"
echo "  - /doc-review      : 经验驱动对抗审查与记忆沉淀"
echo "  - /doc-acceptance  : 验收手册生成与用户签字门禁"
echo "  - /doc-quickfix    : 极速快修通道与 Docker 联调"
