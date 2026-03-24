#!/usr/bin/env bash
# =============================================================================
# check-drift.sh - 漂移检测：检查需求/设计/代码/测试/CHANGELOG 之间的一致性
# =============================================================================
# 用法: bash scripts/check-drift.sh <tests|structure|changelog>
#
# tests     - 检查每个 FR-xxx 是否有对应的测试用例
# structure - 检查 design.md 中规划的文件结构是否与实际 src/ 一致
# changelog - 检查 CHANGELOG 条目是否与 git log 一致
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

TYPE="${1:-}"

if [ -z "$TYPE" ]; then
    echo "用法: bash scripts/check-drift.sh <tests|structure|changelog>"
    exit 1
fi

DRIFT_COUNT=0

case "$TYPE" in
    tests)
        echo -e "${GREEN}[drift] 需求-测试覆盖检查${NC}"
        echo ""

        if [ ! -f "docs/requirements.md" ]; then
            echo -e "${YELLOW}未找到 docs/requirements.md，跳过。${NC}"
            exit 0
        fi

        # 提取所有 FR-xxx
        FR_IDS=$(grep -oP 'FR-\d+' docs/requirements.md 2>/dev/null | sort -u || true)

        if [ -z "$FR_IDS" ]; then
            echo -e "${YELLOW}未检测到 FR-xxx 标识，跳过。${NC}"
            exit 0
        fi

        TOTAL=0
        COVERED=0

        while IFS= read -r fr_id; do
            TOTAL=$((TOTAL + 1))
            # 在测试文件和源码的测试模块中搜索
            FOUND=false

            if grep -rq "$fr_id" tests/ 2>/dev/null; then
                FOUND=true
            fi
            if grep -rq "$fr_id" src/ 2>/dev/null; then
                # 检查是否在测试模块中
                if grep -A 50 '#\[cfg(test)\]' src/**/*.rs 2>/dev/null | grep -q "$fr_id"; then
                    FOUND=true
                fi
            fi
            # 也接受测试函数名中包含 fr 编号（如 test_fr_001_xxx）
            FR_NUM=$(echo "$fr_id" | grep -oP '\d+')
            if grep -rq "test.*fr.*${FR_NUM}\|test.*${fr_id,,}" tests/ src/ 2>/dev/null; then
                FOUND=true
            fi

            if [ "$FOUND" = true ]; then
                COVERED=$((COVERED + 1))
                echo -e "  ${GREEN}✓${NC} $fr_id — 有测试覆盖"
            else
                DRIFT_COUNT=$((DRIFT_COUNT + 1))
                echo -e "  ${RED}✗${NC} $fr_id — 缺少测试覆盖"
                # 获取 FR 描述
                DESC=$(grep "$fr_id" docs/requirements.md | head -1 | sed 's/.*|//; s/|.*//; s/^ *//; s/ *$//' || echo "")
                if [ -n "$DESC" ]; then
                    echo -e "    ${YELLOW}描述: $DESC${NC}"
                    echo -e "    ${YELLOW}建议: 为此功能需求添加测试用例${NC}"
                fi
            fi
        done <<< "$FR_IDS"

        echo ""
        echo "  覆盖率: $COVERED / $TOTAL"
        ;;

    structure)
        echo -e "${GREEN}[drift] 设计-代码结构一致性检查${NC}"
        echo ""

        if [ ! -f "docs/design.md" ]; then
            echo -e "${YELLOW}未找到 docs/design.md，跳过。${NC}"
            exit 0
        fi

        if [ ! -d "src" ]; then
            echo -e "${YELLOW}未找到 src/ 目录，跳过。${NC}"
            exit 0
        fi

        # 从 design.md 中提取计划的 .rs 文件
        PLANNED_FILES=$(grep -oP 'src/[a-z_/]+\.rs' docs/design.md 2>/dev/null | sort -u || true)

        if [ -z "$PLANNED_FILES" ]; then
            echo -e "${YELLOW}未在 design.md 中检测到文件路径 (src/xxx.rs)，跳过。${NC}"
            exit 0
        fi

        echo "  检查设计中规划的文件..."
        while IFS= read -r planned; do
            if [ -f "$planned" ]; then
                echo -e "  ${GREEN}✓${NC} $planned — 已创建"
            else
                DRIFT_COUNT=$((DRIFT_COUNT + 1))
                echo -e "  ${RED}✗${NC} $planned — 设计中规划但未创建"
            fi
        done <<< "$PLANNED_FILES"

        echo ""
        echo "  检查实际存在但未在设计中规划的文件..."
        ACTUAL_FILES=$(find src -name "*.rs" -not -name "main.rs" -not -name "lib.rs" -not -name "mod.rs" 2>/dev/null | sort || true)
        EXTRA=0
        while IFS= read -r actual; do
            if [ -z "$actual" ]; then continue; fi
            if ! echo "$PLANNED_FILES" | grep -q "$actual"; then
                EXTRA=$((EXTRA + 1))
                echo -e "  ${YELLOW}?${NC} $actual — 存在但未在 design.md 中规划"
            fi
        done <<< "$ACTUAL_FILES"

        if [ "$EXTRA" -eq 0 ]; then
            echo -e "  ${GREEN}无额外文件${NC}"
        fi
        ;;

    changelog)
        echo -e "${GREEN}[drift] CHANGELOG-Git 一致性检查${NC}"
        echo ""

        if [ ! -f "CHANGELOG.md" ]; then
            echo -e "${YELLOW}未找到 CHANGELOG.md，跳过。${NC}"
            exit 0
        fi

        # 获取最近 tag 以来的 commit
        LAST_TAG=$(git describe --tags --abbrev=0 2>/dev/null || echo "")
        if [ -n "$LAST_TAG" ]; then
            COMMITS=$(git log "${LAST_TAG}..HEAD" --oneline 2>/dev/null || true)
        else
            COMMITS=$(git log --oneline -20 2>/dev/null || true)
        fi

        if [ -z "$COMMITS" ]; then
            echo -e "${GREEN}无新提交需要检查。${NC}"
            exit 0
        fi

        echo "  检查提交是否记录在 CHANGELOG 中..."
        UNRECORDED=0
        while IFS= read -r commit; do
            HASH="${commit%% *}"
            MSG="${commit#* }"
            # 跳过 chore/docs 类型的 commit
            if echo "$MSG" | grep -qP '^(chore|docs|style|ci)\b'; then
                continue
            fi
            # 检查 CHANGELOG 中是否有相关描述
            KEY_WORDS=$(echo "$MSG" | sed 's/^[a-z]*([^)]*): //; s/^[a-z]*: //' | head -c 30)
            if ! grep -qi "$KEY_WORDS" CHANGELOG.md 2>/dev/null; then
                UNRECORDED=$((UNRECORDED + 1))
                DRIFT_COUNT=$((DRIFT_COUNT + 1))
                echo -e "  ${YELLOW}?${NC} $HASH $MSG"
            fi
        done <<< "$COMMITS"

        if [ "$UNRECORDED" -eq 0 ]; then
            echo -e "  ${GREEN}所有重要提交已记录在 CHANGELOG 中。${NC}"
        else
            echo -e "  ${YELLOW}$UNRECORDED 个提交可能未记录在 CHANGELOG 中。${NC}"
        fi
        ;;

    *)
        echo -e "${RED}无效的检查类型: $TYPE (支持 tests/structure/changelog)${NC}"
        exit 1
        ;;
esac

echo ""
if [ "$DRIFT_COUNT" -gt 0 ]; then
    echo -e "${YELLOW}[drift] 发现 $DRIFT_COUNT 项漂移，建议修复以保持一致性。${NC}"
    exit 1
else
    echo -e "${GREEN}[drift] 一致性检查通过。${NC}"
    exit 0
fi
