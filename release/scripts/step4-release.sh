#!/usr/bin/env bash
# =============================================================================
# step4-release.sh - Step 4: 交付发布 引导脚本
# =============================================================================
# 用法: bash scripts/step4-release.sh
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}  Step 4: 交付发布                    ${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

ERRORS=0

# 运行所有质量检查
echo "运行发布前质量检查..."
echo ""

echo -n "  cargo fmt --check ... "
if cargo fmt --check 2>/dev/null; then
    echo -e "${GREEN}通过${NC}"
else
    echo -e "${RED}未通过 (运行 cargo fmt 修复)${NC}"
    ERRORS=$((ERRORS + 1))
fi

echo -n "  cargo check ... "
if cargo check 2>/dev/null; then
    echo -e "${GREEN}通过${NC}"
else
    echo -e "${RED}未通过${NC}"
    ERRORS=$((ERRORS + 1))
fi

echo -n "  cargo clippy ... "
if cargo clippy -- -D warnings 2>/dev/null; then
    echo -e "${GREEN}通过${NC}"
else
    echo -e "${YELLOW}有警告 (建议修复)${NC}"
fi

echo -n "  cargo test ... "
if cargo test 2>/dev/null; then
    echo -e "${GREEN}通过${NC}"
else
    echo -e "${RED}未通过${NC}"
    ERRORS=$((ERRORS + 1))
fi

echo ""

if [ "$ERRORS" -gt 0 ]; then
    echo -e "${RED}质量检查未全部通过 ($ERRORS 项失败)，请修复后再发布。${NC}"
    exit 1
fi

echo -e "${GREEN}所有质量检查通过!${NC}"
echo ""

# 检查范式反馈
FEEDBACK_FILE="docs/.feedback.md"
if [ -f "$FEEDBACK_FILE" ]; then
    FB_COUNT=$(grep -c "^## FB-\|^### FB-" "$FEEDBACK_FILE" 2>/dev/null || echo "0")
    if [ "$FB_COUNT" -gt 0 ]; then
        echo -e "${BLUE}检测到 $FB_COUNT 条范式改进建议。${NC}"
        echo "在 AI 工具中输入 \"审核范式改进\" 查看详情。"
        echo ""
    fi
fi
echo "请用 OpenCode 输入以下内容开始发布准备:"
echo ""
echo -e "${GREEN}\"准备发布\"${NC}"
echo ""
echo "AI 将引导你完成以下步骤:"
echo "  1. 分析 git 提交历史，生成 CHANGELOG"
echo "  2. 建议版本号增量"
echo "  3. 生成发布摘要（版本号 + 变更 + 检查结果）"
echo "  4. 使用检查清单逐项确认 (templates/step4-release.md)"
echo "  5. 辅助执行发布命令（需人工确认）"
echo "  6. 运行 'bash scripts/verify-checklist.sh 4' 验证发布清单"
echo "  7. 审核范式改进建议 (docs/.feedback.md)"
