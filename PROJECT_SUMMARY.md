# TOML.lua - 项目摘要

**纯 Lua 5.4 TOML 1.0.0 解析器和序列化器**
**版本**: 1.0.0
**状态**: ✅ 生产就绪
**日期**: 2026-04-27

---

## 🎯 项目状态

**100% TOML 1.0.0 合规** - 完整的双向支持

## ✅ 功能

### 数据类型支持（完整）
- ✅ 字符串（基本、字面、多行）
- ✅ 整数（十进制、二进制、八进制、十六进制）
- ✅ 浮点数（带指数表示、inf/nan）
- ✅ 布尔值
- ✅ DateTime（RFC 3339 - 偏移量、本地、日期、时间）
- ✅ 数组（包括表数组）
- ✅ 表（内联、点号键、嵌套）

### API 函数
- `toml.parse(input)` - 解析 TOML 字符串
- `toml.parse_file(path)` - 解析 TOML 文件
- `toml.encode(data, options)` - 编码为 TOML（默认易读）
- `toml.encode_file(data, path, options)` - 写入 TOML 文件

### 关键特性
- ⚡ **快速**: 15K+ 解析操作/秒，160K+ 编码操作/秒
- ✅ **零依赖**: 纯 Lua 5.4
- 📝 **清晰的错误**: 带上下文的行/列号
- 🔄 **往返安全**: 数据通过解析/编码循环保留
- 📖 **易读输出**: 默认格式使用 [[array]] 语法

## 📊 测试覆盖率

**165/165 测试通过（100% 通过率）**
- 错误处理：7 个测试
- 词法分析器：28 个测试
- AST：12 个测试
- 解析器：14 个测试
- 序列化器：18 个测试
- 主模块：28 个测试
- DateTime：27 个测试
- TOML 规范：19 个测试
- 集成：12 个测试

## 📚 文档

- **README.md** - 快速开始和概述
- **API.md** - 完整的 API 参考
- **GUIDE.md** - 用户指南、模式和最佳实践
- **CHANGELOG.md** - 版本历史

## 🔧 安装

```bash
# 复制到您的项目
cp -r src/toml.lua /path/to/project/src/
cp -r src/toml /path/to/project/src/

# 或使用 LuaRocks
luarocks install toml.lua-1.0.0-1.rockspec
```

## 💡 快速示例

```lua
local toml = require("toml")

-- 解析 TOML 文件
local config = toml.parse_file("config.toml")

-- 修改
config.new_setting = true

-- 编码回来（默认使用易读格式）
toml.encode_file(config, "config.toml")
```

---

**详细 API 文档请参见 [API.md](API.md)**
**用户指南和示例请参见 [GUIDE.md](GUIDE.md)**
