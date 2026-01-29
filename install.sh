#!/bin/bash

# =============================================================================
# ai-dev-dotfiles Installer
# 安装 Claude Code 和 Cursor 的 agents、skills、commands、rules 配置
# =============================================================================

# 不使用 set -e，手动处理错误
# set -e

# 版本和配置
VERSION="1.0.0"
DEFAULT_SOURCE_URL="https://github.com/cyber-echo/playground.git"
DEFAULT_BRANCH="main"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# 默认选项
INSTALL_ALL=false
INSTALL_CLAUDE_AGENTS=false
INSTALL_CLAUDE_SKILLS=false
INSTALL_CLAUDE_COMMANDS=false
INSTALL_CLAUDE_SETTINGS=false
INSTALL_CURSOR_COMMANDS=false
INSTALL_CURSOR_RULES=false
FORCE_OVERWRITE=false
DRY_RUN=false
INTERACTIVE=true
NON_INTERACTIVE=false
QUIET=false
VERBOSE=false
TARGET_DIR="."
SOURCE_URL=""
SOURCE_BRANCH=""

# 统计
INSTALLED=0
SKIPPED=0
FAILED=0

# 跳过的文件列表（用于后续让用户选择覆盖）
SKIPPED_FILES=()

# 临时目录（用于清理）
CLEANUP_DIR=""

# =============================================================================
# 文件列表定义
# =============================================================================

CLAUDE_AGENTS=(
    ".claude/agents/code-auditor.md"
    ".claude/agents/code-reviewer.md"
    ".claude/agents/requirement-clarifier.md"
    ".claude/agents/requirement-reviewer.md"
)

CLAUDE_SKILLS=()

CLAUDE_COMMANDS=(
    ".claude/commands/commit.md"
    ".claude/commands/merge-request.md"
    ".claude/commands/rebase.md"
    ".claude/commands/openspec/apply.md"
    ".claude/commands/openspec/approve.md"
    ".claude/commands/openspec/archive.md"
    ".claude/commands/openspec/draft.md"
    ".claude/commands/openspec/proposal.md"
)

CLAUDE_SETTINGS=(
    ".claude/settings.json"
)

CURSOR_COMMANDS=(
    ".cursor/commands/commit.md"
    ".cursor/commands/merge-request.md"
    ".cursor/commands/rebase.md"
    ".cursor/commands/openspec-apply.md"
    ".cursor/commands/openspec-approve.md"
    ".cursor/commands/openspec-archive.md"
    ".cursor/commands/openspec-draft.md"
    ".cursor/commands/openspec-proposal.md"
)

CURSOR_RULES=(
    ".cursor/rules/git-commit-rules.mdc"
)

# =============================================================================
# 辅助函数
# =============================================================================

# 检测终端是否支持颜色
supports_color() {
    if [[ -t 1 ]] && [[ -n "$TERM" ]] && [[ "$TERM" != "dumb" ]]; then
        return 0
    fi
    return 1
}

# 禁用颜色
disable_colors() {
    RED=''
    GREEN=''
    YELLOW=''
    BLUE=''
    CYAN=''
    BOLD=''
    NC=''
}

# 检查是否为 TTY（交互式终端）
is_tty() {
    [[ -t 0 ]]
}

print_banner() {
    if [[ "$QUIET" == true ]]; then
        return
    fi
    echo -e "${CYAN}"
    echo "╔═══════════════════════════════════════════════════════════════╗"
    echo "║                    ai-dev-dotfiles Installer                        ║"
    echo "║          Claude Code & Cursor Configuration Manager           ║"
    echo "╚═══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo -e "Version: ${VERSION}"
    echo ""
}

log_info() {
    if [[ "$QUIET" != true ]]; then
        echo -e "${BLUE}[INFO]${NC} $1"
    fi
}

log_verbose() {
    if [[ "$VERBOSE" == true ]]; then
        echo -e "${BLUE}[DEBUG]${NC} $1"
    fi
}

