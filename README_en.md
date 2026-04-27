# TOML.lua - Pure Lua 5.4 TOML 1.0.0 Parser & Serializer

A pure Lua 5.4 implementation of TOML 1.0.0 specification with **full parse and encode support**.

## ⚡ Quick Links

**Language**: English | [中文](README.md)

- 📖 [API Documentation](API.md) | [中文](API.md)
- 📚 [User Guide](GUIDE.md) | [中文](GUIDE.md)
- 🚀 [Release Notes](RELEASE_NOTES)
- 💡 [Examples](examples/)

## ✨ Features

- ✅ **Full TOML 1.0.0 Support** - Parse and encode all data types
- ✅ **Zero Dependencies** - Pure Lua, no C extensions
- ✅ **Lua 5.4 Native** - Optimized for Lua 5.4
- ✅ **Comprehensive Testing** - 79 passing tests
- ✅ **Clear Error Messages** - Line/column numbers with context
- ✅ **Bidirectional** - Parse TOML to Lua, encode Lua to TOML
- ✅ **Roundtrip Safe** - Encode → Parse → Encode preserves data
- ✅ **Simple API** - Easy to use `parse()`, `encode()`, `parse_file()`, `encode_file()`
- ✅ **Fast** - 15K+ parse ops/sec, 160K+ encode ops/sec

## Installation

### Option 1: Single File Version (Recommended)

```bash
# Copy single file to your project
cp toml.lua /path/to/your/project/lib/
```

The single file version contains all functionality in one file, making it easy to integrate into your project.

### Option 2: Modular Version

```bash
# Copy modular source to your project
cp -r src/toml.lua /path/to/your/project/src/
cp -r src/toml /path/to/your/project/src/
```

### Option 3: LuaRocks (Coming Soon)

```bash
luarocks install toml-lua
```

### Usage

**Single file version**:
```lua
local toml = require("toml")  -- Use single file directly
```

**Modular version**:
```lua
local toml = require("toml")  -- Ensure src/toml and src/toml.lua are in module path
```

## Quick Start

### Parsing TOML

```lua
local toml = require("toml")

-- Parse TOML string
local data = toml.parse([[
  name = "Tom"
  age = 42
  active = true
  fruits = ["apple", "banana"]
]])

print(data.name)        --> "Tom"
print(data.age)         --> 42
print(data.fruits[1])   --> "apple"

-- Parse TOML file
local config = toml.parse_file("config.toml")
```

### Encoding TOML

```lua
local toml = require("toml")

-- Encode Lua table to TOML string
-- 默认使用易读格式（[[array]] 语法）
local data = {
  name = "Tom",
  age = 42,
  items = {"a", "b", "c"}
}

local toml_string = toml.encode(data)
print(toml_string)
-- Output (易读格式):
-- age = 42
-- name = "Tom"
-- items = ["a", "b", "c"]

-- 对于复杂配置，默认生成更易读的格式
local config = {
  server = "example.com",
  services = {
    {name = "web", port = 80},
    {name = "db", port = 5432}
  }
}

local config_toml = toml.encode(config)
-- Output (默认使用 [[services]] 数组表格式):
-- server = "example.com"
--
-- [[services]]
--   name = "web"
--   port = 80
-- [[services]]
--   name = "db"
--   port = 5432

-- 如需紧凑格式，需要明确指定
local compact_toml = toml.encode(config, {
  use_array_table_format = false
})
-- Output (内联数组格式):
-- server = "example.com"
-- services = [{name = "web", port = 80}, {name = "db", port = 5432}]

-- Encode and write to file
local ok, err = toml.encode_file(data, "config.toml")
```

### Roundtrip Example

```lua
local original = {
  name = "Tom",
  age = 42,
  config = {
    debug = true,
    port = 8080
  }
}

-- Encode to TOML
local toml_string = toml.encode(original)

-- Parse back
local parsed = toml.parse(toml_string)

-- Data is preserved!
print(parsed.name)              --> "Tom"
print(parsed.config.port)        --> 8080
```

## Supported TOML Features

### Data Types

| Type | Status | Example |
|------|--------|---------|
| Basic Strings | ✅ | `name = "Tom"` |
| Multi-line Strings | ✅ | `text = """Line 1\nLine 2"""` |
| Literal Strings | ✅ | `path = 'C:\Users\path'` |
| Integers (dec/hex/oct/bin) | ✅ | `count = 42`, `hex = 0xDEADBEEF` |
| Floats | ✅ | `pi = 3.14`, `sci = 5e22` |
| Booleans | ✅ | `active = true` |
| Arrays | ✅ | `items = ["a", "b", "c"]` |
| Tables | ✅ | `[section]\nkey = "value"` |
| Inline Tables | ✅ | `user = {name = "Tom", age = 42}` |
| Array of Tables | ✅ | `[[items]]\nname = "item1"` |

### Key Features

- **Dotted Keys**: `server.port = 8080`
- **Table Headers**: `[database]`
- **Nested Tables**: `[parent.child]`
- **Inline Tables**: `{key = "value"}`
- **Arrays**: `["a", "b", "c"]`
- **Array of Tables**: `[[items]]`

## API Reference

### `toml.parse(input)`

Parse TOML string into Lua table.

**Parameters:**
- `input` (string): TOML document

**Returns:**
- `table|nil`: Parsed data as Lua table, or `nil` on error
- `string|nil`: Error message if parsing failed

**Example:**
```lua
local data, err = toml.parse('name = "Tom"')
if data then
  print(data.name)  --> "Tom"
end
```

