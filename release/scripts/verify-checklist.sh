#!/usr/bin/env bash
# =============================================================================
# verify-checklist.sh - 可执行检查清单：将 markdown 检查项映射为自动验证命令
# =============================================================================
# 用法: bash scripts/verify-checklist.sh <step-number>
# 输出: 逐项检查结果（通过/未通过/跳过）
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

STEP="${1:-}"
PASS=0
FAIL=0
SKIP=0

if [ -z "$STEP" ]; then
    echo "用法: bash scripts/verify-checklist.sh <1|2|3|4>"
    exit 1
fi

check() {
    local desc="$1"
    local cmd="$2"

    echo -n "  $desc ... "
    if eval "$cmd" >/dev/null 2>&1; then
        echo -e "${GREEN}通过${NC}"
        PASS=$((PASS + 1))
    else
        echo -e "${RED}未通过${NC}"
        FAIL=$((FAIL + 1))
    fi
}

check_warn() {
    local desc="$1"
    local cmd="$2"

    echo -n "  $desc ... "
    if eval "$cmd" >/dev/null 2>&1; then
        echo -e "${GREEN}通过${NC}"
        PASS=$((PASS + 1))
    else
        echo -e "${YELLOW}警告${NC}"
        SKIP=$((SKIP + 1))
    fi
}

