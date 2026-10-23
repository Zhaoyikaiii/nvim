# Rust 性能与语言服务

Rust 配置位于 `lua/plugins/rust.lua`，在插件初始化前写入 `vim.g.rustaceanvim`。
Neovim 的另一条 LSP 管理路径禁用了 `rust_analyzer`，避免同一项目启动两个客户端。

## 默认行为

- 使用项目默认 Cargo features，不强制启用全部 features。
- 保留 proc-macro 展开、自动导入及正常诊断。
- 保存检查使用 clippy。
- 排除 `.git`、`target`、`node_modules`、`dist` 目录。
- 大文件仍然是 `rust` 文件类型，语言服务不会因文件大小被整体禁用。
- rustaceanvim 保持在 8.x，以兼容 Neovim 0.11；所有机器升级到 0.12 后再评估 9.x。

## 遇到内存或延迟问题

先区分 Neovim、rust-analyzer 和 cargo/rustc 进程的占用。Neovim 的 Lua 垃圾回收
不能回收 rust-analyzer 的内存，编辑器的内存阈值也不构成语言服务器的硬性上限。

在真实项目中对比修改前后的进程内存和响应时间，再按需调整：

1. 检查工作区是否打开了不需要的 crate，是否启用了不需要的 Cargo features。
2. 将低内存项目的 `cargo.features`、`numThreads`、`cachePriming.enable` 或
   `lru.capacity` 设为适合实际项目的值。较小缓存可能增加重新计算。
3. 如频繁 clippy 导致等待，可将 `check.command` 改为 `check`，另行运行 clippy。
4. 需要时用 `<leader>rr` 手动重启，而不是用定时器停止其他项目的语言服务。

不承诺固定的 512MB 上限或未经测量的启动加速比例。
当前参数含义以 [rust-analyzer 官方配置文档](https://rust-analyzer.github.io/book/configuration.html) 为准。