log_success() {
    if [[ "$QUIET" != true ]]; then
        echo -e "${GREEN}[SUCCESS]${NC} $1"
    fi
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

log_dry_run() {
    echo -e "${CYAN}[DRY-RUN]${NC} $1"
}

show_help() {
    cat << EOF
${BOLD}ai-dev-dotfiles Installer v${VERSION}${NC}

${BOLD}USAGE${NC}
    install.sh [OPTIONS]

${BOLD}DESCRIPTION${NC}
    安装 Claude Code 和 Cursor 的 agents、skills、commands、rules 配置到目标项目。

${BOLD}OPTIONS${NC}
    ${BOLD}安装选项:${NC}
    --all, -a              安装所有配置
    --claude-agents        安装 Claude Code agents
    --claude-skills        安装 Claude Code skills
    --claude-commands      安装 Claude Code commands
    --claude-settings      安装 Claude Code settings.json
    --cursor-commands      安装 Cursor commands
    --cursor-rules         安装 Cursor rules
    --claude               安装所有 Claude Code 配置
    --cursor               安装所有 Cursor 配置

    ${BOLD}行为选项:${NC}
    --force, -f            强制覆盖已存在的文件
    --dry-run, -n          预览模式，显示将执行的操作但不实际执行
    --non-interactive      非交互模式，不显示选择菜单

    ${BOLD}路径选项:${NC}
    --target, -t <dir>     目标目录（默认: 当前目录）
    --source, -s <url>     自定义源仓库 URL
    --branch, -b <branch>  指定分支或标签（默认: main）

    ${BOLD}输出选项:${NC}
    --quiet, -q            静默模式，只显示错误
    --verbose, -v          详细模式，显示调试信息
    --no-color             禁用彩色输出

    ${BOLD}其他:${NC}
    --help, -h             显示帮助信息
    --version              显示版本信息

${BOLD}EXAMPLES${NC}
    # 交互式安装
    ./install.sh

    # 安装所有配置到当前目录
    ./install.sh --all

    # 只安装 Claude agents 和 Cursor rules
    ./install.sh --claude-agents --cursor-rules

    # 安装到指定目录，强制覆盖
    ./install.sh --all --target /path/to/project --force

    # 预览将要执行的操作
    ./install.sh --all --dry-run

    # 远程安装（通过 curl）
    curl -fsSL <URL>/install.sh | bash -s -- --all

    # 远程安装指定分支
    curl -fsSL <URL>/install.sh | bash -s -- --all --branch v1.0.0

EOF
}

# =============================================================================
# 核心函数
# =============================================================================

# 检查依赖
check_dependencies() {
    local missing=()

    # 检查 git（远程安装需要）
    if [[ "$SOURCE_TYPE" == "remote" ]] && ! command -v git &> /dev/null; then
        missing+=("git")
    fi

    if [[ ${#missing[@]} -gt 0 ]]; then
        log_error "缺少必要的依赖: ${missing[*]}"
        log_error "请先安装这些依赖后再运行安装脚本"
        exit 3
    fi
}

# 检测安装源类型
detect_source() {
    # 获取脚本所在目录
    if [[ -n "${BASH_SOURCE[0]}" ]]; then
        SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
    else
        SCRIPT_DIR="$(pwd)"
    fi

    log_verbose "脚本目录: ${SCRIPT_DIR}"

    # 检查是否为本地安装（脚本所在目录包含配置文件）
    if [[ -d "${SCRIPT_DIR}/.claude" ]] && [[ -d "${SCRIPT_DIR}/.cursor" ]]; then
        SOURCE_TYPE="local"
        SOURCE_DIR="${SCRIPT_DIR}"
        log_info "检测到本地安装模式"
    else
        SOURCE_TYPE="remote"
        log_info "检测到远程安装模式"
    fi
}

# 克隆远程仓库
clone_source() {
    local url="${SOURCE_URL:-$DEFAULT_SOURCE_URL}"
    local branch="${SOURCE_BRANCH:-$DEFAULT_BRANCH}"

    log_info "正在从远程仓库克隆配置..."
    log_verbose "URL: $url"
    log_verbose "分支: $branch"

    # 创建临时目录
    CLEANUP_DIR=$(mktemp -d)

    # 克隆仓库
    if ! git clone --depth 1 --branch "$branch" "$url" "$CLEANUP_DIR" 2>/dev/null; then
        log_error "克隆仓库失败: $url (分支: $branch)"
        cleanup
        exit 4
    fi

    SOURCE_DIR="$CLEANUP_DIR"
    log_success "仓库克隆成功"
}

# 清理临时目录
cleanup() {
    if [[ -n "$CLEANUP_DIR" ]] && [[ -d "$CLEANUP_DIR" ]]; then
        log_verbose "清理临时目录: $CLEANUP_DIR"
        rm -rf "$CLEANUP_DIR"
    fi
}

# 设置退出时清理
trap cleanup EXIT

# 安装单个文件
install_file() {
    local file_path="$1"
    local force="${2:-false}"  # 可选参数：是否强制覆盖
    local src="${SOURCE_DIR}/${file_path}"
    local dst="${TARGET_DIR}/${file_path}"
    local dst_dir=$(dirname "$dst")

    # 检查源文件是否存在
    if [[ ! -f "$src" ]]; then
        log_verbose "源文件不存在，跳过: $file_path"
        return 0
    fi

    # Dry run 模式
    if [[ "$DRY_RUN" == true ]]; then
        if [[ -f "$dst" ]] && [[ "$FORCE_OVERWRITE" != true ]] && [[ "$force" != true ]]; then
            log_dry_run "将跳过（已存在）: $file_path"
        else
            log_dry_run "将安装: $file_path"
        fi
        return 0
    fi

    # 检查目标文件是否已存在
    if [[ -f "$dst" ]] && [[ "$FORCE_OVERWRITE" != true ]] && [[ "$force" != true ]]; then
        # 检查内容是否一致
        local identical=false
        if command -v cmp &> /dev/null; then
            if cmp -s "$src" "$dst"; then identical=true; fi
        elif command -v diff &> /dev/null; then
            if diff -q "$src" "$dst" &> /dev/null; then identical=true; fi
        fi

        if [[ "$identical" == true ]]; then
            log_success "已是最新: $file_path"
            ((INSTALLED++))
            return 0
        fi

        log_warn "跳过（已存在且有差异）: $file_path"
        SKIPPED_FILES+=("$file_path")
        ((SKIPPED++))
        return 0
    fi

    # 创建目标目录
    if ! mkdir -p "$dst_dir" 2>/dev/null; then
        log_error "创建目录失败: $dst_dir"
        ((FAILED++))
        return 1
    fi

    # 复制文件
    if cp "$src" "$dst" 2>/dev/null; then
        log_success "已安装: $file_path"
        ((INSTALLED++))
    else
        log_error "复制失败: $file_path"
        ((FAILED++))
        return 1
    fi
}

# 安装一组文件
install_files() {
    local category="$1"
    shift
    local files=("$@")

    if [[ "$QUIET" != true ]]; then
        log_info "正在安装 ${category}..."
    fi

    for file in "${files[@]}"; do
        install_file "$file"
    done

    echo ""
}

# 交互式多选菜单
interactive_select() {
    if ! is_tty; then
        log_warn "非交互式终端，跳过选择菜单"
        log_error "请使用 --all 或指定要安装的配置类型"
        exit 2
    fi

    # 菜单项定义
    local items=(
        "Claude Agents|自定义 AI agents"
        "Claude Skills|自定义 skills"
        "Claude Commands|自定义 commands"
        "Claude Settings|settings.json"
        "Cursor Commands|自定义 commands"
        "Cursor Rules|自定义 rules"
    )
    local total=${#items[@]}
    local selected=()
    local current=0

    # 初始化选中状态数组
    for ((i=0; i<total; i++)); do
        selected[$i]=false
    done

    # 隐藏光标
    tput civis 2>/dev/null || true

    # 确保退出时恢复光标
    trap 'tput cnorm 2>/dev/null || true' EXIT

    # 清屏并绘制菜单
    draw_menu() {
        # 清屏并移动到顶部
        clear

        echo ""
        echo -e "${CYAN}${BOLD}请选择要安装的配置${NC}"
        echo -e "${CYAN}↑/↓ 移动  空格 选择  a 全选  回车 确认  q 退出${NC}"
        echo ""

        for ((i=0; i<total; i++)); do
            local name="${items[$i]%%|*}"
            local desc="${items[$i]#*|}"
            local checkbox
            local line_color=""

            # 勾选框样式
            if [[ "${selected[$i]}" == true ]]; then
                checkbox="${GREEN}[✓]${NC}"
                line_color="${GREEN}"
            else
                checkbox="[ ]"
                line_color=""
            fi

            # 当前行高亮
            if [[ $i -eq $current ]]; then
                echo -e "  ${CYAN}▸${NC} ${checkbox} ${line_color}${BOLD}${name}${NC} - ${desc}"
            else
                echo -e "    ${checkbox} ${line_color}${name}${NC} - ${desc}"
            fi
        done

        echo ""
        # 显示已选择数量
        local count=0
        for ((i=0; i<total; i++)); do
            [[ "${selected[$i]}" == true ]] && ((count++))
        done
        echo -e "  已选择: ${GREEN}${count}${NC} 项"
    }

    # 初始绘制
    draw_menu

    # 读取按键
    while true; do
        # 读取单个字符
        IFS= read -rsn1 key

        case "$key" in
            # ESC 序列 (方向键)
            $'\x1b')
                # 读取后续字符，不使用超时
                read -rsn1 key2
                read -rsn1 key3
                case "$key2$key3" in
                    '[A') # 上
                        ((current > 0)) && ((current--))
                        ;;
                    '[B') # 下
                        ((current < total - 1)) && ((current++))
                        ;;
                esac
                ;;
            # 空格 - 切换选择
            ' ')
                if [[ "${selected[$current]}" == true ]]; then
                    selected[$current]=false
                else
                    selected[$current]=true
                fi
                ;;
            # a/A - 全选/取消全选
            'a'|'A')
                local all_selected=true
                for ((i=0; i<total; i++)); do
                    [[ "${selected[$i]}" != true ]] && all_selected=false
                done
                if [[ "$all_selected" == true ]]; then
                    for ((i=0; i<total; i++)); do
                        selected[$i]=false
                    done
                else
                    for ((i=0; i<total; i++)); do
                        selected[$i]=true
                    done
                fi
                ;;
            # 回车 - 确认
            '')
                break
                ;;
            # q/Q - 退出
            'q'|'Q')
                tput cnorm 2>/dev/null || true
                clear
                log_info "已取消安装"
                exit 0
                ;;
            # j - 下移 (vim style)
            'j')
                ((current < total - 1)) && ((current++))
                ;;
            # k - 上移 (vim style)
            'k')
                ((current > 0)) && ((current--))
                ;;
        esac

        # 重绘菜单
        draw_menu
    done

    # 恢复光标并清屏
    tput cnorm 2>/dev/null || true
    clear

    # 显示 Banner
    print_banner

    # 应用选择
    [[ "${selected[0]}" == true ]] && INSTALL_CLAUDE_AGENTS=true
    [[ "${selected[1]}" == true ]] && INSTALL_CLAUDE_SKILLS=true
    [[ "${selected[2]}" == true ]] && INSTALL_CLAUDE_COMMANDS=true
    [[ "${selected[3]}" == true ]] && INSTALL_CLAUDE_SETTINGS=true
    [[ "${selected[4]}" == true ]] && INSTALL_CURSOR_COMMANDS=true
    [[ "${selected[5]}" == true ]] && INSTALL_CURSOR_RULES=true

    # 检查是否选择了任何选项
    local has_selection=false
    for ((i=0; i<total; i++)); do
        [[ "${selected[$i]}" == true ]] && has_selection=true
    done

    if [[ "$has_selection" != true ]]; then
        log_error "未选择任何选项"
        exit 2
    fi
}