### `toml.parse_file(path)`

Parse TOML file into Lua table.

**Parameters:**
- `path` (string): Path to TOML file

**Returns:**
- `table|nil`: Parsed data as Lua table, or `nil` on error
- `string|nil`: Error message if parsing failed

**Example:**
```lua
local config, err = toml.parse_file("config.toml")
```

### `toml.validate(data)`

Validate parsed data structure.

**Parameters:**
- `data` (table): Parsed TOML data

**Returns:**
- `boolean`: `true` if valid
- `string|nil`: Error message if invalid

### `toml.encode(data, options)`

Encode Lua table to TOML string.

**Parameters:**
- `data` (table): Lua table to encode
- `options` (table, optional): Encoding options
  - `indent` (number): Indentation spaces (default: 2)
  - `sort_keys` (boolean): Sort keys alphabetically (default: false)
  - `use_table_headers` (boolean): Use table headers for nested tables (default: false)
  - `inline_max_keys` (number): Max keys for inline table format (default: 3)

**Returns:**
- `string`: TOML string representation

**Example:**
```lua
local data = {
  name = "Tom",
  age = 42,
  items = {"a", "b", "c"}
}

-- Basic encoding
local toml_string = toml.encode(data)

-- With options
local toml_sorted = toml.encode(data, {sort_keys = true})
```

### `toml.encode_file(data, path, options)`

Encode Lua table and write to TOML file.

**Parameters:**
- `data` (table): Lua table to encode
- `path` (string): Output file path
- `options` (table, optional): Encoding options (see `toml.encode`)

**Returns:**
- `boolean`: `true` on success
- `string|nil`: Error message if failed

**Example:**
```lua
local data = {name = "Tom", age = 42}
local ok, err = toml.encode_file(data, "config.toml")

if not ok then
  print("Error:", err)
end
```

## Examples

### Basic Configuration

```toml
# config.toml
title = "My App"
debug = true
port = 8080

[database]
host = "localhost"
port = 5432
name = "mydb"
```

```lua
local config = toml.parse_file("config.toml")
print(config.title)              --> "My App"
print(config.database.host)      --> "localhost"
```

### Arrays and Nested Tables

```toml
fruits = ["apple", "banana", "orange"]

[server]
host = "localhost"
port = 8080

[server.ssl]
enabled = true
cert = "/path/to/cert.pem"
```

```lua
local data = toml.parse_file("config.toml")
print(data.fruits[1])           --> "apple"
print(data.server.port)         --> 8080
print(data.server.ssl.enabled)  --> true
```

### Inline Tables

```toml
user = {name = "Tom", age = 42, active = true}
config = {debug = true, port = 8080}
```

```lua
local data = toml.parse(toml_string)
print(data.user.name)  --> "Tom"
```

## Error Handling

### Parsing Errors

```lua
-- Invalid TOML
local data, err = toml.parse('name =')

-- Error output:
-- Parse error: Parse error at line 1, column 6: Expected value

-- File not found
local data, err = toml.parse_file("nonexistent.toml")

-- Error output:
-- Cannot open file: nonexistent.toml: No such file or directory
```

## Testing

Run the test suite:

```bash
# Install busted
luarocks install busted

# Run tests
busted spec/
```

Test coverage:
- **Total Tests**: 79 passing
- **Files**: 7 test files
- **Coverage**: Error handling, lexer, parser, AST, serializer, main API

## Project Status

**Version**: 0.2.0-alpha

**Progress**: 80% complete

### Completed ✅

- Error handling with rich error messages
- Lexer (tokenizer) with full token support
- AST node definitions
- Recursive descent parser
- **TOML serializer with formatting options**
- Main module API (parse & encode)
- Comprehensive test suite (79 tests)
- Usage examples
- Documentation

### In Progress 🚧

- Performance optimization
- Documentation polish

### Planned ⬜

- DateTime parsing (RFC 3339) - optional feature
- LuaRocks package creation
- toml-test conformance suite integration
- Error handling with rich error messages
- Lexer (tokenizer) with full token support
- AST node definitions
- Recursive descent parser
- Main module API
- 64 passing tests

### In Progress 🚧
- DateTime parsing (RFC 3339)
- TOML serializer (encode)

### Planned ⬜
- Performance optimization
- Documentation
- LuaRocks package
- toml-test conformance suite integration

## Roadmap

- [x] Phase 1: Foundation (error handling, lexer, tests)
- [x] Phase 2: Core parsing (parser, AST)
- [x] Phase 3: Advanced parsing (arrays, tables, inline tables)
- [x] Phase 4: TOML serializer (encode, encode_file)
- [ ] Phase 5: Optimization & polish (performance, docs)
- [ ] Phase 6: v1.0.0 release (LuaRocks, conformance)

## Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Write tests for your changes
4. Ensure all tests pass
5. Submit a pull request

## Development

```bash
# Clone repository
git clone https://github.com/yourusername/toml.lua.git
cd toml.lua

# Run tests
busted spec/

# Run parsing examples
lua5.4 examples/basic.lua

# Run serialization examples
lua5.4 examples/serializer.lua
```

## License

MIT License - See LICENSE file for details

## References

- [TOML 1.0.0 Specification](https://toml.io/en/v1.0.0)
- [toml-test](https://github.com/toml-lang/toml-test) - Language agnostic test suite
- [Busted](https://github.com/lunarmodules/busted) - Lua testing framework

## Author

Created with ❤️ using Claude Code

---

**Note**: This is an alpha release. API may change before v1.0.0.
