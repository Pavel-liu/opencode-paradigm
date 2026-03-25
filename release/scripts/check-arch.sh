#!/usr/bin/env bash
# =============================================================================
# check-arch.sh - 架构约束检查：验证代码依赖方向是否符合设计
# =============================================================================
# 用法: bash scripts/check-arch.sh
#
# 检查逻辑:
#   1. 读取 docs/.arch-rules.json（如存在）或解析 docs/design.md 中的依赖关系
#   2. 扫描 src/**/*.rs 中的 use crate:: 导入
#   3. 交叉验证是否有违规依赖
#
# 错误输出包含纠正指令，可直接注入 Agent 上下文。
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

ARCH_RULES="docs/.arch-rules.json"
DESIGN_DOC="docs/design.md"
VIOLATIONS=0

# ── 获取规则 ──────────────────────────────────────────────────────────────

get_rules_from_json() {
    if [ ! -f "$ARCH_RULES" ]; then
        return 1
    fi
    if ! command -v jq &>/dev/null; then
        echo -e "${YELLOW}jq 未安装，无法解析 $ARCH_RULES${NC}" >&2
        return 1
    fi
    return 0
}

get_rules_from_design() {
    if [ ! -f "$DESIGN_DOC" ]; then
        return 1
    fi
    return 0
}

# ── 检查单个文件的依赖 ────────────────────────────────────────────────────

check_file() {
    local file="$1"

    # 提取模块名：src/handler.rs → handler, src/service/auth.rs → service
    local rel_path="${file#src/}"
    local module_name="${rel_path%%/*}"
    module_name="${module_name%.rs}"

    # 跳过 main.rs, lib.rs
    if [[ "$module_name" == "main" ]] || [[ "$module_name" == "lib" ]]; then
        return 0
    fi

    # 提取 use crate::xxx 导入
    local imports
    imports=$(grep -n "use crate::" "$file" 2>/dev/null || true)

    if [ -z "$imports" ]; then
        return 0
    fi

    while IFS= read -r line; do
        local line_num="${line%%:*}"
        local import_stmt="${line#*:}"

        # 提取被导入的模块：use crate::service::xxx → service
        local imported_module
        imported_module=$(echo "$import_stmt" | sed -n 's/.*use crate::\([a-z_]*\).*/\1/p')

        if [ -z "$imported_module" ]; then
            continue
        fi

        # 检查是否允许
        if [ -f "$ARCH_RULES" ] && command -v jq &>/dev/null; then
            local allowed
            allowed=$(jq -r ".allowed_deps.\"$module_name\" // [] | .[]" "$ARCH_RULES" 2>/dev/null)

            if [ -n "$allowed" ]; then
                if ! echo "$allowed" | grep -q "^${imported_module}$"; then
                    report_violation "$file" "$line_num" "$module_name" "$imported_module"
                fi
            fi
        fi
    done <<< "$imports"
}

report_violation() {
    local file="$1"
    local line_num="$2"
    local from_module="$3"
    local to_module="$4"

    VIOLATIONS=$((VIOLATIONS + 1))

    echo ""
    echo -e "${RED}ARCH_VIOLATION #$VIOLATIONS${NC}"
    echo "  位置: $file:$line_num"
    echo "  违规: 模块 '$from_module' 导入了 '$to_module'"
    echo ""
    echo -e "  ${YELLOW}---纠正指令---${NC}"
    echo "  模块 '$from_module' 不应直接依赖 '$to_module'。"

    # 生成具体的修复建议
    if [[ "$from_module" == "handler" ]] && [[ "$to_module" == "repository" ]]; then
        echo "  修复方案: handler 层应通过 service 层访问数据，不应直接调用 repository。"
        echo "  操作: 将 repository 调用移到对应的 service 函数中，handler 只调用 service。"
    elif [[ "$from_module" == "model" ]]; then
        echo "  修复方案: model 层应是纯数据定义，不应依赖业务逻辑模块。"
        echo "  操作: 将业务逻辑移到 service 层，model 只保留数据结构定义。"
    else
        echo "  修复方案: 检查 docs/design.md 或 docs/.arch-rules.json 中定义的依赖方向。"
        echo "  操作: 将对 '$to_module' 的依赖移到允许的模块中，或更新架构规则。"
    fi
    echo -e "  ${YELLOW}---纠正指令结束---${NC}"
}

# ── 主流程 ────────────────────────────────────────────────────────────────

echo -e "${GREEN}[check-arch] 运行架构约束检查...${NC}"

# 检查是否有 src 目录
if [ ! -d "src" ]; then
    echo -e "${YELLOW}未找到 src/ 目录，跳过架构检查。${NC}"
    exit 0
