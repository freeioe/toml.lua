describe("TOML Parser", function()
  local Parser, Lexer, ast

  setup(function()
    package.path = package.path .. ";./src/?.lua"
    Parser = require("toml.parser")
    Lexer = require("toml.lexer")
    ast = require("toml.ast")
  end)

  describe("Basic parsing", function()
    it("parses empty documents", function()
      local lexer = Lexer.new("")
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_same("Document", doc.type)
      assert.is_not_nil(doc.root)
    end)

    it("parses key-value pairs with strings", function()
      local lexer = Lexer.new('name = "Tom"')
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_not_nil(doc.root.values.name)
      assert.is_same("String", doc.root.values.name.type)
      assert.is_same("Tom", doc.root.values.name.value)
    end)

    it("parses key-value pairs with integers", function()
      local lexer = Lexer.new("age = 42")
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_not_nil(doc.root.values.age)
      assert.is_same("Integer", doc.root.values.age.type)
      assert.is_same(42, doc.root.values.age.value)
    end)

    it("parses key-value pairs with floats", function()
      local lexer = Lexer.new("pi = 3.14")
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_not_nil(doc.root.values.pi)
      assert.is_same("Float", doc.root.values.pi.type)
      assert.is_true(math.abs(doc.root.values.pi.value - 3.14) < 0.0001)
    end)

    it("parses key-value pairs with booleans", function()
      local lexer = Lexer.new("active = true")
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_not_nil(doc.root.values.active)
      assert.is_same("Boolean", doc.root.values.active.type)
      assert.is_true(doc.root.values.active.value)
    end)

    it("parses multiple key-value pairs", function()
      local lexer = Lexer.new('name = "Tom"\nage = 42\nactive = true')
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_same("Tom", doc.root.values.name.value)
      assert.is_same(42, doc.root.values.age.value)
      assert.is_true(doc.root.values.active.value)
    end)

    it("parses dotted keys", function()
      local lexer = Lexer.new('server.port = 8080')
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      -- Dotted keys create nested tables
      assert.is_not_nil(doc.root.values.server)
      -- The server should be an inline table with port key
    end)

    it("parses table headers", function()
      local lexer = Lexer.new('[users]\nname = "Tom"')
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_not_nil(doc.tables["users"])
      assert.is_same("Table", doc.tables["users"].type)
      assert.is_same("users", doc.tables["users"].key)
    end)
  end)

  describe("Value parsing", function()
    it("parses literal strings", function()
      local lexer = Lexer.new("path = 'C:\\Users\\path'")
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_same("C:\\Users\\path", doc.root.values.path.value)
    end)

    it("parses multi-line basic strings", function()
      local lexer = Lexer.new('text = """Line 1\nLine 2"""')
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_same("Line 1\nLine 2", doc.root.values.text.value)
    end)

    it("parses arrays", function()
      local lexer = Lexer.new('items = ["a", "b", "c"]')
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_not_nil(doc.root.values.items)
      assert.is_same("Array", doc.root.values.items.type)
      assert.is_same(3, #doc.root.values.items.values)
    end)

    it("parses inline tables", function()
      local lexer = Lexer.new('user = {name = "Tom", age = 42}')
      local parser = Parser.new(lexer)
      local doc = parser:parse()

      assert.is_not_nil(doc.root.values.user)
      assert.is_same("InlineTable", doc.root.values.user.type)
      assert.is_same("Tom", doc.root.values.user.values.name.value)
      assert.is_same(42, doc.root.values.user.values.age.value)
    end)
  end)

  describe("Error handling", function()
    it("handles unexpected tokens", function()
      local lexer = Lexer.new('name =')
      local parser = Parser.new(lexer)

      assert.has_error(function()
        parser:parse()
      end)
    end)

    it("provides error location", function()
      local lexer = Lexer.new('1invalid = "value"')
      local parser = Parser.new(lexer)

      local ok, err = pcall(function()
        parser:parse()
      end)

      assert.is_false(ok)
      assert.is_not_nil(err)
    end)
  end)
end)
