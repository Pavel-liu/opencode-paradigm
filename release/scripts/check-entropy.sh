#!/usr/bin/env bash
# =============================================================================
# check-entropy.sh - 代码熵检测：扫描代码库中的质量退化信号
# =============================================================================
# 用法: bash scripts/check-entropy.sh [--quiet]
#
# --quiet 模式下只在发现问题时输出，适用于 CI/hook 集成
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

QUIET="${1:-}"
WARNINGS=0

report() {
    local level="$1"
    local msg="$2"
    if [ "$QUIET" = "--quiet" ] && [ "$level" = "info" ]; then
        return
    fi
    case "$level" in
        warn) echo -e "  ${YELLOW}⚠${NC} $msg"; WARNINGS=$((WARNINGS + 1)) ;;
        ok)   echo -e "  ${GREEN}✓${NC} $msg" ;;
        info) echo -e "  ${BLUE}ℹ${NC} $msg" ;;
    esac
}

if [ "$QUIET" != "--quiet" ]; then
    echo -e "${BLUE}======================================${NC}"
    echo -e "${BLUE}  代码熵检测报告                      ${NC}"
    echo -e "${BLUE}======================================${NC}"
    echo ""
fi

# ── 1. TODO/FIXME 累积 ───────────────────────────────────────────────────

if [ "$QUIET" != "--quiet" ]; then
    echo "── TODO/FIXME 累积 ──"
fi

if [ -d "src" ]; then
    TODO_COUNT=$(grep -rn 'TODO\|FIXME\|HACK\|XXX' src/ --include="*.rs" 2>/dev/null | wc -l || echo "0")
    if [ "$TODO_COUNT" -gt 10 ]; then
        report "warn" "发现 $TODO_COUNT 处 TODO/FIXME/HACK/XXX（建议控制在 10 以内）"
        if [ "$QUIET" != "--quiet" ]; then
            grep -rn 'TODO\|FIXME\|HACK\|XXX' src/ --include="*.rs" 2>/dev/null | head -5 | while IFS= read -r line; do
                echo -e "    $line"
            done
            if [ "$TODO_COUNT" -gt 5 ]; then
                echo "    ... 还有 $((TODO_COUNT - 5)) 处"
            fi
        fi
    elif [ "$TODO_COUNT" -gt 0 ]; then
        report "info" "发现 $TODO_COUNT 处 TODO/FIXME（可接受范围）"
    else
        report "ok" "无 TODO/FIXME"
    fi
else
    report "info" "未找到 src/ 目录"
fi

# ── 2. 调试代码残留 ──────────────────────────────────────────────────────

if [ "$QUIET" != "--quiet" ]; then
    echo ""
    echo "── 调试代码残留 ──"
fi

if [ -d "src" ]; then
    DEBUG_COUNT=$(grep -rn 'dbg!\|println!\|eprintln!' src/ --include="*.rs" 2>/dev/null | grep -v '#\[cfg(test)\]' | grep -v 'mod tests' | wc -l || echo "0")
    if [ "$DEBUG_COUNT" -gt 0 ]; then
        report "warn" "发现 $DEBUG_COUNT 处可能的调试代码 (dbg!/println!/eprintln!)"
        if [ "$QUIET" != "--quiet" ]; then
            grep -rn 'dbg!\|println!\|eprintln!' src/ --include="*.rs" 2>/dev/null | grep -v '#\[cfg(test)\]' | grep -v 'mod tests' | head -5 | while IFS= read -r line; do
                echo -e "    $line"
            done
        fi
    else
        report "ok" "无调试代码残留"
    fi
fi

# ── 3. 缺少文档注释的公开 API ────────────────────────────────────────────

if [ "$QUIET" != "--quiet" ]; then
    echo ""
    echo "── 公开 API 文档覆盖 ──"
fi

