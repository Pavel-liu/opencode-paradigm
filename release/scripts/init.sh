#!/usr/bin/env bash
# =============================================================================
# init.sh - 初始化 Rust 项目，复制协作范式模板和配置
# =============================================================================
# 用法: bash /path/to/opencode-paradigm/scripts/init.sh [目标目录]
# 默认目标目录: 当前目录
# =============================================================================

set -euo pipefail

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 脚本所在目录（范式脚手架根目录）
PARADIGM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="${1:-.}"

# 检查目标目录
if [ ! -d "$TARGET_DIR" ]; then
    echo -e "${RED}错误: 目标目录不存在: $TARGET_DIR${NC}"
    echo "用法: bash $0 [目标目录]"
    exit 1
fi

# 检查目标目录是否有 Cargo.toml（确认是 Rust 项目）
if [ ! -f "$TARGET_DIR/Cargo.toml" ]; then
    echo -e "${YELLOW}警告: 目标目录中没有 Cargo.toml，确认这不是一个 Rust 项目。${NC}"
    read -rp "继续? (y/N): " confirm
    if [[ "$confirm" != [yY] ]]; then
        echo "已取消。"
        exit 0
    fi
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
TEMPLATE_DIR="$PARADIGM_DIR/templates"
OPENCODE_TEMPLATE_DIR="$PARADIGM_DIR/opencode-template"
HOOKS_DIR="$PARADIGM_DIR/scripts/hooks"
SCRIPTS_DIR="$PARADIGM_DIR/scripts"

echo -e "${BLUE}=== AI 与人协作开发范式 (Harness Engineering 增强版) - 项目初始化 ===${NC}"
echo ""
echo "脚手架目录: $PARADIGM_DIR"
echo "目标项目:   $TARGET_DIR"
echo ""

# 复制函数：交互式确认，避免覆盖
copy_file() {
    local src="$1"
    local dest="$2"
    local desc="$3"

    if [ -f "$dest" ]; then
        echo -e "${YELLOW}文件已存在: $dest${NC}"
        read -rp "  覆盖? (y/N): " confirm
        if [[ "$confirm" != [yY] ]]; then
            echo -e "  ${GREEN}跳过${NC}"
            return 0
        fi
    fi

    cp "$src" "$dest"
    echo -e "${GREEN}[已复制]${NC} $desc -> $dest"
}

# 步骤 1：复制模板文件
echo -e "${BLUE}[1/5] 复制模板文件...${NC}"
mkdir -p "$TARGET_DIR/templates"

for f in "$TEMPLATE_DIR"/*.md; do
    if [ -f "$f" ]; then
        filename=$(basename "$f")
        copy_file "$f" "$TARGET_DIR/templates/$filename" "模板文件"
    fi
done

# 步骤 2：复制 AGENTS.md 和 agents/ 子指令目录
echo ""
echo -e "${BLUE}[2/5] 复制 AGENTS.md 和 Agent 指令文件...${NC}"
copy_file "$OPENCODE_TEMPLATE_DIR/AGENTS.md" "$TARGET_DIR/AGENTS.md" "AGENTS.md (路由表)"

mkdir -p "$TARGET_DIR/agents"
if [ -d "$OPENCODE_TEMPLATE_DIR/agents" ]; then
    for f in "$OPENCODE_TEMPLATE_DIR/agents"/*.md; do
        if [ -f "$f" ]; then
            filename=$(basename "$f")
            copy_file "$f" "$TARGET_DIR/agents/$filename" "Agent 指令"
        fi
    done
fi

# 步骤 3：复制验证脚本
echo ""
echo -e "${BLUE}[3/5] 复制验证脚本...${NC}"
mkdir -p "$TARGET_DIR/scripts"

SCRIPT_FILES="verify-checklist.sh check-arch.sh check-drift.sh check-entropy.sh progress.sh"
for script_name in $SCRIPT_FILES; do
    if [ -f "$SCRIPTS_DIR/$script_name" ]; then
        copy_file "$SCRIPTS_DIR/$script_name" "$TARGET_DIR/scripts/$script_name" "验证脚本"
        chmod +x "$TARGET_DIR/scripts/$script_name"
    fi
done

# 步骤 4：安装 Git Hooks
echo ""
echo -e "${BLUE}[4/5] 安装 Git Hooks...${NC}"
if [ -d "$TARGET_DIR/.git/hooks" ]; then
    for f in "$HOOKS_DIR"/*; do
        if [ -f "$f" ]; then
            filename=$(basename "$f")
            copy_file "$f" "$TARGET_DIR/.git/hooks/$filename" "Git Hook"
            chmod +x "$TARGET_DIR/.git/hooks/$filename"
            echo -e "${GREEN}[已设置权限]${NC} $filename"
        fi
    done
else
    echo -e "${YELLOW}未找到 .git/hooks 目录，跳过 Git Hook 安装。${NC}"
    echo "如需手动安装，运行: cp $HOOKS_DIR/* $TARGET_DIR/.git/hooks/"
fi

# 步骤 5：初始化 docs 目录
echo ""
echo -e "${BLUE}[5/5] 初始化 docs 目录...${NC}"
mkdir -p "$TARGET_DIR/docs"

# 创建空的进度文件模板（不覆盖已有的）
if [ ! -f "$TARGET_DIR/docs/.progress.json" ]; then
    cat > "$TARGET_DIR/docs/.progress.json" << 'PROGRESS_EOF'
{
  "project": "待填写",
  "paradigm_version": "2.0",
  "current_step": 0,
  "step1": { "status": "pending", "completed_at": null, "artifacts": [] },
  "step2": { "status": "pending", "completed_at": null, "tasks": [], "last_cargo_check": null, "last_cargo_clippy": null, "checklist_results": [] },
  "step3": { "status": "pending", "completed_at": null, "test_results": { "total": 0, "passed": 0, "failed": 0 }, "fr_coverage": {} },
  "step4": { "status": "pending", "completed_at": null, "version": null, "quality_checks": {} },
  "session_log": []
}
PROGRESS_EOF
    echo -e "${GREEN}[已创建]${NC} 进度文件 -> $TARGET_DIR/docs/.progress.json"
else
    echo -e "${GREEN}[跳过]${NC} 进度文件已存在"
fi

echo ""
echo -e "${GREEN}=== 初始化完成 ===${NC}"
echo ""
echo "已复制的内容:"
echo "  - AGENTS.md (精简路由表，~60 行)"
echo "  - agents/ (7 个按需加载的指令文件)"
echo "  - templates/ (10 个模板文件，含决策日志和反馈模板)"
echo "  - scripts/ (5 个验证脚本)"
echo "  - Git Hooks (pre-commit, commit-msg, pre-push)"
echo "  - docs/.progress.json (进度追踪)"
echo ""
echo "下一步:"
echo "  1. 编辑 AGENTS.md，填写项目信息"
echo "  2. 用 AI 工具（OpenCode / Claude Code）打开项目"
echo "  3. 输入\"开始需求分析\"，进入 Step 1"
echo ""
echo "可用的验证命令:"
echo "  bash scripts/progress.sh          # 查看进度"
echo "  bash scripts/verify-checklist.sh 1 # 验证 Step 1 检查清单"
echo "  bash scripts/check-arch.sh         # 检查架构约束"
echo "  bash scripts/check-drift.sh tests  # 检查需求-测试覆盖"
echo "  bash scripts/check-entropy.sh      # 检查代码熵"