# 显示安装统计
show_statistics() {
    if [[ "$DRY_RUN" == true ]]; then
        return
    fi

    echo ""
    echo -e "${BOLD}安装统计:${NC}"
    echo -e "  ${GREEN}已安装: ${INSTALLED}${NC}"
    echo -e "  ${YELLOW}已跳过: ${SKIPPED}${NC}"
    echo -e "  ${RED}失败: ${FAILED}${NC}"
}

# 显示文件 diff
show_file_diff() {
    local file_path="$1"
    local src="${SOURCE_DIR}/${file_path}"
    local dst="${TARGET_DIR}/${file_path}"

    # 如果文件内容一致，不显示 diff
    if command -v cmp &> /dev/null; then
        if cmp -s "$src" "$dst"; then
            return 0
        fi
    elif command -v diff &> /dev/null; then
        if diff -q "$src" "$dst" &> /dev/null; then
            return 0
        fi
    fi

    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD}文件: ${file_path}${NC}"
    echo -e "${RED}--- 本地文件 (当前)${NC}"
    echo -e "${GREEN}+++ ai-dev-dotfiles 文件 (新)${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    # 使用 diff 显示差异
    if command -v diff &> /dev/null; then
        # 生成完整的 diff 输出并着色
        diff -u "$dst" "$src" 2>/dev/null | tail -n +3 | while IFS= read -r line; do
            case "$line" in
                -*)  echo -e "${RED}${line}${NC}" ;;
                +*)  echo -e "${GREEN}${line}${NC}" ;;
                @*)  echo -e "${CYAN}${line}${NC}" ;;
                *)   echo "$line" ;;
            esac
        done
    else
        echo -e "${YELLOW}(diff 命令不可用，无法显示差异)${NC}"
    fi

    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    # 如果 diff 内容很长，提示用户按键继续
    echo -e "  ${CYAN}按任意键查看下一个文件...${NC}"
    read -rsn1
}

