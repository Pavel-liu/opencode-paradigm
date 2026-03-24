#!/usr/bin/env bash
# =============================================================================
# step3-test.sh - Step 3: 测试验证 引导脚本
# =============================================================================
# 用法: bash scripts/step3-test.sh
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}  Step 3: 测试验证                    ${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

# 运行测试
echo "运行 cargo test..."
if cargo test; then
    echo ""
    echo -e "${GREEN}所有测试通过!${NC}"
else
    echo ""
    echo -e "${RED}有测试失败，请检查并修复。${NC}"
    echo ""
    echo "常见修复方式:"
    echo "  - 运行 cargo test -- --nocapture 查看详细输出"
    echo "  - 运行 cargo test <test_name> 运行单个测试"
    exit 1
fi

echo ""
echo "请用 OpenCode 输入以下内容开始测试:"
echo ""
echo -e "${GREEN}\"开始测试\"${NC}"
echo ""
echo "AI 将引导你完成以下步骤:"
echo "  1. 根据需求文档生成测试用例清单"
echo "  2. 编写单元测试和集成测试"
echo "  3. 运行测试并报告结果"
echo "  4. 识别遗漏的测试场景"
echo "  5. 使用检查清单确认测试完整性 (templates/step3-checklist.md)"
echo "  6. 运行 'bash scripts/verify-checklist.sh 3' 验证检查清单"
echo "  7. 运行 'bash scripts/check-drift.sh tests' 检查需求覆盖"
