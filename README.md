# Neovim configuration

基于 LazyVim，主要用于 Linux / SSH，兼顾 Windows。保留 Go / Rust / Python / TypeScript、Telescope + Snacks、Oil、Git、测试及调试工作流。

## 环境要求

- Neovim >= 0.11.3，本配置已在 0.13.0 上验证。
- Git、ripgrep、fd、C 编译器、tar、curl，以及与 nvim-treesitter 匹配的 tree-sitter CLI。
- Go、Node.js/npm、Python，以及 Rust 的 rustup 工具链，按使用的语言安装。
- Rust 运行 `rustup component add rustfmt clippy`，Mason 负责安装 rust-analyzer。
- Nerd Font 用于图标；SSH 终端需支持 OSC52 复制。

Ubuntu 22.04 等较旧系统需留意 tree-sitter CLI 预编译包的 glibc 要求；
可使用发行版兼容的版本或从源码构建，而不是强行运行不兼容的二进制。

LazyVim 使用 16.x；rustaceanvim 使用兼容 Neovim 0.11 的 8.x。
Treesitter 的 Neovim 版本兼容由 LazyVim 管理。升级前运行 `:checkhealth` 检查缺失依赖。

## 安装与更新

Linux 配置目录：`~/.config/nvim`；Windows：`%LOCALAPPDATA%/nvim`。
已有配置请先备份，再将本仓库克隆到对应目录。

首次启动等待插件与 Mason 工具安装完成，然后重启。外部工具版本由 Mason / rustup 管理，
不包含在 `lazy-lock.json` 中。

- `:Lazy restore`：恢复仓库锁文件中的插件版本。
- `:Lazy update`：更新兼容范围内的插件；验证后提交新的锁文件。
- `:TSUpdate`：同步解析器。
- `:LazyExtras` 管理扩展，当前启用了 Go、LuaSnip、Neotest、Harpoon 2 和 Treesitter Context。

## 配置入口

- `lua/plugins/lsp.lua` 加载 Python、TypeScript 和 Lua 的配置，并启用 JSON 语言服务。
- Go 使用官方 Extra。`lua/plugins/go-lang.lua` 加载 `lua/lsp/gopls.lua`，lint 按当前文件所在的包执行。
- Rust 由 rustaceanvim 单独启动，避免重复 rust-analyzer。见 [Rust 性能说明](RUST_OPTIMIZATION.md)。
- Treesitter、Mason、格式化和 lint 保留 LazyVim 的初始化，只覆盖选项。
- Python 诊断由 Ruff LSP 提供，避免 nvim-lint 重复运行 Ruff。
- Go 测试使用官方 Extra 配套的 neotest-golang；Rust 测试使用 rustaceanvim adapter。
- 自动保存：离开缓冲区立即保存，退出插入模式后延迟两秒保存；提交信息不自动保存。
- 大文件保持真实文件类型；不再用 rust_off 关闭整套语言功能。

## SSH 和本地桌面

仅在存在 `SSH_CONNECTION` 或 `SSH_TTY` 时启用 OSC52 复制，并将 HTTP(S) 链接复制到本地剪贴板。
SSH 下的 `p` / `"+p` 使用 Neovim 内已有寄存器内容，不主动向终端查询剪贴板；
粘贴桌面剪贴板内容请使用终端粘贴快捷键。tmux 还需允许剪贴板透传。

Windows / 本地 Linux 会话使用 Neovim 的本地剪贴板和 URL 打开功能。

## 笔记目录

Obsidian 使用社区维护的 `obsidian-nvim/obsidian.nvim` 3.x，默认笔记目录为
`~/workspace/TheForest`，可用环境变量 `OBSIDIAN_VAULT` 指定已有笔记库。
原先 root 用户的 `/root/workspace/TheForest` 路径保持一致。命令更新为
`:Obsidian new`、`:Obsidian search` 等，原来的 `<leader>o...` 键位保留。

## 源码阅读

按 `<leader>uR` 或运行 `:ReadingMode` 切换阅读模式。默认关闭，开启时状态栏显示 `READ`。
模式作用于当前 Neovim 实例的所有缓冲区。它暂停自动保存和保存时格式化，隐藏行内诊断文字，
保留诊断标记、LSP 导航和手动 `:w`。再次切换会恢复原设置。退出前可用 `:ls +` 查看未保存的修改。

