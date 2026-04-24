# TOML.lua - Pure Lua 5.4 TOML 1.0.0 Parser

A pure Lua 5.4 implementation of TOML 1.0.0 specification parser.

## Features

- ✅ **Full TOML 1.0.0 Support** - All data types except datetime
- ✅ **Zero Dependencies** - Pure Lua, no C extensions
- ✅ **Lua 5.4 Native** - Optimized for Lua 5.4
- ✅ **Comprehensive Testing** - 64 passing tests
- ✅ **Clear Error Messages** - Line/column numbers with context
- ✅ **Simple API** - Easy to use `parse()` and `parse_file()`

## Installation

```bash
# Copy to your project
cp -r src/toml.lua /path/to/your/project/src/
cp -r src/toml /path/to/your/project/src/

# Or use LuaRocks (coming soon)
luarocks install toml-lua
```

## Quick Start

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

-- Error handling
local data, err = toml.parse("invalid =")
if not data then
  print("Parse error:", err)
  --> Parse error: Parse error at line 1, column 8: Expected value
end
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
- **Total Tests**: 64 passing
- **Files**: 6 test files
- **Coverage**: Error handling, lexer, parser, AST, main API

## Project Status

**Version**: 0.1.0-alpha

**Progress**: 45% complete

### Completed ✅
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

- [ ] Phase 3: Complete datetime support
- [ ] Phase 4: TOML serializer
- [ ] Phase 5: Optimization & polish
- [ ] Phase 6: v1.0.0 release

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

# Run examples
lua5.4 examples/basic.lua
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