# 处理跳过的文件 - 让用户选择要覆盖的文件
handle_skipped_files() {
    local total=${#SKIPPED_FILES[@]}

    if [[ $total -eq 0 ]]; then
        return
    fi

    # 非交互模式下跳过
    if [[ "$NON_INTERACTIVE" == true ]] || ! is_tty; then
        return
    fi

    echo ""
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}${BOLD}发现 ${total} 个已存在的文件被跳过${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo -e "是否要查看这些文件的差异，再选择是否覆盖？（推荐）"
    echo -e "  ${CYAN}y${NC} - 先查看差异，再选择是否覆盖"
    echo -e "  ${CYAN}n${NC} - 直接跳过，保留本地文件"
    echo ""
    read -rp "请选择 [y/N]: " choice

    case "$choice" in
        y|Y)
            # 显示每个文件的 diff
            for file in "${SKIPPED_FILES[@]}"; do
                show_file_diff "$file"
            done

            # 让用户选择要覆盖的文件
            select_files_to_overwrite
            ;;
        *)
            log_info "保留本地文件，不进行覆盖"
            ;;
    esac
}

# 选择要覆盖的文件 - 交互式多选
select_files_to_overwrite() {
    local total=${#SKIPPED_FILES[@]}
    local selected=()
    local current=0

    # 初始化选中状态数组
    for ((i=0; i<total; i++)); do
        selected[$i]=false
    done

    # 隐藏光标
    tput civis 2>/dev/null || true

    # 绘制菜单
    draw_overwrite_menu() {
        clear

        echo ""
        echo -e "${CYAN}${BOLD}选择要覆盖的文件${NC}"
        echo -e "${CYAN}↑/↓ 移动  空格 选择  a 全选  回车 确认  q 跳过${NC}"
        echo ""

        for ((i=0; i<total; i++)); do
            local file="${SKIPPED_FILES[$i]}"
            local checkbox
            local line_color=""

            if [[ "${selected[$i]}" == true ]]; then
                checkbox="${GREEN}[✓]${NC}"
                line_color="${GREEN}"
            else
                checkbox="[ ]"
                line_color=""
            fi

            if [[ $i -eq $current ]]; then
                echo -e "  ${CYAN}▸${NC} ${checkbox} ${line_color}${BOLD}${file}${NC}"
            else
                echo -e "    ${checkbox} ${line_color}${file}${NC}"
            fi
        done

        echo ""
        local count=0
        for ((i=0; i<total; i++)); do
            [[ "${selected[$i]}" == true ]] && ((count++))
        done
        echo -e "  已选择: ${GREEN}${count}${NC} 个文件将被覆盖"
    }

    # 初始绘制
    draw_overwrite_menu

    # 读取按键
    while true; do
        IFS= read -rsn1 key

        case "$key" in
            $'\x1b')
                read -rsn1 key2
                read -rsn1 key3
                case "$key2$key3" in
                    '[A') ((current > 0)) && ((current--)) ;;
                    '[B') ((current < total - 1)) && ((current++)) ;;
                esac
                ;;
            ' ')
                if [[ "${selected[$current]}" == true ]]; then
                    selected[$current]=false
                else
                    selected[$current]=true
                fi
                ;;
            'a'|'A')
                local all_selected=true
                for ((i=0; i<total; i++)); do
                    [[ "${selected[$i]}" != true ]] && all_selected=false
                done
                if [[ "$all_selected" == true ]]; then
                    for ((i=0; i<total; i++)); do
                        selected[$i]=false
                    done
                else
                    for ((i=0; i<total; i++)); do
                        selected[$i]=true
                    done
                fi
                ;;
            '')
                break
                ;;
            'q'|'Q')
                tput cnorm 2>/dev/null || true
                clear
                log_info "跳过覆盖操作"
                return
                ;;
            'j') ((current < total - 1)) && ((current++)) ;;
            'k') ((current > 0)) && ((current--)) ;;
        esac

        draw_overwrite_menu
    done

    # 恢复光标
    tput cnorm 2>/dev/null || true
    clear

    # 执行覆盖
    local overwrite_count=0
    for ((i=0; i<total; i++)); do
        if [[ "${selected[$i]}" == true ]]; then
            local file="${SKIPPED_FILES[$i]}"
            local src="${SOURCE_DIR}/${file}"
            local dst="${TARGET_DIR}/${file}"

            if cp "$src" "$dst" 2>/dev/null; then
                log_success "已覆盖: $file"
                ((overwrite_count++))
                ((INSTALLED++))
                ((SKIPPED--))
            else
                log_error "覆盖失败: $file"
            fi
        fi
    done

    if [[ $overwrite_count -gt 0 ]]; then
        echo ""
        log_info "已覆盖 ${overwrite_count} 个文件"
    fi
}