if [ -d "src" ]; then
    PUB_FN_COUNT=$(grep -rn "^pub fn\|^    pub fn" src/ --include="*.rs" 2>/dev/null | wc -l || echo "0")
    if [ "$PUB_FN_COUNT" -gt 0 ]; then
        # 简单统计：pub fn 前一行是否有 ///
        UNDOC=0
        while IFS= read -r line; do
            file="${line%%:*}"
            rest="${line#*:}"
            lnum="${rest%%:*}"
            prev_line=$((lnum - 1))
            if [ "$prev_line" -gt 0 ]; then
                prev=$(sed -n "${prev_line}p" "$file" 2>/dev/null || echo "")
                if ! echo "$prev" | grep -q "///"; then
                    UNDOC=$((UNDOC + 1))
                fi
            fi
        done < <(grep -rn "^pub fn\|^    pub fn" src/ --include="*.rs" 2>/dev/null || true)

        if [ "$UNDOC" -gt 0 ]; then
            report "warn" "$UNDOC / $PUB_FN_COUNT 个公开函数缺少文档注释"
        else
            report "ok" "所有公开函数 ($PUB_FN_COUNT) 都有文档注释"
        fi
    else
        report "info" "未检测到公开函数"
    fi
fi

# ── 4. 测试数量 vs 需求数量 ──────────────────────────────────────────────

if [ "$QUIET" != "--quiet" ]; then
    echo ""
    echo "── 测试密度 ──"
fi

TEST_COUNT=0
if [ -d "src" ]; then
    TEST_COUNT=$((TEST_COUNT + $(grep -rc '#\[test\]' src/ --include="*.rs" 2>/dev/null | awk -F: '{s+=$2}END{print s+0}' || echo "0")))
fi
if [ -d "tests" ]; then
    TEST_COUNT=$((TEST_COUNT + $(grep -rc '#\[test\]' tests/ --include="*.rs" 2>/dev/null | awk -F: '{s+=$2}END{print s+0}' || echo "0")))
fi

FR_COUNT=0
if [ -f "docs/requirements.md" ]; then
    FR_COUNT=$(grep -oP 'FR-\d+' docs/requirements.md 2>/dev/null | sort -u | wc -l || echo "0")
fi

if [ "$FR_COUNT" -gt 0 ]; then
    RATIO=$(echo "scale=1; $TEST_COUNT / $FR_COUNT" | bc 2>/dev/null || echo "?")
    if [ "$TEST_COUNT" -lt "$FR_COUNT" ]; then
        report "warn" "测试用例 ($TEST_COUNT) 少于功能需求 ($FR_COUNT)，比率: ${RATIO}x"
    else
        report "ok" "测试用例 ($TEST_COUNT) / 功能需求 ($FR_COUNT) = ${RATIO}x"
    fi
else
    report "info" "测试用例: $TEST_COUNT（无需求文档可对比）"
fi

# ── 5. 进度文件状态 ──────────────────────────────────────────────────────

if [ "$QUIET" != "--quiet" ]; then
    echo ""
    echo "── 进度文件状态 ──"
fi

if [ -f "docs/.progress.json" ]; then
    if command -v jq &>/dev/null; then
        CURRENT=$(jq -r '.current_step // 0' docs/.progress.json)
        report "info" "当前步骤: Step $CURRENT"
    else
        report "info" "进度文件存在（安装 jq 查看详情）"
    fi
else
    report "info" "无进度文件"
fi

# ── 6. 过时依赖（可选） ──────────────────────────────────────────────────

if [ "$QUIET" != "--quiet" ]; then
    echo ""
    echo "── 依赖状态 ──"
fi

if command -v cargo-outdated &>/dev/null; then
    OUTDATED=$(cargo outdated -R 2>/dev/null | tail -n +3 | wc -l || echo "0")
    if [ "$OUTDATED" -gt 5 ]; then
        report "warn" "$OUTDATED 个依赖有更新版本"
    elif [ "$OUTDATED" -gt 0 ]; then
        report "info" "$OUTDATED 个依赖有更新版本"
    else
        report "ok" "所有依赖已是最新"
    fi
else
    report "info" "cargo-outdated 未安装，跳过依赖检查"
fi

# ── 汇总 ─────────────────────────────────────────────────────────────────

if [ "$QUIET" != "--quiet" ]; then
    echo ""
    echo "────────────────────────────────"
fi

if [ "$WARNINGS" -gt 0 ]; then
    if [ "$QUIET" != "--quiet" ]; then
        echo -e "${YELLOW}[entropy] 发现 $WARNINGS 项警告，建议在发布前处理。${NC}"
    fi
    exit 1
else
    if [ "$QUIET" != "--quiet" ]; then
        echo -e "${GREEN}[entropy] 代码熵检测通过，代码库状态良好。${NC}"
    fi
    exit 0
fi
