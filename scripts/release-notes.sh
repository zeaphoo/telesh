#!/usr/bin/env bash
# 从 CHANGELOG 抽取某个版本的条目，作为 GitHub Release 正文。
#
# 用法：
#   ./scripts/release-notes.sh 0.2.0          # 英文（CHANGELOG.md）
#   ./scripts/release-notes.sh --zh 0.2.0     # 中文（CHANGELOG.zh-CN.md）
#   ./scripts/release-notes.sh --zh           # 中文，版本取当前清单版本
#   ./scripts/release-notes.sh                # 英文，版本取当前清单版本
#
# 条目格式见 Keep a Changelog：`## [<version>] - <date>` 起、到下一个 `## [` 止。
# 找不到该版本条目时以非零码退出（发布闸门据此拦截）。

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHANGELOG="$ROOT/CHANGELOG.md"

version_args=()
for arg in "$@"; do
    case "$arg" in
        --zh | --zh-CN) CHANGELOG="$ROOT/CHANGELOG.zh-CN.md" ;;
        --en) CHANGELOG="$ROOT/CHANGELOG.md" ;;
        -h | --help)
            sed -n '2,13p' "${BASH_SOURCE[0]}" | sed -e 's/^# \{0,1\}//'
            exit 0
            ;;
        -*)
            echo "未知选项：$arg（可用：--zh / --en）" >&2
            exit 2
            ;;
        *) version_args+=("$arg") ;;
    esac
done

if [[ ${#version_args[@]} -gt 1 ]]; then
    echo "只能指定一个版本，收到：${version_args[*]}" >&2
    exit 2
fi

VERSION="${version_args[0]:-}"
if [[ -z "$VERSION" ]]; then
    VERSION="$("$ROOT/scripts/check-release-version.sh")"
fi

if [[ ! -f "$CHANGELOG" ]]; then
    echo "缺少 $(basename "$CHANGELOG")" >&2
    exit 1
fi

notes="$(awk -v ver="## [$VERSION]" '
    index($0, ver) == 1 { inside = 1; next }
    inside && index($0, "## [") == 1 { exit }
    # 文件末尾的链接定义（`[x]: https://…`）不属于条目正文
    inside && /^\[[^]]+\]: / { exit }
    inside { print }
' "$CHANGELOG" | sed -e '/./,$!d' | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}')"

if [[ -z "$notes" ]]; then
    echo "$(basename "$CHANGELOG") 缺少版本 $VERSION 的条目（应为 '## [$VERSION] - <date>'）" >&2
    exit 1
fi

printf '%s\n' "$notes"
