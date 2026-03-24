#!/usr/bin/env bash
# =============================================================================
# progress.sh - 查看和管理项目进度
# =============================================================================
# 用法: bash scripts/progress.sh [reset]
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

PROGRESS_FILE="docs/.progress.json"

# 子命令: reset
if [ "${1:-}" = "reset" ]; then
    if [ -f "$PROGRESS_FILE" ]; then
        read -rp "确认清除所有进度记录? (y/N): " confirm
        if [[ "$confirm" == [yY] ]]; then
            rm "$PROGRESS_FILE"
            echo -e "${GREEN}进度已清除。${NC}"
        else
            echo "已取消。"
        fi
    else
        echo "没有进度文件需要清除。"
    fi
    exit 0
fi

# 检查进度文件是否存在
if [ ! -f "$PROGRESS_FILE" ]; then
    echo -e "${YELLOW}未找到进度文件 ($PROGRESS_FILE)。${NC}"
    echo "进度文件将在 Step 1 完成后自动创建。"
    exit 0
fi

# 检查 jq 是否可用
if ! command -v jq &>/dev/null; then
    echo -e "${YELLOW}jq 未安装，显示原始 JSON：${NC}"
    cat "$PROGRESS_FILE"
    exit 0
fi

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}  项目进度报告                        ${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

# 项目名称
PROJECT=$(jq -r '.project // "未命名"' "$PROGRESS_FILE")
CURRENT=$(jq -r '.current_step // 0' "$PROGRESS_FILE")
echo -e "项目: ${GREEN}$PROJECT${NC}"
echo -e "当前步骤: Step $CURRENT"
echo ""

# 各步骤状态
status_icon() {
    case "$1" in
        completed) echo -e "${GREEN}✓${NC}" ;;
        in_progress) echo -e "${YELLOW}●${NC}" ;;
        pending) echo -e "○" ;;
        *) echo -e "?" ;;
    esac
}

for step in 1 2 3 4; do
    key="step${step}"
    STATUS=$(jq -r ".${key}.status // \"pending\"" "$PROGRESS_FILE")
    ICON=$(status_icon "$STATUS")

    case $step in
        1) NAME="需求澄清与设计" ;;
        2) NAME="编码实现" ;;
        3) NAME="测试验证" ;;
        4) NAME="交付发布" ;;
    esac

    echo -e "  $ICON Step $step: $NAME ($STATUS)"

    # Step 2 详情：显示模块进度
    if [ "$step" -eq 2 ] && [ "$STATUS" != "pending" ]; then
        TASK_COUNT=$(jq ".${key}.tasks // [] | length" "$PROGRESS_FILE")
        DONE_COUNT=$(jq "[.${key}.tasks // [] | .[] | select(.status == \"completed\")] | length" "$PROGRESS_FILE")
        if [ "$TASK_COUNT" -gt 0 ]; then
            echo -e "       模块进度: $DONE_COUNT / $TASK_COUNT"
        fi
    fi

    # Step 3 详情：显示测试结果
    if [ "$step" -eq 3 ] && [ "$STATUS" != "pending" ]; then
        TOTAL=$(jq ".${key}.test_results.total // 0" "$PROGRESS_FILE")
        PASSED=$(jq ".${key}.test_results.passed // 0" "$PROGRESS_FILE")
        if [ "$TOTAL" -gt 0 ]; then
            echo -e "       测试结果: $PASSED / $TOTAL 通过"
        fi
    fi
done

echo ""

# 最近会话日志
LOG_COUNT=$(jq '.session_log // [] | length' "$PROGRESS_FILE")
if [ "$LOG_COUNT" -gt 0 ]; then
    echo -e "${BLUE}最近活动:${NC}"
    jq -r '.session_log // [] | .[-3:] | .[] | "  [\(.timestamp)] \(.action)"' "$PROGRESS_FILE"
fi