# 执行安装
run_installation() {
    # 展开 --all 选项
    if [[ "$INSTALL_ALL" == true ]]; then
        INSTALL_CLAUDE_AGENTS=true
        INSTALL_CLAUDE_SKILLS=true
        INSTALL_CLAUDE_COMMANDS=true
        INSTALL_CLAUDE_SETTINGS=true
        INSTALL_CURSOR_COMMANDS=true
        INSTALL_CURSOR_RULES=true
    fi

    # 检查是否选择了任何配置
    if [[ "$INSTALL_CLAUDE_AGENTS" != true ]] && \
       [[ "$INSTALL_CLAUDE_SKILLS" != true ]] && \
       [[ "$INSTALL_CLAUDE_COMMANDS" != true ]] && \
       [[ "$INSTALL_CLAUDE_SETTINGS" != true ]] && \
       [[ "$INSTALL_CURSOR_COMMANDS" != true ]] && \
       [[ "$INSTALL_CURSOR_RULES" != true ]]; then
        log_error "未选择任何配置"
        log_info "使用 --help 查看可用选项，或运行不带参数以进入交互式模式"
        exit 2
    fi

    # 显示安装信息
    if [[ "$DRY_RUN" == true ]]; then
        log_info "=== 预览模式（不会实际执行）==="
    else
        log_info "=== 开始安装 ==="
    fi
    echo -e "目标目录: ${CYAN}${TARGET_DIR}${NC}"
    echo ""

    # 执行安装
    [[ "$INSTALL_CLAUDE_AGENTS" == true ]] && install_files "Claude Agents" "${CLAUDE_AGENTS[@]}"
    [[ "$INSTALL_CLAUDE_SKILLS" == true ]] && install_files "Claude Skills" "${CLAUDE_SKILLS[@]}"
    [[ "$INSTALL_CLAUDE_COMMANDS" == true ]] && install_files "Claude Commands" "${CLAUDE_COMMANDS[@]}"
    [[ "$INSTALL_CLAUDE_SETTINGS" == true ]] && install_files "Claude Settings" "${CLAUDE_SETTINGS[@]}"
    [[ "$INSTALL_CURSOR_COMMANDS" == true ]] && install_files "Cursor Commands" "${CURSOR_COMMANDS[@]}"
    [[ "$INSTALL_CURSOR_RULES" == true ]] && install_files "Cursor Rules" "${CURSOR_RULES[@]}"

    # 处理跳过的文件（显示 diff 并让用户选择覆盖）
    if [[ "$DRY_RUN" != true ]]; then
        handle_skipped_files
    fi

    # 显示统计
    show_statistics

    # 完成信息
    if [[ "$DRY_RUN" != true ]]; then
        echo ""
        if [[ $FAILED -eq 0 ]]; then
            log_success "=== 安装完成 ==="
        else
            log_warn "=== 安装完成（有 ${FAILED} 个文件失败）==="
        fi
        echo ""
        echo -e "提示："
        echo -e "  - Claude Code 配置位于 ${CYAN}.claude/${NC} 目录"
        echo -e "  - Cursor 配置位于 ${CYAN}.cursor/${NC} 目录"
        echo -e "  - 重启 IDE 以加载新配置"
    fi

    # 如果有失败，返回非零退出码
    if [[ $FAILED -gt 0 ]]; then
        exit 1
    fi
}

