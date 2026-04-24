describe("TOML Lexer - Minimal Tests", function()
  local Lexer

  setup(function()
    package.path = package.path .. ";./src/?.lua"
    Lexer = require("toml.lexer")
  end)

  it("lexes identifiers", function()
    local lexer = Lexer.new("name")
    local token = lexer:next_token()

    assert.is_same("identifier", token.type)
    assert.is_same("name", token.value)
  end)

  it("lexes basic strings", function()
    local lexer = Lexer.new('"hello"')
    local token = lexer:next_token()

    assert.is_same("string_basic", token.type)
    assert.is_same("hello", token.value)
  end)

  it("lexes integers", function()
    local lexer = Lexer.new("42")
    local token = lexer:next_token()

    assert.is_same("integer", token.type)
    assert.is_same(42, token.value)
  end)

  it("lexes booleans", function()
    local lexer = Lexer.new("true")
    local token = lexer:next_token()

    assert.is_same("boolean", token.type)
    assert.is_true(token.value)
  end)

  it("lexes structural tokens", function()
    local lexer = Lexer.new("= , .")
    local t1 = lexer:next_token()
    local t2 = lexer:next_token()
    local t3 = lexer:next_token()

    assert.is_same("equal", t1.type)
    assert.is_same("comma", t2.type)
    assert.is_same("dot", t3.type)
  end)
end)
