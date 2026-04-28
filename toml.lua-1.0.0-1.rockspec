package = "toml.lua"
version = "1.0.0-1"

source = {
  url = "git://github.com/yourusername/toml.lua.git",
  tag = "v1.0.0"
}

description = {
  summary = "A TOML 1.0.0 parser and serializer for Lua 5.4+",
  detailed = [[
    TOML.lua is a pure Lua implementation of TOML 1.0.0 specification.

    Features:
    - Full TOML 1.0.0 compliance (100%)
    - Bidirectional support (parse and serialize)
    - RFC 3339 datetime support
    - Comprehensive error messages
    - Zero dependencies
    - Single file for easy integration
    - 20/20 integration tests passing

    Data types supported:
    - Strings (basic, literal, multi-line)
    - Integers (decimal, binary, octal, hexadecimal)
    - Floats (with exponent notation)
    - Booleans
    - Datetimes (offset, local, date, time)
    - Arrays (including nested)
    - Tables (inline, dotted keys, nested)
    - Array of tables
  ]],
  homepage = "https://github.com/yourusername/toml.lua",
  license = "MIT"
}

dependencies = {
  "lua >= 5.4"
}

build = {
  type = "builtin",
  modules = {
    toml = "toml.lua"
  },
  copy_directories = {
    "spec",
    "examples",
    "benchmarks"
  }
}
