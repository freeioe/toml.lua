# TOML.lua User Guide

Complete guide for using the TOML.lua library in your projects.

---

## Table of Contents

1. [Installation](#installation)
2. [Quick Start](#quick-start)
3. [Common Patterns](#common-patterns)
4. [Configuration Files](#configuration-files)
5. [Best Practices](#best-practices)
6. [Troubleshooting](#troubleshooting)
7. [Examples](#examples)

---

## Installation

### Option 1: Copy Files

```bash
# Copy to your project
cp src/toml.lua /path/to/your/project/src/
cp -r src/toml /path/to/your/project/src/
```

### Option 2: LuaRocks (Coming Soon)

```bash
luarocks install toml-lua
```

### Require in Your Code

```lua
local toml = require("toml")
```

---

## Quick Start

### Basic Parsing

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

### Basic Encoding

```lua
local data = {
  title = "My App",
  version = "1.0.0",
  debug = true
}

local toml_string = toml.encode(data)
print(toml_string)
-- Output:
-- title = "My App"
-- version = "1.0.0"
-- debug = true
```

---

## Common Patterns

### Pattern 1: Configuration File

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

**Lua code:**
```lua
local toml = require("toml")

-- Load configuration
local config = toml.parse_file("config.toml")

-- Access configuration
print("Starting " .. config.app.name .. " v" .. config.app.version)

if config.app.debug then
  print("Debug mode enabled")
end

-- Connect to database
connect_db(config.database.host, config.database.port)

-- Configure logging
setup_logging(config.logging.level, config.logging.file)
```

### Pattern 2: Environment-Specific Configs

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

**Lua code:**
```lua
local toml = require("toml")

local env = arg[1] or "dev"
local config_file = string.format("config.%s.toml", env)
local config = toml.parse_file(config_file)

print(string.format("Loading %s configuration", env))
apply_config(config)
```

### Pattern 3: Default Config with User Overrides

```lua
local toml = require("toml")

-- Load default configuration
local defaults = toml.parse_file("config.default.toml")

-- Load user overrides
local user_config_path = os.getenv("HOME") .. "/.config/myapp/config.toml"
local user_config = {}
local file = io.open(user_config_path, "r")
if file then
  file:close()
  user_config = toml.parse_file(user_config_path)
end

-- Merge configurations
local config = {}
for k, v in pairs(defaults) do
  config[k] = v
end
for k, v in pairs(user_config) do
  config[k] = v  -- User config overrides defaults
end

-- Use merged config
apply_settings(config)
```

### Pattern 4: Saving User Settings

```lua
local toml = require("toml")

-- Load current settings
local settings_path = os.getenv("HOME") .. "/.myapp/settings.toml"
local settings = {theme = "dark", font_size = 14}

-- Try to load existing
local file = io.open(settings_path, "r")
if file then
  file:close()
  local loaded, err = toml.parse_file(settings_path)
  if loaded then
    settings = loaded
  end
end

-- Update settings
settings.theme = "light"
settings.font_size = 16

-- Save back
local ok, err = toml.encode_file(settings, settings_path)
if not ok then
  print("Failed to save settings:", err)
end
```

### Pattern 5: Data Files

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

**Lua code:**
```lua
local toml = require("toml")

local data = toml.parse_file("data.toml")

-- Find user by name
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

## Configuration Files

### Application Config Structure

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

### Loading and Validating

```lua
local toml = require("toml")

-- Load configuration
local function load_config(path)
  local config, err = toml.parse_file(path)
  if not config then
    error("Failed to load config: " .. err)
  end

  -- Validate required fields
  assert(config.app, "Missing [app] section")
  assert(config.app.name, "Missing app.name")
  assert(config.server, "Missing [server] section")
  assert(config.server.port, "Missing server.port")

  -- Set defaults
  config.server.workers = config.server.workers or 1
  config.debug = config.debug or false

  return config
end

-- Use configuration
local config = load_config("config.toml")
print(string.format("Starting %s on port %d",
  config.app.name,
  config.server.port))
```

---

## Best Practices

### 1. Use Version Control for Default Configs

```
project/
├── config.default.toml  # Version controlled
└── config.local.toml    # Local overrides (gitignored)
```

### 2. Validate Configuration Early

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

### 3. Provide Clear Error Messages

```lua
local function load_config(path)
  local config, err = toml.parse_file(path)
  if not config then
    error(string.format("Failed to load %s: %s", path, err))
  end
  return config
end
```

### 4. Document Your Config Files

```toml
# Application Configuration
# Copy this file to config.local.toml and customize

[app]
name = "MyApp"        # Application name
version = "1.0.0"     # Application version

[server]
host = "0.0.0.0"      # Server bind address
port = 8080           # Server port
                      # Valid range: 1024-65535
```

### 5. Use Environment-Specific Files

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

## Troubleshooting

### Problem: Parse Error

```lua
local data, err = toml.parse('name =')
-- Error: Parse error: Parse error at line 1, column 6: Expected value
```

**Solution:** Check TOML syntax validity.

### Problem: File Not Found

```lua
local data, err = toml.parse_file("config.toml")
-- Error: Cannot open file: config.toml: No such file or directory
```

**Solution:** Verify file path and existence.

### Problem: Type Mismatch

```lua
local data = toml.parse('count = "42"')
-- data.count is a string "42", not number 42
```

**Solution:** Use correct TOML syntax (without quotes for numbers).

### Problem: Nested Table Access

```lua
local data = toml.parse('[db]\nhost = "localhost"')
print(data.db.host)  -- Works!

local data2 = toml.parse('db.host = "localhost"')
print(data2.db.host)  -- Works!
```

**Solution:** Both syntaxes create nested tables.

### Problem: Array Type Loss

TOML doesn't distinguish between:
- Empty arrays
- Arrays of different types (but this is supported)

```lua
local data = toml.parse('items = []')
-- data.items is {}, but we don't know it was an array

local data2 = toml.parse('items = [1, "two", true]')
-- data2.items has mixed types
```

---

## Examples

### Example 1: Web Server Config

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

### Example 2: Multi-Environment Config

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

### Example 3: User Preferences

```lua
local toml = require("toml")

-- Save preferences
local function save_prefs(prefs, path)
  local ok, err = toml.encode_file(prefs, path)
  if not ok then
    return nil, err
  end
  return true
end

-- Load preferences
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

  -- Merge with defaults
  for k, v in pairs(default) do
    if prefs[k] == nil then
      prefs[k] = v
    end
  end

  return prefs
end

-- Usage
local prefs = load_prefs(os.getenv("HOME") .. "/.myapp/prefs.toml")
prefs.font_size = 16  -- User changed font size
save_prefs(prefs, os.getenv("HOME") .. "/.myapp/prefs.toml")
```

### Example 4: Data Export

```lua
local toml = require("toml")

-- Export data to TOML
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

-- Example data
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

## More Examples

See the `examples/` directory for more complete examples:
- `examples/basic.lua` - Basic parsing examples
- `examples/serializer.lua` - Serialization examples

---

**For complete API reference, see [API.md](API.md)**
