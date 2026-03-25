#!/usr/bin/env bash
# =============================================================================
# step2-implement.sh - Step 2: 编码实现 引导脚本
# =============================================================================
# 用法: bash scripts/step2-implement.sh
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}  Step 2: 编码实现                    ${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

# 检查前置条件
if [ ! -f "docs/requirements.md" ] || [ ! -f "docs/design.md" ]; then
    echo -e "${RED}前置条件未满足: 需要 docs/requirements.md 和 docs/design.md${NC}"
    echo "请先完成 Step 1（需求澄清与设计）。"
    echo "运行: bash scripts/step1-clarify.sh"
    exit 1
fi

echo -e "${GREEN}前置条件检查通过。${NC}"
echo ""

# 运行 cargo check
echo "检查当前编译状态..."
if cargo check 2>/dev/null; then
    echo -e "${GREEN}cargo check 通过${NC}"
else
    echo -e "${RED}cargo check 未通过，请先修复编译错误。${NC}"
    cargo check
    exit 1
fi

# 运行 cargo clippy
echo ""
echo "运行 clippy 检查..."
if cargo clippy -- -D warnings 2>/dev/null; then
    echo -e "${GREEN}cargo clippy 通过${NC}"
else
    echo -e "${RED}cargo clippy 有警告，建议修复。${NC}"
fi

echo ""
echo "请用 OpenCode 输入以下内容开始编码:"
echo ""
echo -e "${GREEN}\"开始编码\"${NC}"
echo ""
echo "AI 将引导你完成以下步骤:"
echo "  1. 根据设计文档拆解编码任务"
echo "  2. 逐模块生成代码（每生成一个暂停审查）"
echo "  3. 自动运行 cargo check 和 cargo clippy"
echo "  4. 使用检查清单确认代码质量 (templates/step2-implementation.md)"
echo "  5. 运行 'bash scripts/verify-checklist.sh 2' 验证检查清单"
echo "  6. 运行 'bash scripts/check-arch.sh' 检查架构约束"
