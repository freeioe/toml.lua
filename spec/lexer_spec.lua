describe("TOML Lexer", function()
  local Lexer, error

  setup(function()
    package.path = package.path .. ";./src/?.lua"
    Lexer = require("toml.lexer")
    error = require("toml.error")
  end)

  describe("Token types", function()
    it("lexes identifiers (bare keys)", function()
      local lexer = Lexer.new("name my_var_123")
      local token1 = lexer:next_token()
      local token2 = lexer:next_token()

      assert.is_same("identifier", token1.type)
      assert.is_same("name", token1.value)
      assert.is_same(1, token1.line)
      assert.is_same(1, token1.column)

      assert.is_same("identifier", token2.type)
      assert.is_same("my_var_123", token2.value)
    end)

    it("lexes dotted keys", function()
      local lexer = Lexer.new("parent.child.key")
      local tokens = {}

      repeat
        local token = lexer:next_token()
        table.insert(tokens, token)
      until token.type == "eof"

      assert.is_same("identifier", tokens[1].type)
      assert.is_same("parent", tokens[1].value)
      assert.is_same("dot", tokens[2].type)
      assert.is_same("identifier", tokens[3].type)
      assert.is_same("child", tokens[3].value)
      assert.is_same("dot", tokens[4].type)
      assert.is_same("identifier", tokens[5].type)
      assert.is_same("key", tokens[5].value)
    end)

    it("lexes basic strings", function()
      local lexer = Lexer.new('"hello world"')
      local token = lexer:next_token()

      assert.is_same("string_basic", token.type)
      assert.is_same("hello world", token.value)
    end)

    it("lexes strings with escape sequences", function()
      local lexer = Lexer.new('"Hello\\\\World\\tTab\\nNewline"')
      local token = lexer:next_token()

      assert.is_same("string_basic", token.type)
      assert.is_same("Hello\\World\tTab\nNewline", token.value)
    end)

    it("lexes literal strings", function()
      local lexer = Lexer.new("'C:\\Users\\path'")
      local token = lexer:next_token()

      assert.is_same("string_literal", token.type)
      assert.is_same("C:\\Users\\path", token.value)
    end)

    it("lexes integers", function()
      local lexer = Lexer.new("42 0 1000 -5 +10")
      local tokens = {}
      repeat
        local token = lexer:next_token()
        if token.type ~= "eof" then
          table.insert(tokens, token)
        end
      until token.type == "eof"

      assert.is_same("integer", tokens[1].type)
      assert.is_same(42, tokens[1].value)

      assert.is_same("integer", tokens[2].type)
      assert.is_same(0, tokens[2].value)

      assert.is_same("integer", tokens[3].type)
      assert.is_same(1000, tokens[3].value)

      assert.is_same("integer", tokens[4].type)
      assert.is_same(-5, tokens[4].value)

      assert.is_same("integer", tokens[5].type)
      assert.is_same(10, tokens[5].value)
    end)

    it("lexes integers with underscores", function()
      local lexer = Lexer.new("1_000 5_349_221")
      local token1 = lexer:next_token()
      local token2 = lexer:next_token()

      assert.is_same("integer", token1.type)
      assert.is_same(1000, token1.value)

      assert.is_same("integer", token2.type)
      assert.is_same(5349221, token2.value)
    end)

    it("lexes hexadecimal integers", function()
      local lexer = Lexer.new("0xDEADBEEF 0xdead_beef")
      local token1 = lexer:next_token()
      local token2 = lexer:next_token()

      assert.is_same("integer", token1.type)
      assert.is_same(0xDEADBEEF, token1.value)

      assert.is_same("integer", token2.type)
      assert.is_same(0xdeadbeef, token2.value)
    end)

    it("lexes octal integers", function()
      local lexer = Lexer.new("0o755 0o01234567")
      local token1 = lexer:next_token()
      local token2 = lexer:next_token()

      assert.is_same("integer", token1.type)
      assert.is_same(493, token1.value) -- 0o755 = 493 decimal

      assert.is_same("integer", token2.type)
      assert.is_same(342391, token2.value) -- 0o1234567 = 342391 decimal
    end)

    it("lexes binary integers", function()
      local lexer = Lexer.new("0b11010110")
      local token = lexer:next_token()

      assert.is_same("integer", token.type)
      assert.is_same(214, token.value) -- 0b11010110 = 214 decimal
    end)

    it("lexes floats", function()
      local lexer = Lexer.new("3.14 -0.01 +1.0")
      local tokens = {}
      repeat
        local token = lexer:next_token()
        if token.type ~= "eof" then
          table.insert(tokens, token)
        end
      until token.type == "eof"

      assert.is_same("float", tokens[1].type)
      assert.is_same(3.14, tokens[1].value)

      assert.is_same("float", tokens[2].type)
      assert.is_same(-0.01, tokens[2].value)

      assert.is_same("float", tokens[3].type)
      assert.is_same(1.0, tokens[3].value)
    end)

    it("lexes floats with exponent notation", function()
      local lexer = Lexer.new("5e+22 1e06 -2E-2 6.626e-34")
      local tokens = {}
      repeat
        local token = lexer:next_token()
        if token.type ~= "eof" then
          table.insert(tokens, token)
        end
      until token.type == "eof"

      assert.is_same("float", tokens[1].type)
      assert.is_same(5e22, tokens[1].value)

      assert.is_same("float", tokens[2].type)
      assert.is_same(1e6, tokens[2].value)

      assert.is_same("float", tokens[3].type)
      assert.is_same(-2e-2, tokens[3].value)

      assert.is_same("float", tokens[4].type)
      assert.is_same(6.626e-34, tokens[4].value)
    end)

    it("lexes special float values", function()
      local lexer = Lexer.new("inf +inf -inf nan +nan -nan")
      local tokens = {}
      repeat
        local token = lexer:next_token()
        if token.type ~= "eof" then
          table.insert(tokens, token)
        end
      until token.type == "eof"

      assert.is_same("float", tokens[1].type)
      assert.is_true(math.abs(tokens[1].value) == math.huge)

      assert.is_same("float", tokens[2].type)
      assert.is_true(math.abs(tokens[2].value) == math.huge)

      assert.is_same("float", tokens[3].type)
      assert.is_true(tokens[3].value == -math.huge)

      assert.is_same("float", tokens[4].type)
      assert.is_true(tokens[4].value ~= tokens[4].value) -- NaN != NaN

      assert.is_same("float", tokens[5].type)
      assert.is_true(tokens[5].value ~= tokens[5].value) -- NaN != NaN

      assert.is_same("float", tokens[6].type)
      assert.is_true(tokens[6].value ~= tokens[6].value) -- NaN != NaN
    end)

    it("lexes booleans", function()
      local lexer = Lexer.new("true false true")
      local tokens = {}
      repeat
        local token = lexer:next_token()
        if token.type ~= "eof" then
          table.insert(tokens, token)
        end
      until token.type == "eof"

      assert.is_same("boolean", tokens[1].type)
      assert.is_true(tokens[1].value)

      assert.is_same("boolean", tokens[2].type)
      assert.is_false(tokens[2].value)

      assert.is_same("boolean", tokens[3].type)
      assert.is_true(tokens[3].value)
    end)

    it("lexes structural tokens", function()
      local lexer = Lexer.new("= , . { } [ ] [[ ]]")
      local tokens = {}
      repeat
        local token = lexer:next_token()
        if token.type ~= "eof" then
          table.insert(tokens, token)
        end
      until token.type == "eof"

      assert.is_same("equal", tokens[1].type)
      assert.is_same("comma", tokens[2].type)
      assert.is_same("dot", tokens[3].type)
      assert.is_same("brace_left", tokens[4].type)
      assert.is_same("brace_right", tokens[5].type)
      assert.is_same("bracket_left", tokens[6].type)
      assert.is_same("bracket_right", tokens[7].type)
      assert.is_same("bracket_double_left", tokens[8].type)
      assert.is_same("bracket_double_right", tokens[9].type)
    end)

    it("lexes comments", function()
      local lexer = Lexer.new("# This is a comment")
      local token = lexer:next_token()

      assert.is_same("comment", token.type)
      assert.is_same("This is a comment", token.value)
    end)

    it("skips whitespace", function()
      local lexer = Lexer.new("   \t  name  =  \"value\"")
      local token1 = lexer:next_token()
      local token2 = lexer:next_token()
      local token3 = lexer:next_token()

      assert.is_same("identifier", token1.type)
      assert.is_same("name", token1.value)

      assert.is_same("equal", token2.type)

      assert.is_same("string_basic", token3.type)
      assert.is_same("value", token3.value)
    end)

    it("lexes newlines", function()
      local lexer = Lexer.new("name\n =\r\n \"value\"")
      local tokens = {}
      repeat
        local token = lexer:next_token()
        if token.type ~= "eof" then
          table.insert(tokens, token)
        end
      until token.type == "eof"

      -- Should find identifier, newline, equal, newline, string
      local has_newline = false
      for _, token in ipairs(tokens) do
        if token.type == "newline" then
          has_newline = true
          break
        end
      end

      assert.is_true(has_newline)
    end)

    it("handles multi-line basic strings", function()
      local lexer = Lexer.new('"""Roses are red\nViolets are blue"""')
      local token = lexer:next_token()

      assert.is_same("string_ml_basic", token.type)
      assert.is_same("Roses are red\nViolets are blue", token.value)
    end)

    it("handles multi-line literal strings", function()
      local lexer = Lexer.new("'''I [dw]on't need \\d{2} apples'''")
      local token = lexer:next_token()

      assert.is_same("string_ml_literal", token.type)
      assert.is_same("I [dw]on't need \\d{2} apples", token.value)
    end)

    it("tracks line and column numbers", function()
      local lexer = Lexer.new("name = \"Tom\"\nage = 42")
      local token1 = lexer:next_token()
      local token2 = lexer:next_token()
      local token3 = lexer:next_token()
      local token4 = lexer:next_token()  -- newline
      local token5 = lexer:next_token()  -- age

      assert.is_same(1, token1.line)
      assert.is_same(1, token1.column)

      assert.is_same(1, token2.line)
      assert.is_same(6, token2.column)

      assert.is_same(1, token3.line)
      assert.is_same(8, token3.column)

      -- newline at end of line 1
      assert.is_same(1, token4.line)
      assert.is_same(13, token4.column)

      -- age should be on line 2
      assert.is_same(2, token5.line)
      assert.is_same(1, token5.column)
    end)
  end)

  describe("peek_token", function()
    it("peeks ahead without consuming", function()
      local lexer = Lexer.new("name value")
      local peeked = lexer:peek_token()
      local consumed = lexer:next_token()

      assert.is_same(peeked.type, consumed.type)
      assert.is_same(peeked.value, consumed.value)
    end)
  end)

  describe("expect", function()
    it("returns token if type matches", function()
      local lexer = Lexer.new("name")
      local token = lexer:expect("identifier")

      assert.is_same("identifier", token.type)
      assert.is_same("name", token.value)
    end)

    it("throws error if type doesn't match", function()
      local lexer = Lexer.new("123")

      local ok, err = pcall(function()
        lexer:expect("identifier")
      end)

      assert.is_false(ok)
      assert.is_not_nil(err)
      assert.is_same("ParseError", err.type)
      assert.is_true(err.message:find("Expected identifier") ~= nil)
    end)
  end)

  describe("Edge cases", function()
    it("handles empty input", function()
      local lexer = Lexer.new("")
      local token = lexer:next_token()

      assert.is_same("eof", token.type)
    end)

    it("handles only whitespace", function()
      local lexer = Lexer.new("   \n\t  ")
      local token = lexer:next_token()

      assert.is_same("eof", token.type)
    end)

    it("handles quoted keys", function()
      local lexer = Lexer.new('"127.0.0.1"')
      local token = lexer:next_token()

      assert.is_same("string_basic", token.type)
      assert.is_same("127.0.0.1", token.value)
    end)

    it("handles inline comments", function()
      local lexer = Lexer.new('name = "Tom" # This is a comment')
      local tokens = {}
      repeat
        local token = lexer:next_token()
        if token.type ~= "eof" then
          table.insert(tokens, token)
        end
      until token.type == "eof"

      -- Should have identifier, equal, string, comment
      local types = {}
      for _, t in ipairs(tokens) do
        table.insert(types, t.type)
      end

      -- Helper function to check if array contains value
      local function contains(arr, val)
        for _, v in ipairs(arr) do
          if v == val then
            return true
          end
        end
        return false
      end

      assert.is_true(contains(types, "identifier"))
      assert.is_true(contains(types, "equal"))
      assert.is_true(contains(types, "string_basic"))
      assert.is_true(contains(types, "comment"))
    end)
  end)
end)
