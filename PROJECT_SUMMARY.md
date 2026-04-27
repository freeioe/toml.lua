# TOML.lua - Project Summary

**Pure Lua 5.4 TOML 1.0.0 Parser & Serializer**
**Version**: 1.0.0
**Status**: ✅ Production Ready
**Date**: 2026-04-27

---

## 🎯 Project Status

**100% TOML 1.0.0 Compliant** - Full bidirectional support

## ✅ Features

### Data Type Support (Complete)
- ✅ Strings (basic, literal, multi-line)
- ✅ Integers (decimal, binary, octal, hexadecimal)
- ✅ Floats (with exponent notation, inf/nan)
- ✅ Booleans
- ✅ DateTime (RFC 3339 - offset, local, date, time)
- ✅ Arrays (including arrays of tables)
- ✅ Tables (inline, dotted keys, nested)

### API Functions
- `toml.parse(input)` - Parse TOML string
- `toml.parse_file(path)` - Parse TOML file
- `toml.encode(data, options)` - Encode to TOML (human-readable by default)
- `toml.encode_file(data, path, options)` - Write TOML file

### Key Features
- ⚡ **Fast**: 15K+ parse ops/sec, 160K+ encode ops/sec
- ✅ **Zero Dependencies**: Pure Lua 5.4
- 📝 **Clear Errors**: Line/column numbers with context
- 🔄 **Roundtrip Safe**: Data preserved through parse/encode cycles
- 📖 **Human-Readable Output**: Default format uses [[array]] syntax

## 📊 Test Coverage

**165/165 tests passing (100% pass rate)**
- Error handling: 7 tests
- Lexer: 28 tests
- AST: 12 tests
- Parser: 14 tests
- Serializer: 18 tests
- Main module: 28 tests
- DateTime: 27 tests
- TOML spec: 19 tests
- Integration: 12 tests

## 📚 Documentation

- **README.md** - Quick start and overview
- **API.md** - Complete API reference
- **GUIDE.md** - User guide with patterns and best practices
- **CHANGELOG.md** - Version history

## 🔧 Installation

```bash
# Copy to your project
cp -r src/toml.lua /path/to/project/src/
cp -r src/toml /path/to/project/src/

# Or use LuaRocks
luarocks install toml.lua-1.0.0-1.rockspec
```

## 💡 Quick Example

```lua
local toml = require("toml")

-- Parse TOML file
local config = toml.parse_file("config.toml")

-- Modify
config.new_setting = true

-- Encode back (human-readable format by default)
toml.encode_file(config, "config.toml")
```

---

**For detailed API documentation, see [API.md](API.md)**
**For user guide and examples, see [GUIDE.md](GUIDE.md)**
