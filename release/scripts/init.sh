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

echo -e "${BLUE}=== AI 与人协作开发范式 - 项目初始化 ===${NC}"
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
echo -e "${BLUE}[1/3] 复制模板文件...${NC}"
mkdir -p "$TARGET_DIR/templates"

for f in "$TEMPLATE_DIR"/*.md; do
    if [ -f "$f" ]; then
        filename=$(basename "$f")
        copy_file "$f" "$TARGET_DIR/templates/$filename" "模板文件"
    fi
done

# 步骤 2：复制 AGENTS.md
echo ""
echo -e "${BLUE}[2/3] 复制 AGENTS.md...${NC}"
copy_file "$OPENCODE_TEMPLATE_DIR/AGENTS.md" "$TARGET_DIR/AGENTS.md" "OpenCode 配置"

# 步骤 3：安装 Git Hooks
echo ""
echo -e "${BLUE}[3/3] 安装 Git Hooks...${NC}"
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

echo ""
echo -e "${GREEN}=== 初始化完成 ===${NC}"
echo ""
echo "下一步:"
echo "  1. 编辑 AGENTS.md，填写项目信息"
echo "  2. 用 OpenCode 打开项目"
echo "  3. 输入\"开始需求分析\"，进入 Step 1"
