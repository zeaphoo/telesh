#!/usr/bin/env bash
# 打包脚本共用的小工具。只应在 set -euo pipefail 之后 source。

# 某个 Cargo 清单对应的 target 目录（兼容自定义 CARGO_TARGET_DIR）。
cargo_target_dir() {
    local manifest="$1"
    cargo metadata --no-deps --format-version 1 --manifest-path "$manifest" |
        node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>console.log(JSON.parse(s).target_directory))'
}

# dpkg / Linux 产物用的架构名（amd64/arm64，而不是 uname 的 x86_64/aarch64）。
linux_arch() {
    case "$(uname -m)" in
        x86_64 | amd64) echo amd64 ;;
        aarch64 | arm64) echo arm64 ;;
        *) uname -m ;;
    esac
}

require_cmd() {
    for command in "$@"; do
        if ! command -v "$command" >/dev/null 2>&1; then
            echo "缺少命令: $command" >&2
            exit 1
        fi
    done
}

# 断言 deb 里的版本号是 Debian 的预发布写法（`~` 而不是 `-`）。
#
# semver 的预发布一定带 `-`（0.1.0-rc.1），而 dpkg 把第一个 `-` 之后的部分当作
# revision：解析成 upstream=0.1.0、revision=rc.1，于是排序变成
# 0.1.0-rc.1 > 0.1.0 —— 预发布反而高于正式版，正式版发布后 apt 不认为这是升级。
# Debian 的写法是 `~`（0.1.0~rc.1 < 0.1.0）。cargo-deb 会自动做这个映射，
# Tauri 的 bundler 不会（由 package-linux-app.sh 手工重写 control）。这里兜底
# 断言，避免上述任一方行为变化时静默产出排序错误的包。
#
#   $1 = deb 路径；$2 = check-release-version.sh 打印的裸版本（如 0.1.0-rc.1）
check_deb_version() {
    local deb="$1" semver="$2"
    local version upstream want

    version="$(dpkg-deb -f "$deb" Version)"
    if [[ -z "$version" ]]; then
        echo "无法从 deb 读取 Version：$deb" >&2
        return 1
    fi

    # 与 dpkg 的解析保持一致：第一个 `-` 之前是 upstream_version。
    upstream="${version%%-*}"
    want="${semver/-/\~}"
    if [[ "$upstream" != "$want" ]]; then
        echo "deb 版本号与清单版本不一致：$deb" >&2
        echo "  Version: ${version}（dpkg 解析出的 upstream: ${upstream}，期望: ${want}）" >&2
        if [[ "$semver" == *-* ]]; then
            echo "  semver 预发布必须把第一个 '-' 换成 '~'：否则 dpkg 把 -${semver#*-} 当成 revision，" >&2
            echo "  排序结果 ${semver} > ${semver%%-*}（预发布高于正式版），升级链会断。" >&2
        else
            echo "  清单版本 ${semver} 是正式版，deb 里却带着预发布后缀（~ 之后的都是低版本）。" >&2
        fi
        return 1
    fi

    # 预发布必须严格低于同名的正式版，用 dpkg 自己的排序规则验一遍。
    if [[ "$semver" == *-* ]] &&
        ! dpkg --compare-versions "$version" lt "${semver%%-*}"; then
        echo "deb 版本排序错误：${version} 不 < ${semver%%-*}（预发布应低于正式版）：$deb" >&2
        return 1
    fi
}

# 断言前端确实被 rust-embed 嵌进了二进制：从 dist/index.html 取出带 hash 的
# JS 资源名，再在二进制里找这个字符串（rust-embed 默认不压缩，直接可搜）。
verify_ui_embedded() {
    local bin="$1" index="$2"
    local asset
    asset="$(grep -o 'assets/[^"]*\.js' "$index" | head -n1)"
    if [[ -z "$asset" ]]; then
        echo "无法从 $index 解析出 JS 资源" >&2
        exit 1
    fi
    if ! grep -aqF "$asset" "$bin"; then
        echo "$bin 内没有找到前端资源 $asset（rust-embed 没生效？）" >&2
        exit 1
    fi
    echo "  嵌入校验通过：$(basename "$bin") <- $asset"
}
