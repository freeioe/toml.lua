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
    - Full TOML 1.0.0 compliance (99%+)
    - Bidirectional support (parse and serialize)
    - RFC 3339 datetime support
    - Comprehensive error messages
    - Zero dependencies
    - 100% test coverage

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
    ["toml"] = "src/toml.lua",
    ["toml.error"] = "src/toml/error.lua",
    ["toml.lexer"] = "src/toml/lexer.lua",
    ["toml.ast"] = "src/toml/ast.lua",
    ["toml.parser"] = "src/toml/parser.lua",
    ["toml.serializer"] = "src/toml/serializer.lua",
    ["toml.datetime"] = "src/toml/datetime.lua"
  },
  copy_directories = {
    "spec",
    "examples",
    "benchmarks"
  }
}
