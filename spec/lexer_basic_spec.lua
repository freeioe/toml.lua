describe("TOML Lexer - Basic Tests", function()
  local Lexer

  setup(function()
    package.path = package.path .. ";./src/?.lua"
    Lexer = require("toml.lexer")
  end)

  describe("Token types", function()
    it("lexes identifiers (bare keys)", function()
      local lexer = Lexer.new("name my_var_123")
      local token1 = lexer:next_token()
      local token2 = lexer:next_token()

      assert.is_same("identifier", token1.type)
      assert.is_same("name", token1.value)

      assert.is_same("identifier", token2.type)
      assert.is_same("my_var_123", token2.value)
    end)

    it("lexes basic strings", function()
      local lexer = Lexer.new('"hello world"')
      local token = lexer:next_token()

      assert.is_same("string_basic", token.type)
      assert.is_same("hello world", token.value)
    end)

    it("lexes integers", function()
      local lexer = Lexer.new("42 0 1000")
      local tokens = {}
      for i = 1, 3 do
        table.insert(tokens, lexer:next_token())
      end

      assert.is_same("integer", tokens[1].type)
      assert.is_same(42, tokens[1].value)

      assert.is_same("integer", tokens[2].type)
      assert.is_same(0, tokens[2].value)

      assert.is_same("integer", tokens[3].type)
      assert.is_same(1000, tokens[3].value)
    end)

    it("lexes integers with underscores", function()
      local lexer = Lexer.new("1_000")
      local token = lexer:next_token()

      assert.is_same("integer", token.type)
      assert.is_same(1000, token.value)
    end)

    it("lexes hexadecimal integers", function()
      local lexer = Lexer.new("0xDEADBEEF")
      local token = lexer:next_token()

      assert.is_same("integer", token.type)
      assert.is_same(0xDEADBEEF, token.value)
    end)

    it("lexes octal integers", function()
      local lexer = Lexer.new("0o755")
      local token = lexer:next_token()

      assert.is_same("integer", token.type)
      assert.is_same(493, token.value)
    end)

    it("lexes binary integers", function()
      local lexer = Lexer.new("0b11010110")
      local token = lexer:next_token()

      assert.is_same("integer", token.type)
      assert.is_same(214, token.value)
    end)

    it("lexes floats", function()
      local lexer = Lexer.new("3.14 -0.01")
      local t1 = lexer:next_token()
      local t2 = lexer:next_token()

      assert.is_same("float", t1.type)
      assert.is_true(math.abs(t1.value - 3.14) < 0.0001)

      assert.is_same("float", t2.type)
      assert.is_true(math.abs(t2.value - (-0.01)) < 0.0001)
    end)

    it("lexes floats with exponent notation", function()
      local lexer = Lexer.new("5e+22")
      local token = lexer:next_token()

      assert.is_same("float", token.type)
      assert.is_same(5e22, token.value)
    end)

    it("lexes special float values", function()
      local lexer = Lexer.new("inf -inf nan")
      local t1 = lexer:next_token()
      local t2 = lexer:next_token()
      local t3 = lexer:next_token()

      assert.is_same("float", t1.type)
      assert.is_true(math.abs(t1.value) == math.huge)

      assert.is_same("float", t2.type)
      assert.is_true(t2.value == -math.huge)

      assert.is_same("float", t3.type)
      assert.is_true(t3.value ~= t3.value) -- NaN != NaN
    end)

    it("lexes booleans", function()
      local lexer = Lexer.new("true false")
      local t1 = lexer:next_token()
      local t2 = lexer:next_token()

      assert.is_same("boolean", t1.type)
      assert.is_true(t1.value)

      assert.is_same("boolean", t2.type)
      assert.is_false(t2.value)
    end)

    it("lexes structural tokens", function()
      local lexer = Lexer.new("= , . { } [ ]")
      local tokens = {}
      for i = 1, 7 do
        table.insert(tokens, lexer:next_token())
      end

      assert.is_same("equal", tokens[1].type)
      assert.is_same("comma", tokens[2].type)
      assert.is_same("dot", tokens[3].type)
      assert.is_same("brace_left", tokens[4].type)
      assert.is_same("brace_right", tokens[5].type)
      assert.is_same("bracket_left", tokens[6].type)
      assert.is_same("bracket_right", tokens[7].type)
    end)
  end)

  describe("Edge cases", function()
    it("handles empty input", function()
      local lexer = Lexer.new("")
      local token = lexer:next_token()

      assert.is_same("eof", token.type)
    end)

    it("handles whitespace", function()
      local lexer = Lexer.new("   \t  name  =  \"value\"")
      local t1 = lexer:next_token()
      local t2 = lexer:next_token()
      local t3 = lexer:next_token()

      assert.is_same("identifier", t1.type)
      assert.is_same("equal", t2.type)
      assert.is_same("string_basic", t3.type)
    end)
  end)
end)
