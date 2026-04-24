describe("TOML AST", function()
  local ast

  setup(function()
    package.path = package.path .. ";./src/?.lua"
    ast = require("toml.ast")
  end)

  describe("Document node", function()
    it("creates a document node", function()
      local doc = ast.document()

      assert.is_same("Document", doc.type)
      assert.is_not_nil(doc.tables)
      assert.is_not_nil(doc.root)
      assert.is_same("Table", doc.root.type)
    end)
  end)

  describe("Table node", function()
    it("creates a table node with key", function()
      local tbl = ast.table("users")

      assert.is_same("Table", tbl.type)
      assert.is_same("users", tbl.key)
      assert.is_not_nil(tbl.values)
      assert.is_false(tbl.is_array)
    end)

    it("creates a table node without key", function()
      local tbl = ast.table()

      assert.is_same("Table", tbl.type)
      assert.is_same("", tbl.key)
    end)
  end)

  describe("Key-value node", function()
    it("creates a key-value node", function()
      local key = {"name"}
      local value = ast.string("Tom")
      local kv = ast.key_value(key, value)

      assert.is_same("KeyValue", kv.type)
      assert.is_same(key, kv.key)
      assert.is_same(value, kv.value)
    end)
  end)

  describe("Array node", function()
    it("creates an empty array node", function()
      local arr = ast.array()

      assert.is_same("Array", arr.type)
      assert.is_not_nil(arr.values)
      assert.is_same(0, #arr.values)
    end)

    it("creates an array node with values", function()
      local values = {
        ast.string("a"),
        ast.string("b")
      }
      local arr = ast.array(values)

      assert.is_same("Array", arr.type)
      assert.is_same(2, #arr.values)
      assert.is_same("String", arr.values[1].type)
      assert.is_same("a", arr.values[1].value)
    end)
  end)

  describe("Inline table node", function()
    it("creates an inline table node", function()
      local values = {
        name = ast.string("Tom"),
        age = ast.integer(42)
      }
      local tbl = ast.inline_table(values)

      assert.is_same("InlineTable", tbl.type)
      assert.is_same("Tom", tbl.values.name.value)
      assert.is_same(42, tbl.values.age.value)
    end)
  end)

  describe("Value nodes", function()
    it("creates a string node", function()
      local str = ast.string("hello", "basic")

      assert.is_same("String", str.type)
      assert.is_same("hello", str.value)
      assert.is_same("basic", str.quote_type)
    end)

    it("creates an integer node", function()
      local num = ast.integer(42, "10")

      assert.is_same("Integer", num.type)
      assert.is_same(42, num.value)
      assert.is_same("10", num.base)
    end)

    it("creates a float node", function()
      local num = ast.float(3.14)

      assert.is_same("Float", num.type)
      assert.is_same(3.14, num.value)
    end)

    it("creates a boolean node", function()
      local bool = ast.boolean(true)

      assert.is_same("Boolean", bool.type)
      assert.is_true(bool.value)
    end)

    it("creates a datetime node", function()
      local dt_value = {
        year = 2024,
        month = 1,
        day = 15,
        hour = 10,
        min = 30,
        sec = 0
      }
      local dt = ast.datetime(dt_value, "local")

      assert.is_same("DateTime", dt.type)
      assert.is_same(2024, dt.value.year)
      assert.is_same("local", dt.datetime_type)
    end)
  end)
end)
