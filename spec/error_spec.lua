describe("TOML Error Handling", function()
  local error

  setup(function()
    error = require("toml.error")
  end)

  describe("ParseError", function()
    it("creates a parse error with message and location", function()
      local err = error.ParseError.new("Unexpected token", 42, 13)

      assert.is_same("ParseError", err.type)
      assert.is_same("Unexpected token", err.message)
      assert.is_same(42, err.line)
      assert.is_same(13, err.column)
    end)

    it("formats error message with line and column", function()
      local err = error.ParseError.new("Unexpected token", 42, 13)
      local msg = error.to_string(err)

      assert.matches("line 42", msg)
      assert.matches("column 13", msg)
      assert.matches("Unexpected token", msg)
    end)

    it("generates context snippet from input", function()
      local input = "name = \"Tom\"\nage = 42\ninvalid = value"
      local err = error.ParseError.new("Unexpected value", 3, 13)

      local context = error.generate_context(input, err.line, err.column)
      assert.is_not_nil(context)
      assert.matches("invalid", context)
    end)
  end)

  describe("ValidationError", function()
    it("creates a validation error with path information", function()
      local err = error.ValidationError.new("Duplicate key", {"users", "admin"})

      assert.is_same("ValidationError", err.type)
      assert.is_same("Duplicate key", err.message)
      assert.is_same({"users", "admin"}, err.path)
    end)

    it("formats path in error message", function()
      local err = error.ValidationError.new("Type mismatch", {"table", "key"})
      local msg = error.to_string(err)

      assert.matches("table.key", msg)
      assert.matches("Type mismatch", msg)
    end)
  end)

  describe("Error formatting", function()
    it("handles nil error gracefully", function()
      local msg = error.to_string(nil)
      assert.is_same("Unknown error", msg)
    end)

    it("handles simple string error", function()
      local msg = error.to_string("Something went wrong")
      assert.is_same("Something went wrong", msg)
    end)
  end)
end)
