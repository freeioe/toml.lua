#!/usr/bin/env lua5.4
-- TOML Serialization examples

package.path = "./src/?.lua;" .. package.path

local toml = require("toml")

print("=== TOML Serialization Examples ===\n")

-- Example 1: Simple key-value pairs
print("Example 1: Simple Key-Value Pairs")
local data = {
  name = "Tom",
  age = 42,
  active = true
}
local toml_string = toml.encode(data)
print(toml_string)
print()

-- Example 2: Arrays
print("Example 2: Arrays")
data = {
  fruits = {"apple", "banana", "orange"},
  numbers = {1, 2, 3, 4, 5}
}
toml_string = toml.encode(data)
print(toml_string)
print()

-- Example 3: Nested tables
print("Example 3: Nested Tables (Inline)")
data = {
  server = {
    host = "localhost",
    port = 8080
  },
  database = {
    name = "mydb",
    timeout = 30
  }
}
toml_string = toml.encode(data)
print(toml_string)
print()

-- Example 4: Nested tables with headers
print("Example 4: Nested Tables (With Headers)")
data = {
  database = {
    host = "localhost",
    port = 5432,
    name = "mydb"
  }
}
toml_string = toml.encode(data, {use_table_headers = true})
print(toml_string)
print()

-- Example 5: Sorted keys
print("Example 5: Sorted Keys")
data = {
  z = 1,
  m = 2,
  a = 3
}
toml_string = toml.encode(data, {sort_keys = true})
print(toml_string)
print()

-- Example 6: Complex structure
print("Example 6: Complex Structure")
data = {
  title = "My Application",
  version = "1.0.0",

  server = {
    host = "localhost",
    port = 8080,
    ssl = {
      enabled = true,
      cert = "/path/to/cert.pem"
    }
  },

  database = {
    host = "localhost",
    port = 5432,
    name = "mydb",
    connections = 100
  },

  features = {"auth", "logging", "monitoring"},
}
toml_string = toml.encode(data, {sort_keys = true})
print(toml_string)
print()

-- Example 7: Roundtrip test
print("Example 7: Roundtrip Test")
local original = {
  name = "Tom",
  age = 42,
  items = {"a", "b", "c"},
  config = {
    debug = true,
    port = 8080
  }
}

print("Original:")
print("  name:", original.name)
print("  age:", original.age)
print("  items:", table.concat(original.items, ", "))
print("  config.debug:", tostring(original.config.debug))
print("  config.port:", original.config.port)
print()

-- Encode to TOML
toml_string = toml.encode(original)
print("Encoded TOML:")
print(toml_string)
print()

-- Parse back
local parsed = toml.parse(toml_string)
print("Parsed back:")
print("  name:", parsed.name)
print("  age:", parsed.age)
print("  items:", table.concat(parsed.items, ", "))
print("  config.debug:", tostring(parsed.config.debug))
print("  config.port:", parsed.config.port)
print()

-- Verify roundtrip
if original.name == parsed.name and
   original.age == parsed.age and
   original.items[1] == parsed.items[1] and
   original.config.debug == parsed.config.debug and
   original.config.port == parsed.config.port then
  print("✅ Roundtrip successful!")
else
  print("❌ Roundtrip failed!")
end
print()

-- Example 8: Write to file
print("Example 8: Write to File")
data = {
  app = "MyApp",
  version = "1.0.0",
  debug = true
}

local tmp_file = "/tmp/config_example.toml"
local ok, err = toml.encode_file(data, tmp_file)

if ok then
  print("✅ File written successfully:", tmp_file)

  -- Read it back
  local read_data = toml.parse_file(tmp_file)
  print("  Read back:")
  print("    app:", read_data.app)
  print("    version:", read_data.version)
  print("    debug:", tostring(read_data.debug))

  -- Clean up
  os.remove(tmp_file)
  print("  Cleaned up temp file")
else
  print("❌ Failed to write file:", err)
end
print()

print("=== All Serialization Examples Completed ===")
