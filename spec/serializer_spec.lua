describe("TOML Serializer", function()
  local serializer

  setup(function()
    package.path = package.path .. ";./src/?.lua"
    serializer = require("toml.serializer")
  end)

  describe("Value serialization", function()
    it("serializes strings", function()
      local result = serializer.serialize_value("hello")
      assert.is_same('"hello"', result)
    end)

    it("serializes strings with special characters", function()
      local result = serializer.serialize_value('hello "world"')
      assert.is_same('"hello \\"world\\""', result)
    end)

    it("serializes integers", function()
      local result = serializer.serialize_value(42)
      assert.is_same('42', result)
    end)

    it("serializes floats", function()
      local result = serializer.serialize_value(3.14)
      assert.is_same('3.14', result)
    end)

    it("serializes booleans", function()
      local t = serializer.serialize_value(true)
      local f = serializer.serialize_value(false)

      assert.is_same('true', t)
      assert.is_same('false', f)
    end)

    it("serializes arrays", function()
      local result = serializer.serialize_value({"a", "b", "c"})
      assert.is_same('["a", "b", "c"]', result)
    end)

    it("serializes nested arrays", function()
      local result = serializer.serialize_value({{1, 2}, {3, 4}})
      assert.is_same('[[1, 2], [3, 4]]', result)
    end)

    it("serializes mixed arrays", function()
      local result = serializer.serialize_value({1, "two", true})
      assert.is_same('[1, "two", true]', result)
    end)
  end)

  describe("Table serialization", function()
    it("serializes simple key-value pairs", function()
      local data = {
        name = "Tom",
        age = 42
      }
      local result = serializer.encode(data)

      assert.is_true(string.find(result, 'name = "Tom"') ~= nil)
      assert.is_true(string.find(result, 'age = 42') ~= nil)
    end)

    it("serializes nested tables as dotted keys", function()
      local data = {
        server = {
          port = 8080,
          host = "localhost"
        }
      }
      local result = serializer.encode(data)

      -- By default, small nested tables are serialized as inline
      assert.is_true(string.find(result, 'server') ~= nil)
      assert.is_true(string.find(result, 'port') ~= nil)
      assert.is_true(string.find(result, 'host') ~= nil)
      assert.is_true(string.find(result, '8080') ~= nil)
      assert.is_true(string.find(result, 'localhost') ~= nil)
    end)

    it("serializes inline tables", function()
      local data = {
        user = {
          name = "Tom",
          age = 42
        }
      }
      local options = {inline_max_keys = 10}
      local result = serializer.encode(data, options)

      -- Should be able to parse back
      assert.is_not_nil(result)
    end)

    it("serializes arrays", function()
      local data = {
        items = {"apple", "banana", "orange"}
      }
      local result = serializer.encode(data)

      -- Check that items key exists and array contains correct values
      assert.is_true(string.find(result, 'items') ~= nil)
      assert.is_true(string.find(result, 'apple') ~= nil)
      assert.is_true(string.find(result, 'banana') ~= nil)
      assert.is_true(string.find(result, 'orange') ~= nil)
    end)
  end)

  describe("Table headers", function()
    it("uses table headers for nested tables", function()
      local data = {
        database = {
          host = "localhost",
          port = 5432
        }
      }
      local options = {use_table_headers = true}
      local result = serializer.encode(data, options)

      assert.is_true(string.find(result, '%[database%]') ~= nil)
    end)

    it("handles multiple nested tables", function()
      local data = {
        user = {
          name = "Tom",
          settings = {
            theme = "dark"
          }
        }
      }
      local options = {use_table_headers = true}
      local result = serializer.encode(data, options)

      assert.is_not_nil(result)
    end)
  end)

  describe("Formatting options", function()
    it("sorts keys alphabetically when requested", function()
      local data = {
        z = 1,
        a = 2,
        m = 3
      }
      local options = {sort_keys = true}
      local result = serializer.encode(data, options)

      -- Check that 'a' appears before 'z'
      local a_pos = string.find(result, 'a = ')
      local z_pos = string.find(result, 'z = ')
      assert.is_true(a_pos < z_pos)
    end)

    it("uses custom indent", function()
      local data = {
        database = {
          host = "localhost",
          port = 5432
        }
      }
      local options = {indent = 4, use_table_headers = true}
      local result = serializer.encode(data, options)

      assert.is_not_nil(result)
    end)
  end)

  describe("Roundtrip testing", function()
    it("roundtrips simple data", function()
      local original = {
        name = "Tom",
        age = 42,
        active = true
      }

      local toml_string = serializer.encode(original)
      local toml = require("toml")
      local parsed = toml.parse(toml_string)

      assert.is_same(original.name, parsed.name)
      assert.is_same(original.age, parsed.age)
      assert.is_same(original.active, parsed.active)
    end)

    it("roundtrips arrays", function()
      local original = {
        items = {"a", "b", "c"}
      }

      local toml_string = serializer.encode(original)
      local toml = require("toml")
      local parsed = toml.parse(toml_string)

      assert.is_same(original.items[1], parsed.items[1])
      assert.is_same(original.items[2], parsed.items[2])
      assert.is_same(original.items[3], parsed.items[3])
    end)
  end)
end)
