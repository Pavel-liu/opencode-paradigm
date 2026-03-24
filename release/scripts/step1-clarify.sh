#!/usr/bin/env bash
# =============================================================================
# step1-clarify.sh - Step 1: 需求澄清与设计 引导脚本
# =============================================================================
# 用法: bash scripts/step1-clarify.sh
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}  Step 1: 需求澄清与设计              ${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""
echo "本步骤的目标："
echo "  - 明确功能需求和非功能需求"
echo "  - 完成技术方案设计"
echo "  - 输出: docs/requirements.md, docs/design.md"
echo ""

# 检查前置条件
if [ -f "docs/requirements.md" ] && [ -f "docs/design.md" ]; then
    echo -e "${GREEN}检测到已有需求文档和设计文档。${NC}"
    read -rp "是否查看并确认? (y/N): " confirm
    if [[ "$confirm" == [yY] ]]; then
        echo ""
        echo "--- requirements.md ---"
        head -20 docs/requirements.md
        echo ""
        echo "--- design.md ---"
        head -20 docs/design.md
        echo ""
        read -rp "确认需求已完整? (y/N): " confirmed
        if [[ "$confirmed" != [yY] ]]; then
            echo "请修改文档后重新运行此脚本。"
            exit 0
        fi
        echo -e "${GREEN}Step 1 确认完成。可以进入 Step 2（编码实现）。${NC}"
        exit 0
    fi
fi

echo "请用 OpenCode 输入以下内容开始:"
echo ""
echo -e "${GREEN}\"开始需求分析\"${NC}"
echo ""
echo "AI 将引导你完成以下步骤:"
echo "  1. 回答结构化问题（背景、功能、约束）"
echo "  2. 确认生成的需求文档 (templates/step1-requirements.md)"
echo "  3. 讨论技术设计方案"
echo "  4. 确认生成的设计文档 (templates/step1-design.md)"
echo "  5. 使用检查清单确认完整性 (templates/step1-checklist.md)"
echo ""
echo "完成后将文件保存到 docs/ 目录，再运行此脚本确认。"
echo ""
echo "提示: 完成后运行 'bash scripts/verify-checklist.sh 1' 验证检查清单。"
