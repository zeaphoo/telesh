# 变更日志

本文件记录项目的所有重要变更。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，
版本号遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

英文版见 [`CHANGELOG.md`](CHANGELOG.md)（GitHub Release 正文以其为准，中文条目附在其后）。

## [未发布]

## [0.2.0] - 2026-11-29

首个 `0.2.0` 正式版，汇总了 `0.1.0-rc.*` 预发布版本的全部内容。

### 新增

- agent 观测 CLI：`status`、`ports`、`logs`（支持 `--follow` / `--id`）与
  `account`，均可输出 `--json`，不打开面板也能查看运行状态。
- server 运维 CLI：`status`、`clients`、`tunnels`、`metrics`（含 Prometheus
  输出）、`open`，以及 `config path|show|get|set|unset|keys|validate`。
  配置修改保留 TOML 注释、写入前校验、原子落盘；监听地址 / TLS 变更仍需重启。
- `docs/cli.md` 记录 headless CLI 与服务端运维命令。
- 中英文双份 README（English / 简体中文），含 agent 与 server 面板截图。

### 变更

- 桌面外壳统一 bundle id 为 `net.quadhub.telesh` 与
  `net.quadhub.telesh-server`；数据目录收敛到各自的应用数据目录。

### 修复

- Linux `deb` 包新增断言：预发布版本必须用 Debian 的 `~` 写法
  （`0.1.0~rc.2`），否则 dpkg 会把 `-rc.2` 当成 revision，预发布反而排在正式版
  之上，`apt` 不会把它当作升级。
- agent：把阻塞操作移出异步流程，面板与控制连接不再卡住。

## [0.1.0-rc.2] - 2026-11-29

### 新增

- agent CLI：`status`、`ports`、`logs`（支持 `--follow` / `--id`）与
  `account`，用于在不打开 Web 面板的情况下观测运行中的 agent；均支持 `--json`。
- server CLI：`status`、`clients`、`tunnels`、`metrics`（含 Prometheus 输出）、
  `open`，以及 `config path|show|get|set|unset|keys|validate`。配置修改保留
  TOML 注释、写入前校验、原子落盘；监听地址 / TLS 变更仍需重启。
- 在 `docs/cli.md` 中记录 CLI 能力。

### 修复

- Linux 打包：新增断言要求 `deb` 版本号使用 Debian 的 `~` 预发布写法
  （`0.1.0~rc.2`），保证预发布在 `apt` / `dpkg` 中始终低于正式版，而不是高于它。
- agent：把阻塞操作移出异步流程，面板与控制连接不再卡住。

## [0.1.0-rc.1] - 2026-11-02

### 新增

- agent / server 的隧道控制面与数据面：把本地 HTTP/TCP 服务通过公网入口暴露，
  数据面用 yamux 在 agent 主动发起的连接上复用多路流。
- P2P 模式：通过 iroh QUIC 把远端服务映射到本机，支持打洞与自动中继回退。
- agent 的本地观测面板与 server 的管理面板，均通过 `rust-embed` 编进各自二进制
  （无需外部 web 资源）。
- CLI 子命令 `http`、`tcp`、`p2p`、`connect`、`publish`、`open`，以及可配置的
  数据目录与面板端口。
- agent / server 的 Tauri 桌面外壳：托盘集成、窗口指向本地面板、随包携带 headless
  sidecar。
- Linux 服务安装包（`deb` / `rpm`），含 systemd 单元、独立服务用户、数据目录与
  配置样例。
- 独立命令行压缩包：Linux/macOS `tar.gz`、Windows `zip`，内含二进制、配置样例、
  许可证与 README。
- 桌面客户端打包：Linux `deb` / `AppImage`、Windows NSIS / MSI / 便携 `zip`、
  macOS `dmg`（可选 Developer ID 签名与公证）。
- GitHub Actions CI：测试、前端构建、应用检查与打包构建。
- tag 驱动的 GitHub Release 工作流：服务包、CLI 压缩包与桌面客户端，带版本/tag
  校验，Release 正文从本文件抽取。

### 变更

- server 预留了版本策略接缝，便于后续加入配额与子域名规则。
- 桌面 sidecar 二进制改名为 `telesh-sidecar` / `telesh-server-sidecar`，避免与
  Linux 上 headless 服务包的文件冲突。
- `cargo build --release` 要求对应前端已构建；纯源码构建仍可用
  `TELESH_ALLOW_EMPTY_UI=1` 放行。

### 修复

- `tunnel_resp` 的错误变体无法在线上传输。
- 面板返回的错误类型响应不再被误判为「agent 正在运行」；agent 未运行时 CLI 会给出
  可操作的提示。
- Windows：未设置 `HOME` 时，默认数据目录与 `~` 展开回退到 `USERPROFILE`。

[未发布]: https://github.com/zeaphoo/telesh/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/zeaphoo/telesh/releases/tag/v0.2.0
[0.1.0-rc.2]: https://github.com/zeaphoo/telesh/releases/tag/v0.1.0-rc.2
[0.1.0-rc.1]: https://github.com/zeaphoo/telesh/releases/tag/v0.1.0-rc.1
