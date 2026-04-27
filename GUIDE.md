# TOML.lua 用户指南

在您的项目中使用 TOML.lua 库的完整指南。

---

## 目录

1. [安装](#安装)
2. [快速开始](#快速开始)
3. [常见模式](#常见模式)
4. [配置文件](#配置文件)
5. [最佳实践](#最佳实践)
6. [故障排除](#故障排除)
7. [示例](#示例)

---

## 安装

### 选项 1: 复制文件

```bash
# 复制到您的项目
cp src/toml.lua /path/to/your/project/src/
cp -r src/toml /path/to/your/project/src/
```

### 选项 2: LuaRocks（即将推出）

```bash
luarocks install toml-lua
```

### 在代码中引入

```lua
local toml = require("toml")
```

---

## 快速开始

### 基本解析

```lua
local toml = require("toml")

local config = toml.parse([[
title = "My App"
version = "1.0.0"
debug = true
]])

print(config.title)    -- "My App"
print(config.version)  -- "1.0.0"
print(config.debug)    -- true
```

### 基本编码

```lua
local data = {
  title = "My App",
  version = "1.0.0",
  debug = true
}

local toml_string = toml.encode(data)
print(toml_string)
-- 输出：
-- title = "My App"
-- version = "1.0.0"
-- debug = true
```

---

## 常见模式

### 模式 1: 配置文件

**config.toml:**
```toml
[app]
name = "MyApp"
version = "1.0.0"
debug = true

[database]
host = "localhost"
port = 5432
name = "mydb"
pool_size = 10

[logging]
level = "info"
file = "/var/log/app.log"
```

**Lua 代码:**
```lua
local toml = require("toml")

-- 加载配置
local config = toml.parse_file("config.toml")

-- 访问配置
print("Starting " .. config.app.name .. " v" .. config.app.version)

if config.app.debug then
  print("Debug mode enabled")
end

-- 连接数据库
connect_db(config.database.host, config.database.port)

-- 配置日志
setup_logging(config.logging.level, config.logging.file)
```

### 模式 2: 环境特定配置

**config.dev.toml:**
```toml
[app]
debug = true
log_level = "debug"

[database]
host = "localhost"
port = 5432
```

**config.prod.toml:**
```toml
[app]
debug = false
log_level = "warn"

[database]
host = "prod-db.example.com"
port = 5432
```

**Lua 代码:**
```lua
local toml = require("toml")

local env = arg[1] or "dev"
local config_file = string.format("config.%s.toml", env)
local config = toml.parse_file(config_file)

print(string.format("Loading %s configuration", env))
apply_config(config)
```

### 模式 3: 默认配置与用户覆盖

```lua
local toml = require("toml")

-- 加载默认配置
local defaults = toml.parse_file("config.default.toml")

-- 加载用户覆盖
local user_config_path = os.getenv("HOME") .. "/.config/myapp/config.toml"
local user_config = {}
local file = io.open(user_config_path, "r")
if file then
  file:close()
  user_config = toml.parse_file(user_config_path)
end

-- 合并配置
local config = {}
for k, v in pairs(defaults) do
  config[k] = v
end
for k, v in pairs(user_config) do
  config[k] = v  -- 用户配置覆盖默认值
end

-- 使用合并后的配置
apply_settings(config)
```

### 模式 4: 保存用户设置

```lua
local toml = require("toml")

-- 加载当前设置
local settings_path = os.getenv("HOME") .. "/.myapp/settings.toml"
local settings = {theme = "dark", font_size = 14}

-- 尝试加载现有设置
local file = io.open(settings_path, "r")
if file then
  file:close()
  local loaded, err = toml.parse_file(settings_path)
  if loaded then
    settings = loaded
  end
end

-- 更新设置
settings.theme = "light"
settings.font_size = 16

-- 保存回来
local ok, err = toml.encode_file(settings, settings_path)
if not ok then
  print("Failed to save settings:", err)
end
```

### 模式 5: 数据文件

**data.toml:**
```toml
[users]
  [users.admin]
  name = "Alice"
  role = "administrator"
  permissions = ["read", "write", "delete"]

  [users.user1]
  name = "Bob"
  role = "user"
  permissions = ["read"]
```

**Lua 代码:**
```lua
local toml = require("toml")

local data = toml.parse_file("data.toml")

-- 按名称查找用户
for username, user in pairs(data.users) do
  if user.name == "Alice" then
    print("Found Alice:", user.role)
    for _, perm in ipairs(user.permissions) do
      print("  -", perm)
    end
  end
end
```

---

## 配置文件

### 应用配置结构

```toml
# config.toml

[app]
name = "MyApp"
version = "1.0.0"
debug = false

[server]
host = "0.0.0.0"
port = 8080
workers = 4

[server.ssl]
enabled = true
cert = "/path/to/cert.pem"
key = "/path/to/key.pem"

[database]
host = "localhost"
port = 5432
name = "mydb"
user = "admin"
password = "secret"
max_connections = 100
timeout = 30

[cache]
enabled = true
driver = "redis"
host = "localhost"
port = 6379
ttl = 3600

[logging]
level = "info"
format = "json"
outputs = ["console", "file"]

[logging.file]
path = "/var/log/myapp.log"
max_size = "100MB"
max_backups = 10
```

### 加载和验证

```lua
local toml = require("toml")

-- 加载配置
local function load_config(path)
  local config, err = toml.parse_file(path)
  if not config then
    error("Failed to load config: " .. err)
  end

  -- 验证必需字段
  assert(config.app, "Missing [app] section")
  assert(config.app.name, "Missing app.name")
  assert(config.server, "Missing [server] section")
  assert(config.server.port, "Missing server.port")

  -- 设置默认值
  config.server.workers = config.server.workers or 1
  config.debug = config.debug or false

  return config
end

-- 使用配置
local config = load_config("config.toml")
print(string.format("Starting %s on port %d",
  config.app.name,
  config.server.port))
```

---

## 最佳实践

### 1. 对默认配置使用版本控制

```
project/
├── config.default.toml  # 版本控制
└── config.local.toml    # 本地覆盖（gitignored）
```

### 2. 尽早验证配置

```lua
local function validate_config(config)
  local required = {
    {"app", "name"},
    {"server", "port"},
    {"database", "host"}
  }

  for _, path in ipairs(required) do
    local current = config
    for _, key in ipairs(path) do
      if not current[key] then
        return false, "Missing: " .. table.concat(path, ".")
      end
      current = current[key]
    end
  end

  return true
end
```

### 3. 提供清晰的错误信息

```lua
local function load_config(path)
  local config, err = toml.parse_file(path)
  if not config then
    error(string.format("Failed to load %s: %s", path, err))
  end
  return config
end
```

### 4. 记录配置文件

```toml
# 应用程序配置
# 将此文件复制到 config.local.toml 并自定义

[app]
name = "MyApp"        # 应用程序名称
version = "1.0.0"     # 应用程序版本

[server]
host = "0.0.0.0"      # 服务器绑定地址
port = 8080           # 服务器端口
                      # 有效范围：1024-65535
```

### 5. 使用环境特定文件

```
├── config.default.toml
├── config.development.toml
├── config.staging.toml
└── config.production.toml
```

```lua
local env = os.getenv("APP_ENV") or "development"
local config = toml.parse_file("config." .. env .. ".toml")
```

---

## 故障排除

### 问题: 解析错误

```lua
local data, err = toml.parse('name =')
-- 错误：Parse error: Parse error at line 1, column 6: Expected value
```

**解决方案：** 检查 TOML 语法有效性。

### 问题: 文件未找到

```lua
local data, err = toml.parse_file("config.toml")
-- 错误：Cannot open file: config.toml: No such file or directory
```

**解决方案：** 验证文件路径和存在性。

### 问题: 类型不匹配

```lua
local data = toml.parse('count = "42"')
-- data.count 是字符串 "42"，而不是数字 42
```

**解决方案：** 使用正确的 TOML 语法（数字不加引号）。

### 问题: 嵌套表访问

```lua
local data = toml.parse('[db]\nhost = "localhost"')
print(data.db.host)  -- 有效！

local data2 = toml.parse('db.host = "localhost"')
print(data2.db.host)  -- 有效！
```

**解决方案：** 两种语法都创建嵌套表。

### 问题: 数组类型丢失

TOML 不区分：
- 空数组
- 不同类型的数组（但这受支持）

```lua
local data = toml.parse('items = []')
-- data.items 是 {}，但我们不知道它是数组

local data2 = toml.parse('items = [1, "two", true]')
-- data2.items 有混合类型
```

---

## 示例

### 示例 1: Web 服务器配置

```lua
local toml = require("toml")

local config = [[
[server]
host = "0.0.0.0"
port = 8080

[routes]
  [routes.home]
  path = "/"
  handler = "home_handler"

  [routes.api]
  path = "/api"
  handler = "api_handler"
]]

local data = toml.parse(config)

for name, route in pairs(data.routes) do
  print(string.format("%s: %s -> %s",
    name, route.path, route.handler))
end
```

### 示例 2: 多环境配置

```lua
local toml = require("toml")

local environments = {"dev", "staging", "prod"}

for _, env in ipairs(environments) do
  local config_file = string.format("config.%s.toml", env)
  local config = toml.parse_file(config_file)

  print(string.format("%s: %s on port %d",
    env,
    config.app.name,
    config.server.port))
end
```

### 示例 3: 用户偏好设置

```lua
local toml = require("toml")

-- 保存偏好设置
local function save_prefs(prefs, path)
  local ok, err = toml.encode_file(prefs, path)
  if not ok then
    return nil, err
  end
  return true
end

-- 加载偏好设置
local function load_prefs(path)
  local default = {
    theme = "light",
    font_size = 14,
    show_line_numbers = true
  }

  local file = io.open(path, "r")
  if not file then
    return default
  end
  file:close()

  local prefs, err = toml.parse_file(path)
  if not prefs then
    return default
  end

  -- 与默认值合并
  for k, v in pairs(default) do
    if prefs[k] == nil then
      prefs[k] = v
    end
  end

  return prefs
end

-- 使用
local prefs = load_prefs(os.getenv("HOME") .. "/.myapp/prefs.toml")
prefs.font_size = 16  -- 用户更改了字体大小
save_prefs(prefs, os.getenv("HOME") .. "/.myapp/prefs.toml")
```

### 示例 4: 数据导出

```lua
local toml = require("toml")

-- 导出数据到 TOML
local function export_data(data, path)
  local ok, err = toml.encode_file(data, path, {
    sort_keys = true,
    indent = 2
  })

  if not ok then
    return false, err
  end

  print(string.format("Exported to %s", path))
  return true
end

-- 示例数据
local report = {
  timestamp = os.time(),
  summary = {
    total_users = 1000,
    active_users = 750,
    new_signups = 50
  },
  metrics = {
    page_views = 50000,
    unique_visitors = 10000,
    bounce_rate = 0.45
  }
}

export_data(report, "report.toml")
```

---

## 更多示例

有关更多完整示例，请参见 `examples/` 目录：
- `examples/basic.lua` - 基本解析示例
- `examples/serializer.lua` - 序列化示例

---

**完整 API 参考请参见 [API.md](API.md)**
