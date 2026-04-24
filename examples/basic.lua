#!/usr/bin/env lua5.4
-- Basic TOML parsing example

package.path = "./src/?.lua;" .. package.path

local toml = require("toml")

-- Example 1: Parse a simple TOML string
print("=== Example 1: Simple Key-Value Pairs ===")
local toml_string = [[
name = "Tom"
age = 42
active = true
pi = 3.14
]]

local data = toml.parse(toml_string)
print("Name:", data.name)
print("Age:", data.age)
print("Active:", tostring(data.active))
print("Pi:", data.pi)
print()

-- Example 2: Parse with arrays
print("=== Example 2: Arrays ===")
toml_string = [[
fruits = ["apple", "banana", "orange"]
numbers = [1, 2, 3, 4, 5]
]]

data = toml.parse(toml_string)
print("Fruits:", table.concat(data.fruits, ", "))
print("Numbers:", table.concat(data.numbers, ", "))
print()

-- Example 3: Parse with nested tables (dotted keys)
print("=== Example 3: Nested Tables ===")
toml_string = [[
server.port = 8080
server.host = "localhost"
database.name = "mydb"
database.timeout = 30
]]

data = toml.parse(toml_string)
print("Server:", data.server.host, "on port", data.server.port)
print("Database:", data.database.name, "timeout:", data.database.timeout)
print()

-- Example 4: Parse with table headers
print("=== Example 4: Table Headers ===")
toml_string = [[
[user]
name = "Tom"
age = 42

[admin]
name = "Alice"
role = "administrator"
]]

data = toml.parse(toml_string)
print("User:", data.user.name, "age", data.user.age)
print("Admin:", data.admin.name, "role", data.admin.role)
print()

-- Example 5: Parse with inline tables
print("=== Example 5: Inline Tables ===")
toml_string = [[
user = {name = "Tom", age = 42, active = true}
config = {debug = true, port = 8080}
]]

data = toml.parse(toml_string)
print("User:", data.user.name, "age", data.user.age)
print("Config debug:", tostring(data.config.debug))
print()

-- Example 6: Multiple tables
print("=== Example 6: Multiple Tables ===")
toml_string = [[
title = "TOML Example"

[database]
server = "192.168.1.1"
ports = [8001, 8002]
enabled = true

[owner]
name = "Tom"
role = "Developer"

[backup]
enabled = false
path = "/var/backup"
]]

data = toml.parse(toml_string)
print("Title:", data.title)
print("Database server:", data.database.server)
print("Owner:", data.owner.name, "role:", data.owner.role)
print("Backup enabled:", tostring(data.backup.enabled))
print()

-- Example 7: Error handling
print("=== Example 7: Error Handling ===")
local invalid_toml = "name ="
local data, err = toml.parse(invalid_toml)

if data then
  print("Parsed successfully")
else
  print("Parse error:", err)
end
print()

print("=== All Examples Completed ===")