check_skip() {
    local desc="$1"
    local reason="$2"
    echo -e "  $desc ... ${YELLOW}跳过 ($reason)${NC}"
    SKIP=$((SKIP + 1))
}

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}  Step $STEP 检查清单验证              ${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""

case "$STEP" in
    1)
        echo "── 文档完整性 ──"
        check "需求文档存在" "test -f docs/requirements.md"
        check "设计文档存在" "test -f docs/design.md"
        check "需求状态已确认" "grep -q '已确认\|已验证\|已发布' docs/requirements.md 2>/dev/null"

        echo ""
        echo "── 需求质量 ──"
        check "包含功能需求 (FR-xxx)" "grep -q 'FR-' docs/requirements.md 2>/dev/null"
        check "无未填写占位符" "! grep -q '{{' docs/requirements.md 2>/dev/null"
        check_warn "包含非功能需求" "grep -qi '非功能需求\|性能\|安全' docs/requirements.md 2>/dev/null"

        echo ""
        echo "── 设计质量 ──"
        check "包含模块结构" "grep -qi '模块\|架构\|结构' docs/design.md 2>/dev/null"
        check "无未填写占位符" "! grep -q '{{' docs/design.md 2>/dev/null"
        check_warn "包含错误处理策略" "grep -qi '错误\|Error\|error' docs/design.md 2>/dev/null"
        check_warn "包含文件结构规划" "grep -qi '文件结构\|目录\|file' docs/design.md 2>/dev/null"
        ;;

    2)
        echo "── 编译与质量 ──"
        check "cargo fmt --check" "cargo fmt --check"
        check "cargo check" "cargo check"
        check "cargo clippy" "cargo clippy -- -D warnings"

        echo ""
        echo "── Rust 规范 ──"
        # 检查非测试代码中的 unwrap/expect
        UNWRAP_IN_SRC=$(grep -rn '\.unwrap()\|\.expect(' src/ --include="*.rs" 2>/dev/null | grep -v '#\[cfg(test)\]' | grep -v '// test' | grep -v 'mod tests' | head -5 || true)
        if [ -z "$UNWRAP_IN_SRC" ]; then
            echo -e "  非测试代码无 unwrap()/expect() ... ${GREEN}通过${NC}"
            PASS=$((PASS + 1))
        else
            echo -e "  非测试代码无 unwrap()/expect() ... ${YELLOW}警告${NC}"
            echo "$UNWRAP_IN_SRC" | while IFS= read -r line; do
                echo -e "    ${YELLOW}$line${NC}"
            done
            SKIP=$((SKIP + 1))
        fi

        # 检查公开 API 文档注释
        PUB_NO_DOC=$(grep -rn "^pub fn\|^    pub fn" src/ --include="*.rs" 2>/dev/null | while IFS= read -r line; do
            file="${line%%:*}"
            rest="${line#*:}"
            lnum="${rest%%:*}"
            prev_line=$((lnum - 1))
            if [ "$prev_line" -gt 0 ]; then
                prev=$(sed -n "${prev_line}p" "$file" 2>/dev/null)
                if ! echo "$prev" | grep -q "///"; then
                    echo "$line"
                fi
            fi
        done || true)
        if [ -z "$PUB_NO_DOC" ]; then
            echo -e "  公开 API 有文档注释 ... ${GREEN}通过${NC}"
            PASS=$((PASS + 1))
        else
            echo -e "  公开 API 有文档注释 ... ${YELLOW}警告${NC}"
            echo "$PUB_NO_DOC" | head -3 | while IFS= read -r line; do
                echo -e "    ${YELLOW}缺少文档: $line${NC}"
            done
            SKIP=$((SKIP + 1))
        fi

        echo ""
        echo "── 架构约束 ──"
        if [ -f "scripts/check-arch.sh" ]; then
            check "架构约束检查" "bash scripts/check-arch.sh"
        else
            check_skip "架构约束检查" "脚本不存在"
        fi
        ;;

    3)
        echo "── 测试执行 ──"
        check "cargo test" "cargo test"
        check_warn "文档测试" "cargo test --doc"

        echo ""
        echo "── 测试覆盖 ──"
        # 检查每个 FR 是否有测试
        if [ -f "docs/requirements.md" ]; then
            FR_IDS=$(grep -oP 'FR-\d+' docs/requirements.md 2>/dev/null | sort -u || true)
            if [ -n "$FR_IDS" ]; then
                TOTAL_FR=$(echo "$FR_IDS" | wc -l)
                COVERED=0
                UNCOVERED=""
                while IFS= read -r fr_id; do
                    if grep -rq "$fr_id" src/ tests/ 2>/dev/null; then
                        COVERED=$((COVERED + 1))
                    else
                        UNCOVERED="${UNCOVERED}${fr_id} "
                    fi
                done <<< "$FR_IDS"

                if [ "$COVERED" -eq "$TOTAL_FR" ]; then
                    echo -e "  FR 测试覆盖 ($COVERED/$TOTAL_FR) ... ${GREEN}通过${NC}"
                    PASS=$((PASS + 1))
                else
                    echo -e "  FR 测试覆盖 ($COVERED/$TOTAL_FR) ... ${YELLOW}警告${NC}"
                    echo -e "    ${YELLOW}缺少覆盖: $UNCOVERED${NC}"
                    SKIP=$((SKIP + 1))
                fi
            else
                check_skip "FR 测试覆盖" "未检测到 FR-xxx 标识"
            fi
        else
            check_skip "FR 测试覆盖" "需求文档不存在"
        fi

        echo ""
        echo "── 代码质量 ──"
        check "cargo clippy" "cargo clippy -- -D warnings"

        echo ""
        echo "── 漂移检测 ──"
        if [ -f "scripts/check-drift.sh" ]; then
            check_warn "需求-测试漂移" "bash scripts/check-drift.sh tests"
        else
            check_skip "需求-测试漂移" "脚本不存在"
        fi
        ;;

    4)
        echo "── 代码质量门禁 ──"
        check "cargo fmt --check" "cargo fmt --check"
        check "cargo check" "cargo check"
        check "cargo clippy" "cargo clippy -- -D warnings"
        check "cargo test" "cargo test"

        echo ""
        echo "── 文档完整性 ──"
        check_warn "CHANGELOG 存在" "test -f CHANGELOG.md"
        check_warn "Cargo.toml 版本非 0.0.0" "! grep -q 'version = \"0.0.0\"' Cargo.toml 2>/dev/null"

        echo ""
        echo "── 提交历史 ──"
        check_warn "无 TODO/FIXME 在源码" "! grep -rq 'TODO\|FIXME' src/ --include='*.rs' 2>/dev/null"
        check_warn "无调试代码" "! grep -rq 'dbg!\|println!\|eprintln!' src/ --include='*.rs' 2>/dev/null"

        echo ""
        echo "── 漂移检测 ──"
        if [ -f "scripts/check-drift.sh" ]; then
            check_warn "结构漂移" "bash scripts/check-drift.sh structure"
            check_warn "CHANGELOG 漂移" "bash scripts/check-drift.sh changelog"
        else
            check_skip "漂移检测" "脚本不存在"
        fi

        echo ""
        echo "── 熵检测 ──"
        if [ -f "scripts/check-entropy.sh" ]; then
            check_warn "代码熵检测" "bash scripts/check-entropy.sh --quiet"
        else
            check_skip "代码熵检测" "脚本不存在"
        fi
        ;;

    *)
        echo -e "${RED}无效的步骤编号: $STEP (支持 1-4)${NC}"
        exit 1
        ;;
esac

echo ""
echo "────────────────────────────────"
echo -e "  通过: ${GREEN}$PASS${NC}  未通过: ${RED}$FAIL${NC}  警告/跳过: ${YELLOW}$SKIP${NC}"
echo "────────────────────────────────"

if [ "$FAIL" -gt 0 ]; then
    echo ""
    echo -e "${RED}Step $STEP 检查清单未全部通过，请修复 $FAIL 项失败后重试。${NC}"
    exit 1
else
    echo ""
    echo -e "${GREEN}Step $STEP 检查清单验证完成。${NC}"
    exit 0
fi
