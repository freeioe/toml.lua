# TOML.lua 使用说明

## 快速开始

### 安装

只需复制一个文件到您的项目：

```bash
cp toml.lua /path/to/your/project/
```

### 基本使用

```lua
local toml = require("toml")

-- 解析 TOML 字符串
local data = toml.parse([[
  name = "MyApp"
  version = "1.0.0"
  debug = true
  
  [database]
  host = "localhost"
  port = 5432
]])

print(data.name)           -- "MyApp"
print(data.database.host)  -- "localhost"
print(data.database.port)  -- 5432

-- 编码 Lua 表为 TOML
local config = {
  app = "MyApp",
  servers = {"server1", "server2"},
  database = {
    host = "localhost",
    port = 5432
  }
}

local toml_string = toml.encode(config)
print(toml_string)

-- 从文件读取
local config_data = toml.parse_file("config.toml")

-- 保存到文件
toml.encode_file(config_data, "output.toml")
```

## 编码选项

```lua
local data = {
  name = "test",
  items = {1, 2, 3}
}

-- 默认：易读格式（使用 [[array]] 语法）
local readable = toml.encode(data)

-- 紧凑格式（内联数组）
local compact = toml.encode(data, {
  use_array_table_format = false
})

-- 排序键
local sorted = toml.encode(data, {
  sort_keys = true
})

-- 自定义缩进
local custom = toml.encode(data, {
  indent = 4
})
```

## 完整功能列表

- ✅ 解析 TOML 字符串和文件
- ✅ 编码 Lua 表为 TOML
- ✅ 支持所有 TOML 1.0.0 数据类型
- ✅ 往返安全（parse → encode → parse）
- ✅ 清晰的错误信息（带行号和列号）
- ✅ RFC 3339 日期时间支持
- ✅ 表数组（[[array]]）语法
- ✅ 零依赖，纯 Lua 5.4

## 文件信息

- **文件**: toml.lua
- **大小**: 59KB
- **依赖**: Lua >= 5.4
- **许可证**: MIT

## 测试验证

所有功能已通过集成测试：
- ✓ 基本解析
- ✓ 表和嵌套结构
- ✓ 数组
- ✓ 表数组
- ✓ 编码
- ✓ 往转转换
- ✓ 日期时间支持
