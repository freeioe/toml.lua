#!/usr/bin/env lua5.4
-- Performance benchmarks for TOML.lua

package.path = "./src/?.lua;" .. package.path

local toml = require("toml")
local socket = require("socket") -- For timing, or use os.clock

-- Simple timer if socket not available
local function get_time()
  if socket then
    return socket.gettime()
  else
    return os.clock()
  end
end

local function benchmark(name, func, iterations)
  iterations = iterations or 100

  -- Warm up
  func()

  local start = get_time()
  for i = 1, iterations do
    func()
  end
  local elapsed = get_time() - start

  local avg_ms = (elapsed / iterations) * 1000
  local ops_per_sec = iterations / elapsed

  print(string.format("%s:", name))
  print(string.format("  Total: %.4f sec (%d iterations)", elapsed, iterations))
  print(string.format("  Average: %.4f ms", avg_ms))
  print(string.format("  Ops/sec: %.0f", ops_per_sec))
  print()
end

print("=== TOML.lua Performance Benchmarks ===\n")

-- Benchmark 1: Parse simple key-value pairs
benchmark("Parse simple KV (3 pairs)", function()
  local input = [[name = "Tom"
age = 42
active = true]]
  toml.parse(input)
end, 1000)

-- Benchmark 2: Parse multiple key-value pairs
benchmark("Parse complex KV (10 pairs)", function()
  local input = [[
name = "Tom"
age = 42
active = true
score = 95.5
passed = false
count = 100
ratio = 3.14159
enabled = true
debug = false
status = "ok"
]]
  toml.parse(input)
end, 1000)

-- Benchmark 3: Parse arrays
benchmark("Parse arrays", function()
  local input = [[
items = ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j"]
numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
mixed = [1, "two", true, 3.14, "five"]
]]
  toml.parse(input)
end, 1000)

-- Benchmark 4: Parse nested tables
benchmark("Parse nested tables", function()
  local input = [[
server.host = "localhost"
server.port = 8080
server.ssl.enabled = true
server.ssl.cert = "/path/to/cert.pem"
database.host = "localhost"
database.port = 5432
database.name = "mydb"
database.timeout = 30
]]
  toml.parse(input)
end, 1000)

-- Benchmark 5: Parse table headers
benchmark("Parse table headers", function()
  local input = [[
[user]
name = "Tom"
age = 42

[database]
host = "localhost"
port = 5432

[server]
host = "0.0.0.0"
port = 8080
]]
  toml.parse(input)
end, 1000)

-- Benchmark 6: Parse inline tables
benchmark("Parse inline tables", function()
  local input = [[
user = {name = "Tom", age = 42, active = true}
config = {debug = true, port = 8080, ssl = false}
]]
  toml.parse(input)
end, 1000)

-- Benchmark 7: Large document (100 lines)
benchmark("Parse large document", function()
  local lines = {}
  table.insert(lines, "title = \"Large Document\"")
  table.insert(lines, "version = \"1.0.0\"")

  for i = 1, 50 do
    table.insert(lines, string.format("key%d = \"value%d\"", i, i))
  end

  for i = 1, 10 do
    table.insert(lines, string.format("[section%d]", i))
    table.insert(lines, string.format("name = \"Section %d\"", i))
    table.insert(lines, string.format("enabled = %s", tostring(i % 2 == 0)))
    table.insert(lines, string.format("count = %d", i * 10))
  end

  local input = table.concat(lines, "\n")
  toml.parse(input)
end, 100)

-- Benchmark 8: Encode simple data
benchmark("Encode simple data", function()
  local data = {
    name = "Tom",
    age = 42,
    active = true
  }
  toml.encode(data)
end, 1000)

-- Benchmark 9: Encode arrays
benchmark("Encode arrays", function()
  local data = {
    items = {"a", "b", "c", "d", "e"},
    numbers = {1, 2, 3, 4, 5}
  }
  toml.encode(data)
end, 1000)

-- Benchmark 10: Encode nested tables
benchmark("Encode nested tables", function()
  local data = {
    server = {
      host = "localhost",
      port = 8080,
      ssl = {
        enabled = true,
        cert = "/path/to/cert.pem"
      }
    }
  }
  toml.encode(data)
end, 1000)

-- Benchmark 11: Roundtrip (parse + encode)
benchmark("Roundtrip (medium doc)", function()
  local input = [[
name = "Tom"
age = 42
items = ["a", "b", "c"]
config = {debug = true, port = 8080}
[database]
host = "localhost"
port = 5432
]]
  local parsed = toml.parse(input)
  toml.encode(parsed)
end, 500)

-- Memory usage estimate
print("=== Memory Usage Estimate ===\n")
local function estimate_memory()
  local input = [[
name = "Tom"
age = 42
items = ["a", "b", "c"]
config = {debug = true, port = 8080}
]]
  local parsed = toml.parse(input)

  local function table_size(t)
    local count = 0
    for k, v in pairs(t) do
      count = count + 1
      if type(v) == "table" then
        count = count + table_size(v)
      end
    end
    return count
  end

  print(string.format("Input size: %d bytes", #input))
  print(string.format("Parsed table entries: %d", table_size(parsed)))
end

estimate_memory()

print("=== Benchmarks Complete ===")