Treesitter Context 默认在窗口顶部显示最多三行上下文，按 `<leader>ut` 切换。
进入阅读模式时会临时开启上下文，离开后恢复原状态。

Harpoon 2 按工作目录保存书签。从仓库根目录启动 Neovim，可以在多个子项目间共用同一组书签。
按 `<leader>H` 添加当前文件，按 `<leader>h` 编辑书签列表，按 `<leader>1` 到 `<leader>9` 跳转。
在支持调用层级的语言中，用 `gai` 查看谁调用了当前函数，`gao` 查看它调用了哪些函数。

## Codex 分屏

需在终端中安装并登录 Codex CLI，确保 `codex` 在 PATH 中。Sidekick 使用已有的 CLI 配置，
从当前工作目录启动。它不启用 Copilot 补全。按 `<leader>aa`、`:Codex` 或 `:CodexToggle`
打开或隐藏右侧分屏，宽度约占 40%。在分屏内按 `Ctrl-z` 返回代码，按 `Ctrl-q` 隐藏分屏。
隐藏后重新打开可以继续当前会话。

以下快捷键将内容填入 Codex 输入框，按回车提交。中文模板要求只分析代码，
这是提示语，CLI 的写入权限仍由 Codex 自己的设置决定。

| 键位 | 填入的内容 |
| --- | --- |
| `<leader>af` / `<leader>at` | 文件绝对路径 / 带行列号的光标位置 |
| `<leader>av` | 选区原文和行号范围，仅可视模式 |
| `<leader>ae` | 中文源码走读，包含职责、设计取舍和下一处阅读建议 |
| `<leader>ac` | 分析调用链和异步边界 |
| `<leader>ar` | 代码审查，关注可复现的问题和测试 |
| `<leader>ax` | 分析当前文件或选中行里的诊断信息 |
| `<leader>ap` | 选择以上四个中文模板 |

例如，按 `V` 选中一段代码，再按 `<leader>ae`。检查右侧的选区和提示语，补充问题后按回车。
普通模式下模板引用光标位置。可视模式下模板还附带当前缓冲区里的选区文本。

## 常用键位

| 键位 | 功能 |
| --- | --- |
| `<leader>ff` / `<leader>fg` | Telescope 文件搜索 / Snacks 全局搜索 |
| `-` | Oil 文件管理 |
| `<leader>cf` / `<leader>cL` | 格式化 / 手动 lint |
| `<leader>cP` | 复制当前文件的绝对路径和行号，如 `/project/main.go:42` |
| `<leader>tt` / `<leader>tf` / `<leader>tT` | 最近测试 / 当前文件 / 当前模块测试 |
| `<leader>rr` / `<leader>rx` / `<leader>rc` | 重启 Rust LSP / 停止 / 重新加载工作区 |
| `<leader>dgt` | 调试最近的 Go 测试 |
| `<leader>aa` | 显示或隐藏 Codex 分屏 |

`<leader>cP` 优先使用系统剪贴板。没有可用的剪贴板工具时，支持 OSC 52 的终端仍可接收复制内容。
若两者均不可用，按 `p` 可在 Neovim 内粘贴。

注释、自动配对和缩进线使用 LazyVim 默认实现。普通源码超过 3 MiB 时进入大文件模式，压缩文件仍按平均行长判断。

`<leader>ms` 或 `:MemoryStatus` 显示 Neovim 进程和 Lua 堆的内存占用。
`<leader>mc` 或 `:MemoryCleanup` 只触发 Lua 垃圾回收，保留寄存器、搜索和撤销历史。
切换目录和回收内存都不会停止语言服务。

## 验证

插件安装完成后，在仓库目录运行：

```sh
nvim --headless "+lua dofile('tests/smoke.lua')"
nvim --headless "+lua dofile('tests/reading.lua')"
nvim --headless "+lua dofile('tests/codex.lua')"
nvim --clean -l tests/ssh.lua
```

此检查加载真实插件并验证 LSP 参数、LuaSnip 展开、测试适配器、目录切换和大 Rust 文件的文件类型。
它需要当前 Neovim 的配置目录指向本仓库。验证用的缓冲区和临时文件会被清理。

同时在自己的项目中验证 `gd`、补全、保存格式化、测试和调试；
使用 `:checkhealth vim.lsp`、`:checkhealth nvim-treesitter` 和 `:ConformInfo` 排查外部工具问题。