# =============================================================================
# 主程序
# =============================================================================

main() {
    # 检测颜色支持
    if ! supports_color; then
        disable_colors
    fi

    # 解析参数
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --all|-a)
                INSTALL_ALL=true
                INTERACTIVE=false
                shift
                ;;
            --claude-agents)
                INSTALL_CLAUDE_AGENTS=true
                INTERACTIVE=false
                shift
                ;;
            --claude-skills)
                INSTALL_CLAUDE_SKILLS=true
                INTERACTIVE=false
                shift
                ;;
            --claude-commands)
                INSTALL_CLAUDE_COMMANDS=true
                INTERACTIVE=false
                shift
                ;;
            --claude-settings)
                INSTALL_CLAUDE_SETTINGS=true
                INTERACTIVE=false
                shift
                ;;
            --cursor-commands)
                INSTALL_CURSOR_COMMANDS=true
                INTERACTIVE=false
                shift
                ;;
            --cursor-rules)
                INSTALL_CURSOR_RULES=true
                INTERACTIVE=false
                shift
                ;;
            --claude)
                INSTALL_CLAUDE_AGENTS=true
                INSTALL_CLAUDE_SKILLS=true
                INSTALL_CLAUDE_COMMANDS=true
                INSTALL_CLAUDE_SETTINGS=true
                INTERACTIVE=false
                shift
                ;;
            --cursor)
                INSTALL_CURSOR_COMMANDS=true
                INSTALL_CURSOR_RULES=true
                INTERACTIVE=false
                shift
                ;;
            --force|-f)
                FORCE_OVERWRITE=true
                shift
                ;;
            --dry-run|-n)
                DRY_RUN=true
                shift
                ;;
            --non-interactive)
                NON_INTERACTIVE=true
                INTERACTIVE=false
                shift
                ;;
            --target|-t)
                TARGET_DIR="$2"
                shift 2
                ;;
            --source|-s)
                SOURCE_URL="$2"
                shift 2
                ;;
            --branch|-b)
                SOURCE_BRANCH="$2"
                shift 2
                ;;
            --quiet|-q)
                QUIET=true
                shift
                ;;
            --verbose|-v)
                VERBOSE=true
                shift
                ;;
            --no-color)
                disable_colors
                shift
                ;;
            --help|-h)
                show_help
                exit 0
                ;;
            --version)
                echo "ai-dev-dotfiles Installer v${VERSION}"
                exit 0
                ;;
            *)
                log_error "未知选项: $1"
                echo "使用 --help 查看可用选项"
                exit 2
                ;;
        esac
    done

    # 显示 Banner
    print_banner

    # 检测安装源
    detect_source

    # 如果是远程安装，先克隆仓库
    if [[ "$SOURCE_TYPE" == "remote" ]]; then
        check_dependencies
        clone_source
    fi

    # 验证目标目录
    if [[ ! -d "$TARGET_DIR" ]]; then
        log_error "目标目录不存在: $TARGET_DIR"
        exit 5
    fi

    # 转换为绝对路径
    TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
    log_verbose "目标目录（绝对路径）: $TARGET_DIR"

    # 交互模式
    if [[ "$INTERACTIVE" == true ]] && [[ "$NON_INTERACTIVE" != true ]]; then
        interactive_select
    fi

    # 执行安装
    run_installation
}

main "$@"