fi

# 检查规则来源
HAS_RULES=false
if get_rules_from_json; then
    echo "  使用规则文件: $ARCH_RULES"
    HAS_RULES=true
elif get_rules_from_design; then
    echo -e "${YELLOW}  未找到 $ARCH_RULES，架构检查将基于通用规则。${NC}"
    echo "  提示: 在 Step 1 完成后，生成 docs/.arch-rules.json 以启用精确的架构检查。"
    echo "  格式示例:"
    echo '  {"allowed_deps": {"handler": ["service","model","error"], "service": ["repository","model","error"]}}'
else
    echo -e "${YELLOW}  未找到设计文档或规则文件，跳过架构检查。${NC}"
    exit 0
fi

# 通用检查（即使没有规则文件也执行）

# 检查 1: 禁止循环导入（同模块互相导入）
echo ""
echo "  检查循环依赖..."
CIRCULAR=0
for file in $(find src -name "*.rs" -not -name "main.rs" -not -name "lib.rs" -not -name "mod.rs" 2>/dev/null); do
    rel_path="${file#src/}"
    module_name="${rel_path%%/*}"
    module_name="${module_name%.rs}"

    imports=$(grep "use crate::" "$file" 2>/dev/null | sed -n 's/.*use crate::\([a-z_]*\).*/\1/p' || true)

    for imported in $imports; do
        # 检查反向导入
        for other_file in $(find src -path "src/${imported}*" -name "*.rs" 2>/dev/null); do
            if grep -q "use crate::${module_name}" "$other_file" 2>/dev/null; then
                echo -e "  ${RED}循环依赖: $module_name <-> $imported${NC}"
                echo "    $file 导入 $imported"
                echo "    $other_file 导入 $module_name"
                echo "    修复: 提取共享类型到独立模块（如 types.rs），消除循环依赖。"
                CIRCULAR=$((CIRCULAR + 1))
            fi
        done
    done
done

if [ "$CIRCULAR" -eq 0 ]; then
    echo -e "  ${GREEN}无循环依赖${NC}"
fi

# 检查 2: 基于规则文件的依赖方向检查
if [ "$HAS_RULES" = true ]; then
    echo ""
    echo "  检查依赖方向..."
    for file in $(find src -name "*.rs" -not -name "main.rs" -not -name "lib.rs" -not -name "mod.rs" 2>/dev/null); do
        check_file "$file"
    done
fi

# 检查 3: 禁止非测试代码中使用 unwrap()/expect()
echo ""
echo "  检查 unwrap()/expect() 使用..."
UNWRAP_COUNT=0
for file in $(find src -name "*.rs" 2>/dev/null); do
    # 排除测试模块内的代码
    # 简单方式：检查 unwrap/expect 是否在 #[cfg(test)] 模块之外
    while IFS= read -r line; do
        line_num="${line%%:*}"
        echo -e "  ${RED}违规: $file:$line_num — 非测试代码中使用了 unwrap()/expect()${NC}"
        echo "    修复: 替换为 .ok_or(AppError::Xxx)? 或 .map_err(|e| AppError::from(e))?"
        UNWRAP_COUNT=$((UNWRAP_COUNT + 1))
    done < <(grep -n '\.\(unwrap\|expect\)(' "$file" 2>/dev/null | head -20 || true)
done

# 过滤掉测试代码中的 unwrap（简化处理：减去测试文件中的）
TEST_UNWRAP=0
for file in $(find src -name "*.rs" 2>/dev/null); do
    TEST_UNWRAP=$((TEST_UNWRAP + $(awk '/^#\[cfg\(test\)\]/,/^}/' "$file" 2>/dev/null | grep -c '\.\(unwrap\|expect\)(' || echo "0")))
done
PROD_UNWRAP=$((UNWRAP_COUNT - TEST_UNWRAP))

if [ "$PROD_UNWRAP" -le 0 ]; then
    echo -e "  ${GREEN}无违规${NC}"
else
    echo -e "  ${YELLOW}发现 $PROD_UNWRAP 处非测试代码中的 unwrap()/expect()${NC}"
    VIOLATIONS=$((VIOLATIONS + PROD_UNWRAP))
fi

# ── 结果汇总 ──────────────────────────────────────────────────────────────

echo ""
if [ "$VIOLATIONS" -gt 0 ] || [ "$CIRCULAR" -gt 0 ]; then
    TOTAL=$((VIOLATIONS + CIRCULAR))
    echo -e "${RED}[check-arch] 发现 $TOTAL 项架构违规，请修复后重新提交。${NC}"
    exit 1
else
    echo -e "${GREEN}[check-arch] 架构检查通过。${NC}"
    exit 0
fi
