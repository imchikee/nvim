# 设计决策与迁移进度

## 当前进度

新配置已能独立运行，仍处于与 AstroNvim 并行使用的阶段。
启动方法、快捷键和运行依赖见 [README](../README.md)。

| 提交 | 已完成 |
| --- | --- |
| `070fa86` | 移除 Kickstart 模板，建立独立的基础选项和快捷键 |
| `ba2ad16` | 通过共享调色板接入 Utopia 主题，支持动态刷新、回退和恢复 |
| `21a27ca` | 接入 Tree-sitter、C/C++ 与 Lua 的 LSP、单词和 LSP 补全 |

此前在 Neovim 0.13 上验证过。换机后若补全或高亮缺失，先检查该机器的
解析器、查询文件和 `PATH`。新配置不会加载 AstroNvim 的 Mason 工具。
此前 Lua 语言服务器已验证可用，但当时日常启动环境的 `PATH` 仍需配置。
可在 Lua 文件中运行 `:checkhealth vim.lsp` 确认当前机器的状态。

后续按实际使用中的缺口确定迁移顺序。尚未决定何时切换默认配置。

## 为什么从零开始

仓库最初基于 Kickstart。新版 Neovim 已提供插件管理、LSP 和补全等基础能力，
可以从小规模的 `init.lua` 开始，逐项理解和验证。因此移除了模板，保留 Git
历史。当前没有外部插件。以后遇到原生能力难以满足的需求，可以通过
`vim.pack` 添加插件，无需再维护一套插件管理器。

使用独立的 `nvim-dev` 应用名隔离配置和运行数据，让日常工作可以继续使用
AstroNvim。保留常用的 Space 快捷键和分屏操作习惯，降低迁移成本。

## 为什么选 Lua

Lua 可以直接调用 Neovim API。讨论过 C/C++ 和 Python，前者会增加编译与调试
成本，后者通过远程接口控制编辑器需要额外的运行环境。日常配置用 Lua
即可。用户可以从正在使用的选项和映射学起，无需先系统学习一门语言。

## 壁纸配色由谁负责

- **Utopia** 从壁纸取色，定义各应用共享的颜色含义，生成
  [palette.json](https://github.com/imchikee/utopia/blob/main/schemas/palette.schema.json)。
- **nvim** 在 [lua/utopia.lua](../lua/utopia.lua) 中读取、校验和监听调色板，
  在 [colors/utopia.lua](../colors/utopia.lua) 中定义编辑器和语法高亮。

直接读取共享 JSON，避免依赖 Kitty 的配置格式。共享颜色含义让不同应用保持
一致，具体的可读性取舍留给编辑器。例如单色壁纸下仍需区分函数、关键字与
字符串，诊断和差异高亮则使用固定颜色。未安装 Utopia 或调色板不可用时，
使用内置深色主题，恢复可用后自动跟随壁纸。
