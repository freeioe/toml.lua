describe("TOML Main Module", function()
  local toml

  setup(function()
    package.path = package.path .. ";./src/?.lua"
    toml = require("toml")
  end)

  describe("parse", function()
    it("parses empty documents", function()
      local data, err = toml.parse("")

      assert.is_not_nil(data)
      assert.is_nil(err)
      assert.is_same("table", type(data))
    end)

    it("parses key-value pairs with strings", function()
      local data = toml.parse('name = "Tom"')

      assert.is_not_nil(data)
      assert.is_same("Tom", data.name)
    end)

    it("parses key-value pairs with integers", function()
      local data = toml.parse("age = 42")

      assert.is_not_nil(data)
      assert.is_same(42, data.age)
    end)

    it("parses key-value pairs with floats", function()
      local data = toml.parse("pi = 3.14")

      assert.is_not_nil(data)
      assert.is_true(math.abs(data.pi - 3.14) < 0.0001)
    end)

    it("parses key-value pairs with booleans", function()
      local data = toml.parse("active = true")

      assert.is_not_nil(data)
      assert.is_true(data.active)
    end)

    it("parses multiple key-value pairs", function()
      local data = toml.parse([[name = "Tom"
age = 42
active = true]])

      assert.is_same("Tom", data.name)
      assert.is_same(42, data.age)
      assert.is_true(data.active)
    end)

    it("parses dotted keys", function()
      local data = toml.parse('server.port = 8080')

      assert.is_not_nil(data.server)
      assert.is_same(8080, data.server.port)
    end)

    it("parses arrays", function()
      local data = toml.parse('items = ["a", "b", "c"]')

      assert.is_not_nil(data.items)
      assert.is_same("table", type(data.items))
      assert.is_same(3, #data.items)
      assert.is_same("a", data.items[1])
      assert.is_same("b", data.items[2])
      assert.is_same("c", data.items[3])
    end)

    it("parses inline tables", function()
      local data = toml.parse('user = {name = "Tom", age = 42}')

      assert.is_not_nil(data.user)
      assert.is_same("Tom", data.user.name)
      assert.is_same(42, data.user.age)
    end)

    it("parses table headers", function()
      local data = toml.parse([[[users]
name = "Tom"
age = 42]])

      assert.is_not_nil(data.users)
      assert.is_same("Tom", data.users.name)
      assert.is_same(42, data.users.age)
    end)

    it("parses multiple tables", function()
      local data = toml.parse([[[user1]
name = "Tom"

[user2]
name = "Alice"]])

      assert.is_not_nil(data.user1)
      assert.is_same("Tom", data.user1.name)
      assert.is_not_nil(data.user2)
      assert.is_same("Alice", data.user2.name)
    end)

    it("returns error on invalid input", function()
      local data, err = toml.parse('name =')

      assert.is_nil(data)
      assert.is_not_nil(err)
      assert.is_true(type(err) == "string")
      assert.is_true(string.find(err, "line") ~= nil)
    end)

    it("returns error for non-string input", function()
      local data, err = toml.parse(123)

      assert.is_nil(data)
      assert.is_not_nil(err)
      assert.is_true(string.find(err, "string") ~= nil)
    end)
  end)

  describe("parse_file", function()
    it("parses a TOML file", function()
      -- Create a temporary file
      local tmp_file = "/tmp/test_toml.lua.tmp"
      local f = io.open(tmp_file, "w")
      f:write('name = "Tom"\nage = 42\nactive = true')
      f:close()

      local data, err = toml.parse_file(tmp_file)

      -- Clean up
      os.remove(tmp_file)

      assert.is_not_nil(data)
      assert.is_nil(err)
      assert.is_same("Tom", data.name)
      assert.is_same(42, data.age)
      assert.is_true(data.active)
    end)

    it("returns error for non-existent file", function()
      local data, err = toml.parse_file("/nonexistent/file.toml")

      assert.is_nil(data)
      assert.is_not_nil(err)
      assert.is_true(string.find(err, "Cannot open") ~= nil)
    end)
  end)

  describe("validate", function()
    it("validates correct data", function()
      local valid, err = toml.validate({name = "Tom"})

      assert.is_true(valid)
      assert.is_nil(err)
    end)

    it("rejects non-table data", function()
      local valid, err = toml.validate("not a table")

      assert.is_false(valid)
      assert.is_not_nil(err)
    end)
  end)
end)
